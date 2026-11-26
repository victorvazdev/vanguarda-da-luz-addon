-- Membros da guilda por perto: o logo da guilda em cima da placa de nome
-- (nameplate) de cada jogador da guilda e uma linha no tooltip ao passar o
-- mouse nele (posto, item level e main/alt).
--
-- Quem é da guilda vem do jogo (UnitIsInMyGuild) e é conferido pelo GUID no
-- roster da guilda, então funciona também para quem não tem o addon. Só o
-- UnitIsInMyGuild não basta: no WoW Forever o logo apareceu em jogadores da
-- Horda de outra guilda. O nome em cima do personagem é desenhado pelo jogo e
-- nenhum addon muda; por isso o logo vai na placa de nome, que só aparece com
-- as placas de aliados ligadas (Shift+V). Em masmorras e raides as placas de
-- aliados são protegidas e o logo não aparece. O logo é um quadro do addon
-- ancorado na placa; o addon não mexe nos quadros nem nos textos da Blizzard.
-- Com um marcador de alvo (caveira, xis...) na unidade, o addon desenha o
-- próprio marcador no tamanho do logo, no lugar do marcador da placa (em cima
-- do nome, cobrindo o menor), e o logo fica menor, em cima dele.
--
-- Opções em db.settings.nearby: { plates = false, tooltip = false } desligam;
-- scale = tamanho do logo (1 = Config.NAMEPLATE_ICON_SIZE, até 3).
local _, ns = ...

local GuildNearby = {}

local icons = {} -- [placa] = quadro do logo
-- [unidade] = logo mostrado para ela. As placas são reaproveitadas entre
-- unidades: ao sair a unidade, o logo dela some mesmo que a placa já não
-- seja achada pela unidade.
local shown = {}
-- Unidades com placa visível, pelos eventos NAME_PLATE_UNIT_ADDED/REMOVED:
-- o campo namePlateUnitToken das placas não existe em todas as versões.
local units = {}

local function Settings()
  ns.db.settings.nearby = ns.db.settings.nearby or {}
  return ns.db.settings.nearby
end

-- Logo nas placas de nome e linha no tooltip: começam ligados.
function GuildNearby.ShowsPlates()
  return Settings().plates ~= false
end

function GuildNearby.ShowsTooltip()
  return Settings().tooltip ~= false
end

function GuildNearby.SetPlates(on)
  if on then Settings().plates = nil else Settings().plates = false end
  GuildNearby.RefreshAll()
  ns.Fire("SETTINGS_UPDATED")
end

function GuildNearby.SetTooltip(on)
  if on then Settings().tooltip = nil else Settings().tooltip = false end
  ns.Fire("SETTINGS_UPDATED")
end

-- Tamanho do logo: de SCALE_MIN a SCALE_MAX, em passos de SCALE_STEP.
GuildNearby.SCALE_MIN, GuildNearby.SCALE_MAX, GuildNearby.SCALE_STEP = 1, 3, 0.25

function GuildNearby.Scale()
  local scale = tonumber(Settings().scale) or 1
  return math.max(GuildNearby.SCALE_MIN, math.min(GuildNearby.SCALE_MAX, scale))
end

-- Muda o tamanho em `steps` passos (+1 aumenta, -1 diminui).
function GuildNearby.StepScale(steps)
  local scale = GuildNearby.Scale() + steps * GuildNearby.SCALE_STEP
  scale = math.floor(scale / GuildNearby.SCALE_STEP + 0.5) * GuildNearby.SCALE_STEP
  scale = math.max(GuildNearby.SCALE_MIN, math.min(GuildNearby.SCALE_MAX, scale))
  if scale == 1 then Settings().scale = nil else Settings().scale = scale end
  GuildNearby.RefreshAll()
  ns.Fire("SETTINGS_UPDATED")
end

local function IsPlayerUnit(unit)
  local ok, me = pcall(UnitIsUnit, unit, "player")
  return ok and not ns.Flavor.IsSecret(me) and me and true or false
end

local function Logo()
  return ns.path .. "assets\\logo-64"
end

-- Quadro do logo da placa, com o quadro do marcador de alvo do addon como
-- filho (esconder o logo esconde o marcador).
local function Icon(plate)
  local icon = icons[plate]
  if icon then return icon end
  icon = CreateFrame("Frame", nil, plate)
  local texture = icon:CreateTexture(nil, "OVERLAY")
  texture:SetAllPoints()
  texture:SetTexture(Logo())
  icon:EnableMouse(false)
  local mark = CreateFrame("Frame", nil, icon)
  mark.texture = mark:CreateTexture(nil, "OVERLAY")
  mark.texture:SetAllPoints()
  mark:EnableMouse(false)
  mark:Hide()
  icon.mark = mark
  icons[plate] = icon
  return icon
end

