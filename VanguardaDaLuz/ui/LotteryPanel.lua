-- Aba Loteria: o prêmio, o período e a situação da loteria atual (ou da
-- anterior), os bilhetes do jogador e a lista de participantes com os
-- bilhetes, como os rankings do Início. O Grão Lorde e os Lordes têm os botões
-- para criar, editar, encerrar e exportar (ui/LotteryDialog.lua).
--
-- A lista de participantes vem guardada de game/GuildLottery.lua; as linhas
-- são reaproveitadas. Com a aba aberta, o tempo que falta é atualizado uma
-- vez por minuto (a aba escondida não roda nada).
local _, ns = ...

local L = ns.L

local Theme, Text = ns.Theme, ns.Text
local LotteryPanel = {}

local CARD_H = 190
local PAD = 16
local ROW_H = 22
local ROW_PAD = 8
local VALUE_W = 220
local BUTTON_W = 130
local TICK = 60 -- segundos entre atualizações do tempo que falta

local Panel = {}
Panel.__index = Panel

local function Brasilia() return ns.Config.BRASILIA_OFFSET end

-- "3 d 4 h", "5 h 12 min" ou "8 min".
local function Remaining(seconds)
  seconds = math.max(0, seconds)
  local days = math.floor(seconds / 86400)
  local hours = math.floor((seconds % 86400) / 3600)
  local minutes = math.floor((seconds % 3600) / 60)
  if days > 0 then return string.format(L["%d d %d h"], days, hours) end
  if hours > 0 then return string.format(L["%d h %d min"], hours, minutes) end
  return string.format(L["%d min"], math.max(1, minutes))
end

local function Tickets(n)
  return string.format(n == 1 and L["%d bilhete"] or L["%d bilhetes"], n)
end

-- A loteria mostrada: a atual ou, com `showPrevious`, a anterior.
function Panel:Lottery()
  if self.showPrevious then return ns.GuildLottery.Previous() end
  return ns.GuildLottery.Current()
end

local function StatusText(lottery, now)
  local status = ns.Lottery.Status(lottery, now)
  if status == "active" then
    return Theme.Code("success") .. L["Ativa"] .. "|r" .. Theme.Code("textMuted") .. "  ·  "
      .. string.format(L["termina em %s"], Remaining(lottery.ends - now)) .. "|r"
  elseif status == "upcoming" then
    return Theme.Code("gold") .. string.format(L["Começa em %s"], Remaining(lottery.starts - now)) .. "|r"
  end
  return Theme.Code("cancel") .. L["Encerrada"] .. "|r" .. Theme.Code("textMuted") .. "  ·  "
    .. L["a lista continua para o sorteio"] .. "|r"
end

function Panel:ShowRow(i, item, mine)
  local row = self.rows[i]
  if not row then
    row = CreateFrame("Frame", nil, self.list, "BackdropTemplate")
    row:SetSize(self.listW, ROW_H)
    row:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    local color = i % 2 == 1 and "surface" or "bg"
    Theme.Backdrop(row, color, color)
    row.name = Theme.Text(row, "body")
    row.name:SetPoint("LEFT", ROW_PAD, 0)
    row.name:SetWidth(self.listW - VALUE_W - 2 * ROW_PAD)
    row.name:SetWordWrap(false)
    row.value = Theme.Text(row, "body")
    row.value:SetPoint("RIGHT", -ROW_PAD, 0)
    row.value:SetWidth(VALUE_W)
    row.value:SetJustifyH("RIGHT")
    row.value:SetWordWrap(false)
    self.rows[i] = row
  end
  local name = Text.Escape(item.name)
  if item.name == mine then name = Theme.Code("goldLight") .. name .. "|r" end
  row.name:SetText(i .. ".  " .. name)
  row.value:SetText(Theme.Code("gold") .. Tickets(item.tickets) .. "|r")
  row:Show()
end

