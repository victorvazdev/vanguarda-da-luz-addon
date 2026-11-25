-- Inicialização, eventos do jogo e comandos.
local ADDON_NAME, ns = ...

local events = CreateFrame("Frame")
local handlers = {}
local loggedIn = false
local requestPending = false -- pedido à guilda esperando a guilda carregar
local requested = false      -- o pedido do login já saiu

-- As informações da guilda chegam depois do login: o pedido só sai quando o
-- jogador aparece como membro da guilda do addon.
local function RequestWhenMember()
  if requestPending and ns.Guild.IsMember() then
    requestPending = false
    requested = true
    ns.Comm.RequestLatest()
    ns.GuildProfessions.Announce()
    ns.GuildMembers.Announce()
    ns.GuildTogether.Announce()
    ns.GuildKills.Announce()
    -- Conta sem main: pergunta depois de a tela do jogo assentar.
    C_Timer.After(ns.Config.MAIN_PROMPT_DELAY, ns.MainPrompt.ShowIfNeeded)
  end
end

-- O jogo avisa várias vezes seguidas que o roster mudou (alguém entrou, saiu,
-- o pedido de atualização a cada minuto): o trabalho mais pesado roda uma vez,
-- Config.ROSTER_UPDATE_DELAY segundos depois do primeiro aviso.
local rosterPending = false
local function RosterChanged()
  if rosterPending then return end
  rosterPending = true
  C_Timer.After(ns.Config.ROSTER_UPDATE_DELAY, function()
    rosterPending = false
    -- O main pode ter entrado ou saído da guilda.
    if requested then ns.GuildMembers.Announce() end
    -- Quem saiu da guilda sai dos rankings guardados (só com o roster da
    -- guilda do addon carregado).
    local index = ns.Flavor.GuildRosterIndex()
    if ns.Guild.IsMember() and #index.roster > 0 then
      ns.GuildTogether.Prune(index.byName)
      ns.GuildKills.Prune(index.byName)
      ns.GuildDonations.Prune(index.byName)
      ns.GuildLottery.Prune(index.byName)
    end
    ns.Fire("PROFESSIONS_UPDATED")
    ns.Fire("GUILD_UPDATED")
    -- Logo nas placas: confere pelo roster novo (quem entrou ou saiu).
    ns.GuildNearby.RefreshAll()
  end)
end

local function Register(name, fn)
  -- Eventos que não existem nesta versão do jogo são ignorados.
  if pcall(events.RegisterEvent, events, name) then handlers[name] = fn end
end

local function OnLogin()
  if loggedIn then return end
  loggedIn = true
  ns.Guild.RequestRoster()
  -- Pergunta à guilda pela exportação mais recente depois de uma espera
  -- aleatória, para não chegarem muitos pedidos ao mesmo tempo.
  local delay = ns.Protocol.RandomDelay(ns.Config.REQUEST_DELAY_MIN, ns.Config.REQUEST_DELAY_MAX)
  C_Timer.After(delay, function()
    requestPending = true
    RequestWhenMember()
  end)
  ns.GuildTogether.Start()
  ns.GuildKills.Start()
  ns.GuildMap.Start()
  ns.EventReminder.Start()
  -- Reenvia mensagens adiadas se o aviso de fim da restrição não chegar.
  C_Timer.NewTicker(30, ns.Comm.Flush)
end

local function Start()
  ns.Store.Init()
  ns.Comm.Init()
  ns.Presence.Init()
  ns.GuildProfessions.Init()
  ns.GuildMembers.Init()
  ns.GuildTogether.Init()
  ns.GuildKills.Init()
  ns.GuildDonations.Init()
  ns.GuildLottery.Init()
  ns.GuildMap.Init()
  ns.GuildChat.Init()
  ns.MinimapButton.Init()
  ns.Keybind.Init()
  ns.GuildTabs.Init()
  ns.GuildRoster.Init()
  ns.GuildMapPins.Init()
  ns.GuildMinimapPins.Init()
  ns.GuildNearby.Init()

  Register("PLAYER_ENTERING_WORLD", OnLogin)
  Register("GUILD_ROSTER_UPDATE", function(...)
    ns.Flavor.InvalidateRoster()
    ns.Guild.OnRosterUpdate(...)
    RequestWhenMember()
    RosterChanged()
  end)
  Register("GUILD_MOTD", function() ns.Fire("GUILD_UPDATED") end)
  Register("SKILL_LINES_CHANGED", ns.GuildProfessions.OnSkillChanged)
  Register("PLAYER_EQUIPMENT_CHANGED", ns.GuildMembers.OnEquipmentChanged)
  Register("PLAYER_AVG_ITEM_LEVEL_UPDATE", ns.GuildMembers.OnEquipmentChanged)
  Register("PLAYER_GUILD_UPDATE", function()
    ns.Flavor.InvalidateRoster()
    RequestWhenMember()
  end)
  Register("ADDON_RESTRICTION_STATE_CHANGED", ns.Comm.OnRestrictionChanged)
  Register("GROUP_ROSTER_UPDATE", ns.GuildMap.OnGroupChanged)
  Register("PLAYER_PVP_KILLS_CHANGED", ns.GuildKills.OnKillsChanged)
  -- Banco da guilda: abrir e fechar (o evento novo e o antigo), registro e dinheiro.
  Register("PLAYER_INTERACTION_MANAGER_FRAME_SHOW", ns.GuildDonations.OnInteractionShow)
  Register("PLAYER_INTERACTION_MANAGER_FRAME_HIDE", ns.GuildDonations.OnInteractionHide)
  Register("GUILDBANKFRAME_OPENED", ns.GuildDonations.OnBankOpened)
  Register("GUILDBANKFRAME_CLOSED", ns.GuildDonations.OnBankClosed)
  Register("GUILDBANKLOG_UPDATE", ns.GuildDonations.ReadLog)
  Register("GUILDBANK_UPDATE_MONEY", ns.GuildDonations.Query)
  Register("PLAYER_MONEY", ns.GuildLottery.OnMoney)
