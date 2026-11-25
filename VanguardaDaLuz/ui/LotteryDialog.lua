-- Janelas da loteria (Grão Lorde e Lordes): definir o prêmio e o período de
-- uma loteria nova ou da atual, e exportar a lista de nomes (um por
-- bilhete) para um site de sorteio. Gravação em game/GuildLottery.lua.
local _, ns = ...

local L = ns.L

local Theme, Time = ns.Theme, ns.Time
local LotteryDialog = {}

local form, export
local editing = nil -- ID da loteria em edição (nil = nova)
local exportText = ""

local function Brasilia() return ns.Config.BRASILIA_OFFSET end

local function DateText(ts)
  local f = Time.Fields(ts, Brasilia())
  return string.format("%02d/%02d/%04d", f.day, f.month, f.year)
end

-- Campo de texto com rótulo em cima. Retorna a caixa de edição.
local function Field(parent, label, width, maxLetters)
  local caption = Theme.Text(parent, "smallStrong", "goldDeep")
  caption:SetText(label)
  local box = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  box:SetSize(width, 30)
  box:SetPoint("TOPLEFT", caption, "BOTTOMLEFT", 0, -4)
  Theme.Backdrop(box, "bgDeep", "borderField")
  local edit = CreateFrame("EditBox", nil, box)
  edit:SetPoint("TOPLEFT", 8, 0)
  edit:SetPoint("BOTTOMRIGHT", -8, 0)
  edit:SetAutoFocus(false)
  edit:SetFontObject(Theme.Font("body"))
  edit:SetTextColor(unpack(Theme.colors.text))
  if maxLetters then edit:SetMaxLetters(maxLetters) end
  edit:SetScript("OnEscapePressed", function() parent:Hide() end)
  edit:SetScript("OnTabPressed", function(self) if self.nextField then self.nextField:SetFocus() end end)
  box:EnableMouse(true)
  box:SetScript("OnMouseDown", function() edit:SetFocus() end)
  edit.caption, edit.box = caption, box
  return edit
end

---------------------------------------------------------------------------
-- Definir a loteria
---------------------------------------------------------------------------

local function SetMessage(text)
  form.message:SetText(text or "")
end

local function Save()
  local lottery, err = ns.GuildLottery.Save(editing, {
    prize = form.prize:GetText(),
    startDate = form.starts:GetText(),
    endDate = form.ends:GetText(),
  })
  if not lottery then
    SetMessage(err)
    return
  end
  ns.Print(string.format(editing and L["Loteria alterada: %s."] or L["Loteria ativada: %s."],
    ns.Text.Escape(lottery.prize)))
  form:Hide()
end

local function BuildForm()
  form = Theme.Window("VanguardaDaLuzLotteryDialog", 520, 300, L["Nova loteria"])
  form:SetFrameStrata("DIALOG")
  local inner = 520 - 32

  local prize = Field(form, L["PRÊMIO"], inner, ns.Lottery.PRIZE_MAX)
  prize.caption:SetPoint("TOPLEFT", 16, -72)
  form.prize = prize

  local starts = Field(form, L["INÍCIO (dd/mm/aaaa)"], 170, 10)
  starts.caption:SetPoint("TOPLEFT", prize.box, "BOTTOMLEFT", 0, -12)
  form.starts = starts
  local ends = Field(form, L["FIM (dd/mm/aaaa)"], 170, 10)
  ends.caption:SetPoint("LEFT", starts.caption, "LEFT", 186, 0)
  form.ends = ends
  prize.nextField, starts.nextField, ends.nextField = starts, ends, prize

  local note = Theme.Text(form, "small", "textMuted")
  note:SetPoint("TOPLEFT", starts.box, "BOTTOMLEFT", 0, -10)
  note:SetPoint("RIGHT", -16, 0)
  note:SetText(L["Horário de Brasília: do começo do dia de início ao fim do dia final. "
    .. "Vale 1 bilhete a cada gold depositado no banco com o addon ativo."])

  local message = Theme.Text(form, "body", "cancel")
  message:SetPoint("TOPLEFT", note, "BOTTOMLEFT", 0, -8)
  message:SetPoint("RIGHT", -16, 0)
  form.message = message

  local save = Theme.Button(form, L["Salvar"], "primary", 140)
  save:SetPoint("BOTTOMRIGHT", -16, 14)
  save:SetScript("OnClick", Save)
  form.save = save
  local cancel = Theme.Button(form, L["Fechar"], "ghost", 90)
  cancel:SetPoint("RIGHT", save, "LEFT", -8, 0)
  cancel:SetScript("OnClick", function() form:Hide() end)