function Panel:Refresh()
  local now = GetServerTime()
  local current, previous = ns.GuildLottery.Current(), ns.GuildLottery.Previous()
  if self.showPrevious and not previous then self.showPrevious = false end
  local lottery = self:Lottery()
  local manage = ns.GuildLottery.CanManage()
  local status = ns.Lottery.Status(current, now)
  local open = status == "active" or status == "upcoming"

  -- Botões
  self.create:SetShown(manage)
  self.create:SetEnabled(not open)
  self.edit:SetShown(manage)
  self.edit:SetEnabled(current ~= nil and not self.showPrevious)
  self.finish:SetShown(manage)
  self.finish:SetEnabled(open and not self.showPrevious)
  self.export:SetShown(manage)
  self.export:SetEnabled(lottery ~= nil)
  self.switch:SetShown(previous ~= nil)
  self.switch:SetText(self.showPrevious and L["Ver loteria atual"] or L["Ver loteria anterior"])

  -- Cartão
  self.kicker:SetText(self.showPrevious and L["LOTERIA ANTERIOR"] or L["LOTERIA DA GUILDA"])
  local mine = ns.Guild.PlayerName() and ns.Together.PersonOf(ns.Guild.PlayerName(), ns.db.members)
  local list = ns.GuildLottery.Participants(lottery)
  if lottery then
    self.prize:SetText(Text.Escape(lottery.prize))
    self.period:SetText(string.format(L["De %s a %s  ·  horário de Brasília"],
      ns.Time.FormatDateTime(lottery.starts, Brasilia()), ns.Time.FormatDateTime(lottery.ends, Brasilia())))
    self.status:SetText(StatusText(lottery, now))
    local tickets, amount = ns.GuildLottery.Mine(lottery)
    self.mine:SetText(string.format(L["Seus bilhetes: %s  ·  depositado no período: %s"],
      Theme.Code("goldLight") .. tickets .. "|r", ns.Flavor.MoneyText(amount)))
  else
    self.prize:SetText(Theme.Code("textMuted") .. L["Nenhuma loteria ativa."] .. "|r")
    self.period:SetText(manage and L["Clique em \"Nova loteria\" para definir o prêmio e o período."]
      or L["Quando o Grão Lorde ou um Lorde ativar uma loteria, ela aparece aqui."])
    self.status:SetText("")
    self.mine:SetText("")
  end

  -- Lista
  for i, item in ipairs(list) do self:ShowRow(i, item, mine) end
  for i = #list + 1, #self.rows do self.rows[i]:Hide() end
  self.list:SetHeight(math.max(1, #list * ROW_H))
  self.count:SetText(string.format(L["%d participante(s)  ·  %d bilhete(s)"], #list, ns.Lottery.TotalTickets(list)))
  self.empty:SetText((lottery and #list == 0) and L["Ninguém depositou 1 gold ou mais no período ainda."] or "")
end

-- Cria o painel dentro de `parent`, com `width` x `height`. Quem usa o painel
-- chama panel:Refresh() quando ele está visível.
function LotteryPanel.Create(parent, width, height)
  local self = setmetatable({ rows = {}, showPrevious = false }, Panel)
  local frame = CreateFrame("Frame", nil, parent)
  frame:SetSize(width, height)
  self.frame = frame
  -- Só com a aba aberta: o tempo que falta, uma vez por minuto.
  local waited = 0
  frame:SetScript("OnUpdate", function(_, elapsed)
    waited = waited + (elapsed or 0)
    if waited < TICK then return end
    waited = 0
    self:Refresh()
  end)
  frame:SetScript("OnShow", function() waited = 0 end)

  -- Cartão com o prêmio
  local card = CreateFrame("Frame", nil, frame, "BackdropTemplate")
  card:SetPoint("TOPLEFT")
  card:SetSize(width, CARD_H)
  Theme.Backdrop(card, "surface", "border")
  local textW = width - 2 * PAD - BUTTON_W - PAD

  local kicker = Theme.Text(card, "smallStrong", "goldDeep")
  kicker:SetPoint("TOPLEFT", PAD, -PAD)
  self.kicker = kicker
  local prize = Theme.Text(card, "title", "gold")
  prize:SetPoint("TOPLEFT", kicker, "BOTTOMLEFT", 0, -8)
  prize:SetWidth(textW)
  prize:SetWordWrap(false)
  self.prize = prize
  local period = Theme.Text(card, "body", "text")
  period:SetPoint("TOPLEFT", prize, "BOTTOMLEFT", 0, -10)
  period:SetWidth(textW)
  self.period = period
  local status = Theme.Text(card, "body")
  status:SetPoint("TOPLEFT", period, "BOTTOMLEFT", 0, -6)
  status:SetWidth(textW)
  self.status = status
  local mine = Theme.Text(card, "body", "text")
  mine:SetPoint("TOPLEFT", status, "BOTTOMLEFT", 0, -6)
  mine:SetWidth(textW)
  self.mine = mine
  local rule = Theme.Text(card, "small", "textMuted")
  rule:SetPoint("BOTTOMLEFT", PAD, 12)
  rule:SetWidth(textW)
  rule:SetText(L["1 bilhete a cada gold depositado no banco da guilda com o addon ativo, no período. "
    .. "Saques não descontam e os alts contam para o main."])

  -- Botões à direita do cartão
  local function Button(label, kind, above, onClick)
    local button = Theme.Button(card, label, kind, BUTTON_W)
    if above then
      button:SetPoint("TOPRIGHT", above, "BOTTOMRIGHT", 0, -6)
    else
      button:SetPoint("TOPRIGHT", -PAD, -PAD)
    end
    button:SetScript("OnClick", onClick)
    return button
  end
  self.create = Button(L["Nova loteria"], "primary", nil, function() ns.LotteryDialog.ShowEdit(nil) end)
  self.edit = Button(L["Editar loteria"], "outline", self.create, function()
    ns.LotteryDialog.ShowEdit(ns.GuildLottery.Current())
  end)
  self.finish = Button(L["Encerrar agora"], "outline", self.edit, function() ns.GuildLottery.EndNow() end)
  self.export = Button(L["Exportar"], "outline", self.finish, function()
    ns.LotteryDialog.ShowExport(self:Lottery())
  end)
  local switch = Theme.Button(frame, L["Ver loteria anterior"], "ghost", 170)
  switch:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -10)
  switch:SetScript("OnClick", function()
    self.showPrevious = not self.showPrevious
    self:Refresh()
  end)
  self.switch = switch

  -- Lista de participantes
  local header = Theme.Text(frame, "smallStrong", "goldDeep")
  header:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -18)
  header:SetText(L["PARTICIPANTES"])
  local count = Theme.Text(frame, "small", "textMuted")
  count:SetPoint("LEFT", header, "RIGHT", 12, 0)
  self.count = count
  local line = Theme.Divider(frame)
  line:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -44)
  line:SetPoint("TOPRIGHT", card, "BOTTOMRIGHT", 0, -44)

  local scroll = CreateFrame("ScrollFrame", nil, frame, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 0, -50)
  scroll:SetPoint("BOTTOMRIGHT", -24, 0)
  self.listW = width - 24
  local list = CreateFrame("Frame", nil, scroll)
  list:SetSize(self.listW, 1)
  scroll:SetScrollChild(list)
  self.list = list

  local empty = Theme.Text(frame, "body", "textMuted")
  empty:SetPoint("TOP", scroll, "TOP", 12, -24)
  empty:SetJustifyH("CENTER")
  self.empty = empty

  return self
end

ns.LotteryPanel = LotteryPanel