end

events:SetScript("OnEvent", function(_, event, ...)
  if event == "ADDON_LOADED" then
    if ... == ADDON_NAME then
      events:UnregisterEvent("ADDON_LOADED")
      Start()
    end
    return
  end
  local fn = handlers[event]
  if fn then fn(event, ...) end
end)
events:RegisterEvent("ADDON_LOADED")

---------------------------------------------------------------------------
-- Comandos
---------------------------------------------------------------------------

local L = ns.L

-- Ajuda no idioma do jogo (cada linha mostra o comando desse idioma).
local HELP = {
  "/vdl  abre e fecha a janela do addon",
  "/vdl importar  importa a string do site (Grão Lorde e Lordes)",
  "/vdl sincronizar  pede à guilda a exportação mais recente",
  "/vdl presencas  gera a string de presenças para o site (Grão Lorde e Lordes)",
  "/vdl profissoes  mostra as profissões dos membros da guilda",
  "/vdl membros  mostra a lista de membros da guilda",
  "/vdl main  define este personagem como main (os outros da conta viram alts)",
  "/vdl alerta [texto]  envia um alerta de raide à guilda (Grão Lorde e Lordes)",
  "/vdl minimapa  mostra ou esconde o botão no minimapa",
  "/vdl status  mostra o diagnóstico do addon (versão, sincronização, comunicação)",
}

-- Comandos aceitos em qualquer idioma: português, inglês e sem acento.
local COMMANDS = {
  importar = "import", import = "import",
  sincronizar = "sync", sync = "sync",
  presencas = "attendance", ["presenças"] = "attendance", attendance = "attendance",
  profissoes = "professions", ["profissões"] = "professions", professions = "professions",
  membros = "members", members = "members",
  main = "main",
  alerta = "alert", alert = "alert",
  minimapa = "minimap", minimap = "minimap",
  status = "status", diagnostico = "status", ["diagnóstico"] = "status",
}

SLASH_VANGUARDADALUZ1 = "/vdl"
SlashCmdList.VANGUARDADALUZ = function(input)
  input = ns.Text.Trim(input or "")
  local word, rest = string.match(input, "^(%S+)%s*(.-)$")
  local typed = string.lower(word or "")
  local command = typed == "" and "" or COMMANDS[typed]
  -- Fora da guilda, o addon só mostra o convite (e o botão do minimapa).
  if command ~= "minimap" and not ns.Guild.IsMember() then
    ns.MainFrame.Hide()
    ns.WelcomeFrame.Toggle()
    return
  end
  if command == "" then
    ns.MainFrame.Toggle()
  elseif command == "import" then
    ns.ImportDialog.Show()
  elseif command == "sync" then
    ns.Comm.RequestLatest()
  elseif command == "attendance" then
    ns.PresenceExport.Show()
  elseif command == "professions" then
    ns.ProfessionsFrame.Toggle()
  elseif command == "members" then
    ns.MainFrame.Open("members")
  elseif command == "main" then
    ns.GuildMembers.SetMain()
  elseif command == "alert" then
    if rest == "" then
      ns.AlertDialog.Show()
    else
      local ok, err = ns.Warning.Send(rest)
      if not ok then ns.Print(err) end
    end
  elseif command == "minimap" then
    ns.MinimapButton.Toggle()
  elseif command == "status" then
    ns.Diagnostics.Print()
  else
    ns.Print(string.format(L["comandos (versão %s):"], ns.version))
    for _, line in ipairs(HELP) do print("  " .. L[line]) end
  end
end
