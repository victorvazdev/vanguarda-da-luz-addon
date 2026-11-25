-- Loteria da guilda: o Grão Lorde ou um Lorde define o prêmio e o período, e
-- cada gold depositado no banco da guilda nesse período vale 1 bilhete. Lógica
-- pura.
--
-- Os depósitos vêm do próprio addon de quem deposita (game/GuildLottery.lua
-- observa DepositGuildBankMoney), não do registro do banco: só participa quem
-- deposita com o addon ativo. Saques não descontam. Cada depósito tem o
-- horário exato do servidor, então um depósito repetido (mesma pessoa, valor
-- e segundo) é o mesmo e não entra de novo.
--
-- `deposits` = lista de { w = quem, a = valor em cobre, t = horário do servidor }
-- (mesmo formato e mesma mensagem de lista de logic/Donations.lua).
--
-- Loterias: { id, at, by, prize, starts, ends }. `id` = horário em que foi
-- ativada (a mais nova é a atual), `at` = horário em que foi salva por último
-- (numa mesma loteria vale a salva por último), `starts`/`ends` = início e fim
-- (inclusive) no horário do servidor. Ficam só a atual e a anterior.
local _, ns = ...

local Text = ns.Text
local Lottery = {}

Lottery.COPPER_PER_TICKET = 10000 -- 1 gold
Lottery.PRIZE_MAX = 200           -- caracteres do prêmio
Lottery.KEEP = 60 * 86400         -- depósitos guardados (fora das duas loterias)
Lottery.KEPT_LOTTERIES = 2        -- a atual e a anterior

Lottery.ERRORS = {
  prize = "Escreva o prêmio da loteria (até 200 caracteres).",
  date = "Use datas no formato dd/mm/aaaa.",
  order = "A data final precisa ser igual ou depois da data de início.",
  ended = "A data final já passou.",
}

local function Field(value)
  value = tostring(value)
  return #value .. ":" .. value
end

local function Int(value)
  if not value or not string.find(value, "^%d+$") then return nil end
  return tonumber(value)
end

local function WholeNumber(value, min, max)
  return type(value) == "number" and value == math.floor(value) and value >= min and value <= max
end

local function ValidName(name)
  return type(name) == "string" and name ~= "" and not string.find(name, "[|%c]")
end

---------------------------------------------------------------------------
-- Depósitos
---------------------------------------------------------------------------

local function Key(entry)
  return entry.w .. "\0" .. entry.a .. "\0" .. entry.t
end

