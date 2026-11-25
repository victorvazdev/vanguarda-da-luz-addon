-- Janela principal do addon, com abas: Início (mensagem do dia e informações
-- da guilda), Bate-papo, Eventos (calendário), Profissões, Membros, Loteria,
-- Administração (Grão Lorde e Lordes) e Configurações. Abre sempre no Início.
local _, ns = ...

local L = ns.L

local Theme = ns.Theme
local MainFrame = {}

local WIDTH, HEIGHT = 960, 700
local PAD = 20
local CONTENT_TOP = 116  -- abaixo do cabeçalho e da barra de abas
local FOOTER_H = 62

local TABS = {
  { key = "home", label = L["Início"], width = 94 },
  { key = "chat", label = L["Bate-papo"], width = 104 },
  { key = "members", label = L["Membros"], width = 100 },
  { key = "events", label = L["Eventos"], width = 96 },
  { key = "professions", label = L["Profissões"], width = 110 },
  { key = "lottery", label = L["Loteria"], width = 92 },
  { key = "admin", label = L["Administração"], width = 128, trusted = true },
  { key = "settings", label = L["Configurações"], width = 130 },
}

local frame
local active = "home"

local function Available(tab)
  return not tab.trusted or ns.Guild.IsPlayerTrusted()
end

function MainFrame.Refresh()
  if not frame or not frame:IsShown() then return end
  if active == "admin" and not ns.Guild.IsPlayerTrusted() then active = "home" end
  -- Cada aba visível fica ao lado da anterior (as ocultas não deixam buraco).
  local previous
  for _, tab in ipairs(TABS) do
    local button = frame.tabs[tab.key]
    local visible = Available(tab)
    button:ClearAllPoints()
    if previous then
      button:SetPoint("LEFT", previous, "RIGHT", 6, 0)
    else
      button:SetPoint("TOPLEFT", PAD, -72)
    end
    if visible then previous = button end
    button:SetShown(visible)
    button:SetKind(tab.key == active and "primary" or "ghost")
    frame.panels[tab.key].frame:SetShown(tab.key == active)
  end
  frame.panels[active]:Refresh()
  frame.info:SetText(ns.CalendarPanel.InfoLine())
  frame.sync:SetText(Theme.Code("textMuted") .. ns.Comm.Status() .. "|r")
end

-- Abre uma aba ("home", "events", "professions", "members", "chat", "lottery", "admin" ou "settings").
function MainFrame.ShowTab(key)
  active = key
  if key == "professions" or key == "members" then ns.Guild.RequestRoster() end
  MainFrame.Refresh()
end

local function Build()
  frame = Theme.Window("VanguardaDaLuzMainFrame", WIDTH, HEIGHT, "Vanguarda da Luz")
  frame:SetScript("OnShow", MainFrame.Refresh)

  local subtitle = Theme.Text(frame, "small", "textMuted")
  subtitle:SetPoint("TOPLEFT", frame.heading, "BOTTOMLEFT", 0, -2)
  subtitle:SetText(L["Guilda Vanguarda da Luz"] .. "  ·  " .. ns.Flavor.label .. "  ·  " .. L["Horários de Brasília"])

  -- Barra de abas
  frame.tabs = {}
  for _, tab in ipairs(TABS) do
    -- A posição é definida em Refresh, conforme as abas visíveis.
    local button = Theme.Button(frame, tab.label, "ghost", tab.width)
    button:SetScript("OnClick", function() MainFrame.ShowTab(tab.key) end)
    frame.tabs[tab.key] = button
  end

  -- Painéis
  local w, h = WIDTH - 2 * PAD, HEIGHT - CONTENT_TOP - FOOTER_H - 12
  frame.panels = {
    home = ns.HomePanel.Create(frame, w, h, function(event)
      local f = ns.Time.Fields(event.startsAt, ns.Config.BRASILIA_OFFSET)
      MainFrame.ShowTab("events")
      frame.panels.events:ShowDate(f.year, f.month, f.day, event.id)
    end),
    events = ns.CalendarPanel.Create(frame, w, "wide", h),
    professions = ns.ProfessionsPanel.Create(frame, w, h),
    members = ns.MembersPanel.Create(frame, w, h),
    chat = ns.ChatPanel.Create(frame, w, h),
    lottery = ns.LotteryPanel.Create(frame, w, h),
    admin = ns.AdminPanel.Create(frame, w, h),
    settings = ns.SettingsPanel.Create(frame, w, h),
  }
  for _, panel in pairs(frame.panels) do
    panel.frame:SetPoint("TOPLEFT", PAD, -CONTENT_TOP)
    panel.frame:Hide()
  end
  -- Atalhos usados pelo teste de fumaça.
  frame.calendar = frame.panels.events
  frame.dayTitle, frame.detail = frame.calendar.dayTitle, frame.calendar.detail

  -- Rodapé: informações à esquerda, Sincronizar à direita
  local footerLine = Theme.Divider(frame)
  footerLine:SetPoint("BOTTOMLEFT", 12, FOOTER_H)
  footerLine:SetPoint("BOTTOMRIGHT", -12, FOOTER_H)

  local info = Theme.Text(frame, "small", "textMuted")
  info:SetPoint("BOTTOMLEFT", PAD, 38)
  info:SetPoint("RIGHT", -150, 0)
  info:SetWordWrap(false)
  frame.info = info

  local sync = Theme.Text(frame, "small", "textMuted")
  sync:SetPoint("BOTTOMLEFT", PAD, 20)
  sync:SetPoint("RIGHT", -150, 0)
  sync:SetWordWrap(false)
  frame.sync = sync

  local syncButton = Theme.Button(frame, L["Sincronizar"], "outline", 110)
  syncButton:SetPoint("BOTTOMRIGHT", -PAD, 18)
  syncButton:SetScript("OnClick", function() ns.Comm.RequestLatest() end)

  ns.On("DATA_UPDATED", MainFrame.Refresh)
  ns.On("SYNC_STATUS", MainFrame.Refresh)
  ns.On("ATTENDANCE_UPDATED", MainFrame.Refresh)
  ns.On("PROFESSIONS_UPDATED", MainFrame.Refresh)
  ns.On("GUILD_UPDATED", MainFrame.Refresh)
  ns.On("SETTINGS_UPDATED", MainFrame.Refresh)
  ns.On("MEMBERS_UPDATED", MainFrame.Refresh)
  ns.On("TOGETHER_UPDATED", MainFrame.Refresh)
  ns.On("KILLS_UPDATED", MainFrame.Refresh)
  ns.On("DONATIONS_UPDATED", MainFrame.Refresh)
  ns.On("CHAT_UPDATED", MainFrame.Refresh)
  ns.On("RECRUIT_UPDATED", MainFrame.Refresh)
  ns.On("LOTTERY_UPDATED", MainFrame.Refresh)
end

function MainFrame.Hide()
  if frame then frame:Hide() end
end

-- Abre (ou mantém aberta) direto numa aba.
function MainFrame.Open(key)
  if not ns.Guild.IsMember() then
    ns.WelcomeFrame.Show()
    return
  end
  if not frame then Build() end
  if not frame:IsShown() then frame:Show() end
  MainFrame.ShowTab(key)
end

-- Abre no Início; se já estiver aberta, fecha.
function MainFrame.Toggle()
  if not ns.Guild.IsMember() then
    MainFrame.Hide()
    ns.WelcomeFrame.Toggle()
    return
  end
  if not frame then Build() end
  if frame:IsShown() then
    frame:Hide()
  else
    active = "home"
    frame:Show()
  end
end

ns.MainFrame = MainFrame