end

-- Abre o formulário: `lottery` = a loteria a editar, ou nil para uma nova.
function LotteryDialog.ShowEdit(lottery)
  if not ns.GuildLottery.CanManage() then
    ns.Print(L["Somente o Grão Lorde e os Lordes podem definir a loteria."])
    return
  end
  if not form then BuildForm() end
  editing = lottery and lottery.id or nil
  form.heading:SetText(lottery and L["Editar loteria"] or L["Nova loteria"])
  if lottery then
    form.prize:SetText(lottery.prize)
    form.starts:SetText(DateText(lottery.starts))
    form.ends:SetText(DateText(lottery.ends))
  else
    -- Começa hoje e vai até o fim do mês.
    local now = GetServerTime()
    local f = Time.Fields(now, Brasilia())
    form.prize:SetText("")
    form.starts:SetText(DateText(now))
    form.ends:SetText(string.format("%02d/%02d/%04d", Time.DaysInMonth(f.year, f.month), f.month, f.year))
  end
  SetMessage(nil)
  form:Show()
  form.prize:SetFocus()
end

---------------------------------------------------------------------------
-- Exportar
---------------------------------------------------------------------------

local function Select()
  export.edit:SetText(exportText)
  export.edit:SetFocus()
  export.edit:HighlightText()
end

local function BuildExport()
  export = Theme.Window("VanguardaDaLuzLotteryExport", 560, 380, L["Exportar participantes"])
  export:SetFrameStrata("DIALOG")

  local help = Theme.Text(export, "body")
  help:SetPoint("TOPLEFT", 16, -70)
  help:SetPoint("TOPRIGHT", -16, -70)
  help:SetSpacing(3)
  help:SetText(L["O nome de cada pessoa aparece uma vez por bilhete. Copie com Ctrl+C e cole no site de sorteio."])

  local box = CreateFrame("Frame", nil, export, "BackdropTemplate")
  box:SetPoint("TOPLEFT", help, "BOTTOMLEFT", 0, -12)
  box:SetPoint("RIGHT", -16, 0)
  box:SetHeight(190)
  Theme.Backdrop(box, "bgDeep", "borderField")

  local scroll = CreateFrame("ScrollFrame", nil, box, "UIPanelScrollFrameTemplate")
  scroll:SetPoint("TOPLEFT", 8, -8)
  scroll:SetPoint("BOTTOMRIGHT", -28, 8)
  local edit = CreateFrame("EditBox", nil, scroll)
  edit:SetMultiLine(true)
  edit:SetAutoFocus(false)
  edit:SetFontObject(Theme.Font("body"))
  edit:SetTextColor(unpack(Theme.colors.text))
  edit:SetWidth(480)
  edit:SetMaxLetters(0)
  if edit.SetMaxBytes then edit:SetMaxBytes(0) end
  -- Somente leitura: qualquer edição volta ao texto selecionado.
  edit:SetScript("OnTextChanged", function(_, userInput) if userInput then Select() end end)
  edit:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
  edit:SetScript("OnEscapePressed", function() export:Hide() end)
  scroll:SetScrollChild(edit)
  export.edit = edit

  local summary = Theme.Text(export, "small", "textMuted")
  summary:SetPoint("TOPLEFT", box, "BOTTOMLEFT", 0, -8)
  summary:SetPoint("RIGHT", -16, 0)
  export.summary = summary

  local close = Theme.Button(export, L["Fechar"], "primary", 110)
  close:SetPoint("BOTTOMRIGHT", -16, 14)
  close:SetScript("OnClick", function() export:Hide() end)
end

-- Abre a exportação dos participantes de `lottery`.
function LotteryDialog.ShowExport(lottery)
  if not ns.GuildLottery.CanManage() then
    ns.Print(L["Somente o Grão Lorde e os Lordes podem definir a loteria."])
    return
  end
  if not lottery then return end
  if not export then BuildExport() end
  local list = ns.GuildLottery.Participants(lottery)
  exportText = ns.GuildLottery.ExportText(lottery)
  export.summary:SetText(string.format(L["%d participante(s)  ·  %d bilhete(s)"], #list,
    ns.Lottery.TotalTickets(list)))
  export:Show()
  Select()
end

LotteryDialog.form = function() return form end   -- para o teste de fumaça
LotteryDialog.export = function() return export end

ns.LotteryDialog = LotteryDialog