-- Junta depósitos à lista, sem repetir os que já estão (mesma pessoa, valor e
-- segundo). Retorna a lista dos que entraram.
function Lottery.Absorb(deposits, entries)
  local added = {}
  if not entries or #entries == 0 then return added end
  local known = {}
  for _, kept in ipairs(deposits) do known[Key(kept)] = true end
  for _, entry in ipairs(entries) do
    if ns.Donations.IsValid(entry) then
      local key = Key(entry)
      if not known[key] then
        known[key] = true
        local copy = { w = entry.w, a = entry.a, t = entry.t }
        deposits[#deposits + 1] = copy
        added[#added + 1] = copy
      end
    end
  end
  return added
end

-- Horário a partir do qual os depósitos ficam guardados: os últimos
-- Lottery.KEEP segundos, ou desde o início da loteria mais antiga guardada.
function Lottery.KeepFrom(lotteries, now)
  local from = now - Lottery.KEEP
  for _, lottery in ipairs(lotteries or {}) do
    if lottery.starts < from then from = lottery.starts end
  end
  return from
end

-- Apaga os depósitos antigos (antes de `from`) e, com `members` = { [nome] =
-- algo }, os de quem saiu da guilda. Retorna quantos saíram.
function Lottery.Prune(deposits, from, members)
  local kept, removed = 0, 0
  for i = 1, #deposits do
    local entry = deposits[i]
    deposits[i] = nil
    if entry.t >= from and (not members or members[entry.w]) then
      kept = kept + 1
      deposits[kept] = entry
    else
      removed = removed + 1
    end
  end
  return removed
end

---------------------------------------------------------------------------
-- Loterias
---------------------------------------------------------------------------

-- Prêmio limpo (uma linha, sem "|"), ou nil se vazio ou longo demais.
function Lottery.CleanPrize(text)
  local prize = ns.Recruit.Clean(text)
  if prize == "" or Text.Length(prize) > Lottery.PRIZE_MAX then return nil end
  return prize
end

-- Período a partir das datas "dd/mm/aaaa" de início e fim, no fuso `offset`:
-- do começo do dia de início ao fim do dia final. Retorna starts, ends ou nil e
-- o código do erro ("date" ou "order").
function Lottery.Period(startText, endText, offset)
  local y1, m1, d1 = ns.GameEvents.ParseDate(startText)
  local y2, m2, d2 = ns.GameEvents.ParseDate(endText)
  if not (y1 and y2) then return nil, "date" end
  local starts = ns.Time.FromFields(y1, m1, d1, 0, 0, offset)
  local ends = ns.Time.FromFields(y2, m2, d2, 0, 0, offset) + 86400 - 1
  if ends < starts then return nil, "order" end
  return starts, ends
end

-- Loteria válida? (recebida de outro membro ou guardada)
function Lottery.IsValid(lottery)
  return type(lottery) == "table" and WholeNumber(lottery.id, 1, 2 ^ 40) and WholeNumber(lottery.at, 1, 2 ^ 40)
    and ValidName(lottery.by) and type(lottery.prize) == "string" and Lottery.CleanPrize(lottery.prize) == lottery.prize
    and WholeNumber(lottery.starts, 0, 2 ^ 40) and WholeNumber(lottery.ends, 0, 2 ^ 40)
    and lottery.ends >= lottery.starts
end

-- "none" (sem loteria), "upcoming" (ainda não começou), "active" ou "ended".
function Lottery.Status(lottery, now)
  if not lottery then return "none" end
  if now < lottery.starts then return "upcoming" end
  if now > lottery.ends then return "ended" end
  return "active"
end

local function Newer(a, b)
  if a.at ~= b.at then return a.at > b.at end
  return a.by > b.by
end

-- Junta loterias recebidas às guardadas: numa mesma loteria (mesmo id) vale a
-- salva por último; ficam só as Lottery.KEPT_LOTTERIES mais novas (por id),
-- da mais nova para a mais antiga. Retorna true se mudou algo.
function Lottery.Merge(lotteries, incoming)
  local changed = false
  for _, lottery in ipairs(incoming or {}) do
    if Lottery.IsValid(lottery) then
      local found = false
      for i, kept in ipairs(lotteries) do
        if kept.id == lottery.id then
          found = true
          if Newer(lottery, kept) then
            lotteries[i] = lottery
            changed = true
          end
        end
      end
      if not found then
        lotteries[#lotteries + 1] = lottery
        changed = true
      end
    end
  end
  table.sort(lotteries, function(a, b) return a.id > b.id end)
  for i = #lotteries, Lottery.KEPT_LOTTERIES + 1, -1 do
    if lotteries[i] then changed = true end
    lotteries[i] = nil
  end
  return changed
end

-- Lista de loterias: "<quantidade>" e, de cada uma, id, at, quem salvou,
-- início, fim e prêmio.
function Lottery.Encode(lotteries)
  local parts = { Field(#lotteries) }
  for _, l in ipairs(lotteries) do
    parts[#parts + 1] = Field(l.id) .. Field(l.at) .. Field(l.by) .. Field(l.starts) .. Field(l.ends)
      .. Field(l.prize)
  end
  return table.concat(parts)
end

function Lottery.Decode(payload)
  local f = type(payload) == "string" and ns.Codec.ReadFields(payload)
  if not f then return nil end
  local count = Int(f[1])
  if not count or count > Lottery.KEPT_LOTTERIES or #f ~= 1 + 6 * count then return nil end
  local list = {}
  for k = 1, count do
    local base = 6 * (k - 1) + 1
    local lottery = { id = Int(f[base + 1]), at = Int(f[base + 2]), by = f[base + 3], starts = Int(f[base + 4]),
      ends = Int(f[base + 5]), prize = f[base + 6] }
    if not Lottery.IsValid(lottery) then return nil end
    list[k] = lottery
  end
  return list
end

---------------------------------------------------------------------------
-- Bilhetes
---------------------------------------------------------------------------

-- Participantes de uma loteria: { { name, tickets, amount }, ... }, com o
-- total depositado no período por pessoa (os alts somam no main), 1 bilhete
-- a cada gold inteiro, só quem tem bilhete, do maior para o menor.
function Lottery.Participants(deposits, lottery, membersStore)
  local list = {}
  if not lottery then return list end
  local totals = {}
  for _, entry in ipairs(deposits) do
    if entry.t >= lottery.starts and entry.t <= lottery.ends then
      local person = ns.Together.PersonOf(entry.w, membersStore)
      totals[person] = (totals[person] or 0) + entry.a
    end
  end
  for name, amount in pairs(totals) do
    local tickets = math.floor(amount / Lottery.COPPER_PER_TICKET)
    if tickets > 0 then list[#list + 1] = { name = name, tickets = tickets, amount = amount } end
  end
  table.sort(list, function(a, b)
    if a.tickets ~= b.tickets then return a.tickets > b.tickets end
    return a.name < b.name
  end)
  return list
end

-- Total de bilhetes de uma lista de participantes.
function Lottery.TotalTickets(list)
  local total = 0
  for _, item in ipairs(list) do total = total + item.tickets end
  return total
end

-- Texto para colar num site de sorteio: o nome de cada pessoa uma vez por
-- bilhete, um por linha (quem tem 3 bilhetes aparece em 3 linhas).
function Lottery.ExportText(list)
  local lines = {}
  for _, item in ipairs(list) do
    for _ = 1, item.tickets do lines[#lines + 1] = item.name end
  end
  return table.concat(lines, "\n")
end

ns.Lottery = Lottery
return Lottery