-- Mostra o marcador do addon no lugar do marcador da placa. Retorna o quadro,
-- ou nil se não deu para desenhar.
local function ShowMark(icon, plate, unit, size)
  local mark = icon.mark
  if not ns.Flavor.SetRaidTargetTexture(mark.texture, unit) then
    mark:Hide()
    return nil
  end
  mark:SetSize(size, size)
  mark:ClearAllPoints()
  local frame, marker = ns.Flavor.NamePlateMarker(plate)
  local name = plate.UnitFrame and plate.UnitFrame.name
  if marker then
    -- Centrado no marcador da Blizzard, acima dele, para cobri-lo.
    mark:SetPoint("CENTER", marker, "CENTER", 0, 0)
    local level = frame.GetFrameLevel and frame:GetFrameLevel()
    if type(level) == "number" then mark:SetFrameLevel(level + 5) end
  elseif name and name.IsShown and name:IsShown() then
    mark:SetPoint("BOTTOM", name, "TOP", 0, 2)
  else
    mark:SetPoint("BOTTOM", plate, "TOP", 0, 0)
  end
  mark:Show()
  return mark
end

-- A unidade é um membro da guilda do addon? O jogo diz (UnitIsInMyGuild) e o
-- GUID tem de estar no roster.
local function IsGuildMember(unit)
  return ns.Flavor.UnitInMyGuild(unit) and ns.Guild.MemberByGuid(ns.Flavor.UnitGuid(unit)) ~= nil
end

local function HideFor(unit)
  if shown[unit] then
    shown[unit]:Hide()
    shown[unit] = nil
  end
end

-- Mostra ou esconde o logo na placa da unidade.
function GuildNearby.Update(unit)
  HideFor(unit)
  local plate = ns.Flavor.NamePlate(unit)
  if not plate then return end
  local show = GuildNearby.ShowsPlates() and ns.Guild.IsMember() and IsGuildMember(unit)
    and not IsPlayerUnit(unit)
  if not show then
    if icons[plate] then icons[plate]:Hide() end
    return
  end
  local icon = Icon(plate)
  icon:ClearAllPoints()
  local size = ns.Config.NAMEPLATE_ICON_SIZE * GuildNearby.Scale()
  -- Com marcador de alvo: o marcador do addon no tamanho do logo e o logo
  -- menor, em cima dele.
  local mark = ns.Flavor.HasRaidTarget(unit) and ShowMark(icon, plate, unit, size)
  if not mark then icon.mark:Hide() end
  local name = plate.UnitFrame and plate.UnitFrame.name
  if mark then
    size = math.floor(size * ns.Config.NAMEPLATE_MARKED_ICON_RATIO + 0.5)
    icon:SetPoint("BOTTOM", mark, "TOP", 0, 2)
  elseif name and name.IsShown and name:IsShown() then
    -- Em cima do nome da placa, se ela tiver um; senão, no topo da placa.
    icon:SetPoint("BOTTOM", name, "TOP", 0, 2)
  else
    icon:SetPoint("BOTTOM", plate, "TOP", 0, 0)
  end
  icon:SetSize(size, size)
  icon:Show()
  shown[unit] = icon
end

function GuildNearby.Remove(unit)
  units[unit] = nil
  HideFor(unit)
  local plate = ns.Flavor.NamePlate(unit)
  if plate and icons[plate] then icons[plate]:Hide() end
end

-- Confere todas as placas visíveis (ao mudar a opção, entrar na guilda ou o
-- roster mudar).
function GuildNearby.RefreshAll()
  for _, unit in ipairs(ns.Flavor.NamePlateUnits()) do units[unit] = true end
  for _, icon in pairs(icons) do icon:Hide() end
  for unit in pairs(units) do GuildNearby.Update(unit) end
end

-- Linha do tooltip para a unidade, ou nil se ela não é da guilda.
function GuildNearby.TooltipLine(unit)
  if not (GuildNearby.ShowsTooltip() and ns.Guild.IsMember() and ns.Flavor.UnitInMyGuild(unit)) then return nil end
  local entry = ns.Guild.MemberByGuid(ns.Flavor.UnitGuid(unit)) -- confere pelo GUID, como o logo
  if not entry then return nil end
  local line = ns.Members.UnitLine(entry.name, entry.rank, ns.GuildMembers.Get(entry.name))
  if not line then return nil end
  return "|T" .. Logo() .. ":14:14|t " .. ns.Text.Escape(line)
end

local function OnTooltip(tooltip, unit)
  local line = GuildNearby.TooltipLine(unit)
  if line then tooltip:AddLine(line, 0.95, 0.79, 0.30) end
end

function GuildNearby.Init()
  local events = CreateFrame("Frame")
  events:SetScript("OnEvent", function(_, event, unit)
    if event == "NAME_PLATE_UNIT_ADDED" then
      units[unit] = true
      GuildNearby.Update(unit)
    elseif event == "NAME_PLATE_UNIT_REMOVED" then
      GuildNearby.Remove(unit)
    else
      GuildNearby.RefreshAll()
    end
  end)
  events:RegisterEvent("NAME_PLATE_UNIT_ADDED")
  events:RegisterEvent("NAME_PLATE_UNIT_REMOVED")
  events:RegisterEvent("PLAYER_GUILD_UPDATE")
  events:RegisterEvent("RAID_TARGET_UPDATE") -- marcador posto ou tirado: o logo muda de altura
  GuildNearby.events = events -- para o teste de fumaça
  ns.Flavor.HookUnitTooltip(OnTooltip)
end

GuildNearby.icons = icons -- para o teste de fumaça

ns.GuildNearby = GuildNearby
