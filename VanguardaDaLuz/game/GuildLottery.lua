-- Loteria da guilda: registro próprio de depósitos no banco feitos com o
-- addon ativo e as loterias definidas pelo Grão Lorde ou por um Lorde. Regras
-- em logic/Lottery.lua.
--
-- O depósito é visto pela própria função do jogo (DepositGuildBankMoney,
-- com hooksecurefunc, que só observa) e confirmado quando o ouro do
-- personagem cai exatamente esse valor logo depois (PLAYER_MONEY): uma
-- tentativa sem ouro ou com o banco fechado não conta. Não usa o registro do
-- banco nem mexe no ranking de ouro doado (game/GuildDonations.lua).
--
-- Mensagens: m (o próprio depósito, na hora), n/o (pedido com quantos tem e
-- resposta de quem tem mais), p/q (as loterias; só aceitas e respondidas pelo
-- Grão Lorde e pelos Lordes). Um depósito em m só vale para o próprio
-- remetente.
--
-- Desempenho: nada roda por tempo. Os depósitos antigos saem ao entrar no
-- jogo e a cada depósito novo (logic/Lottery.KeepFrom); a lista de
-- participantes fica guardada até mudar um depósito, uma loteria ou os mains.
local _, ns = ...

local L = ns.L

local Lottery = ns.Lottery
local GuildLottery = {}

local response = nil         -- resposta agendada a um pedido de depósitos
local lotteriesResponse = nil -- resposta agendada a um pedido de loterias
local pending = nil          -- depósito chamado, esperando o ouro cair: { amount, money, at }
local version = 0            -- muda a cada alteração (lista de participantes guardada)
local cache = {}             -- [id da loteria] = { version, list }

local function Data()
  return ns.db.lottery
end

local function Changed()
  version = version + 1
  ns.Fire("LOTTERY_UPDATED")
end

-- Apaga os depósitos antigos (fora das loterias guardadas e dos últimos dias).
local function PruneOld()
  local data = Data()
  if Lottery.Prune(data.deposits, Lottery.KeepFrom(data.lotteries, GetServerTime())) > 0 then version = version + 1 end
end

function GuildLottery.Init()
  local data = ns.db.lottery or {}
  data.deposits = data.deposits or {}
  data.lotteries = data.lotteries or {}
  ns.db.lottery = data
  PruneOld()
  ns.Flavor.HookGuildBankDeposit(GuildLottery.OnDepositCalled)
  -- Main ou alt mudou: os bilhetes por pessoa mudam.
  ns.On("MEMBERS_UPDATED", function() version = version + 1 end)
end

-- Quantos depósitos o registro tem (vai no pedido: só responde quem tem mais).
function GuildLottery.Count()
  return #Data().deposits
end

-- A loteria atual e a anterior (nil se não houver).
function GuildLottery.Current()
  return Data().lotteries[1]
end

function GuildLottery.Previous()
  return Data().lotteries[2]
end

-- O jogador pode criar, editar, encerrar e exportar?
function GuildLottery.CanManage()
  return ns.Guild.IsMember() and ns.Guild.IsPlayerTrusted()
end

-- Participantes de uma loteria ({ name, tickets, amount }), guardados até mudar algo.
function GuildLottery.Participants(lottery)
  if not lottery then return {} end
  local kept = cache[lottery.id]
  if kept and kept.version == version and kept.at == lottery.at then return kept.list end
  local list = Lottery.Participants(Data().deposits, lottery, ns.db.members)
  cache[lottery.id] = { version = version, at = lottery.at, list = list }
  return list
end

-- Bilhetes e total depositado da pessoa do jogador (o main, com os alts).
function GuildLottery.Mine(lottery)
  local me = ns.Guild.PlayerName()
  if not me then return 0, 0 end
  local person = ns.Together.PersonOf(me, ns.db.members)
  for _, item in ipairs(GuildLottery.Participants(lottery)) do
    if item.name == person then return item.tickets, item.amount end
  end
  -- Menos de 1 gold no período: sem bilhete, mas mostra o que já depositou.
  local amount = 0
  if lottery then
    for _, entry in ipairs(Data().deposits) do
      if entry.t >= lottery.starts and entry.t <= lottery.ends
        and ns.Together.PersonOf(entry.w, ns.db.members) == person then
        amount = amount + entry.a
      end
    end
  end
  return 0, amount
end

-- Texto para o site de sorteio: o nome uma vez por bilhete, um por linha.
function GuildLottery.ExportText(lottery)
  return Lottery.ExportText(GuildLottery.Participants(lottery))
end

-- Apaga os depósitos de quem saiu da guilda. `members` = { [nome] = linha }.
function GuildLottery.Prune(members)
  local data = Data()
  if Lottery.Prune(data.deposits, Lottery.KeepFrom(data.lotteries, GetServerTime()), members) > 0 then
    version = version + 1
  end
end

---------------------------------------------------------------------------
-- Depósitos do próprio jogador
---------------------------------------------------------------------------

-- DepositGuildBankMoney foi chamada: espera o ouro cair esse valor.
function GuildLottery.OnDepositCalled(amount)
  if type(amount) ~= "number" or amount < 1 or amount ~= math.floor(amount) then return end
  pending = { amount = amount, money = ns.Flavor.Money(), at = GetTime() }
end

-- O ouro do personagem mudou: confirma o depósito chamado.
function GuildLottery.OnMoney()
  local deposit = pending
  if not deposit then return end
  if GetTime() - deposit.at > ns.Config.LOTTERY_DEPOSIT_WINDOW then
    pending = nil
    return
  end
  local spent = deposit.money - ns.Flavor.Money()
  if spent ~= deposit.amount then return end -- outra mudança de ouro: continua esperando
  pending = nil
  local me = ns.Guild.PlayerName()
  if not (me and ns.Guild.IsMember()) then return end
  local added = Lottery.Absorb(Data().deposits, { { w = me, a = deposit.amount, t = GetServerTime() } })
  if #added == 0 then return end
  PruneOld()
  Changed()
  ns.Comm.SendLotteryDeposit(ns.Protocol.LotteryDeposit(ns.Donations.Encode(added)), added[1].t)
end

---------------------------------------------------------------------------
-- Loterias (Grão Lorde e Lordes)
---------------------------------------------------------------------------

function GuildLottery.ErrorText(code)
  local text = Lottery.ERRORS[code]
  return text and L[text] or code
end

local function Announce()
  ns.Comm.SendLotteries(ns.Protocol.Lotteries(Lottery.Encode(Data().lotteries)))
end

local function SaveRecord(record)
  lotteriesResponse = nil
  Lottery.Merge(Data().lotteries, { record })
  PruneOld()
  Changed()
  Announce()
  return record
end

-- Cria (`id` nil) ou edita a loteria `id`. `input` = { prize, startDate,
-- endDate } com as datas em "dd/mm/aaaa" (horário de Brasília). Retorna a
-- loteria ou nil e o erro.
function GuildLottery.Save(id, input)
  if not GuildLottery.CanManage() then
    return nil, L["Somente o Grão Lorde e os Lordes podem definir a loteria."]
  end
  local prize = Lottery.CleanPrize(input.prize)
  if not prize then return nil, GuildLottery.ErrorText("prize") end
  local starts, ends = Lottery.Period(input.startDate, input.endDate, ns.Config.BRASILIA_OFFSET)
  if not starts then return nil, GuildLottery.ErrorText(ends) end
  local now = GetServerTime()
  local old
  for _, lottery in ipairs(Data().lotteries) do
    if lottery.id == id then old = lottery end
  end
  -- Uma loteria nova precisa terminar no futuro; a editada pode já ter
  -- terminado (corrigir o prêmio depois do fim, por exemplo).
  if not old and ends < now then return nil, GuildLottery.ErrorText("ended") end
  local current = GuildLottery.Current()
  local record = {
    id = old and old.id or math.max(now, current and current.id + 1 or 0),
    at = math.max(now, old and old.at + 1 or 0),
    by = ns.Guild.PlayerName() or UnitName("player"),
    prize = prize, starts = starts, ends = ends,
  }
  return SaveRecord(record)
end

-- Encerra a loteria atual agora (a lista continua para o sorteio): o fim
-- passa a ser o segundo anterior, então os depósitos de agora em diante ficam
-- de fora.
function GuildLottery.EndNow()
  local current = GuildLottery.Current()
  if not (GuildLottery.CanManage() and current) then return nil end
  local now = GetServerTime()
  if now > current.ends then return current end
  local ends = now - 1
  return SaveRecord({
    id = current.id, at = math.max(now, current.at + 1), by = ns.Guild.PlayerName() or UnitName("player"),
    prize = current.prize, starts = math.min(current.starts, ends), ends = ends,
  })
end

---------------------------------------------------------------------------
-- Mensagens recebidas
---------------------------------------------------------------------------

-- Depósito de outro membro: só vale o do próprio remetente.
function GuildLottery.OnDeposit(message, sender)
  local entries = ns.Donations.Decode(message.payload)
  if not entries then return end
  local own = {}
  for _, entry in ipairs(entries) do
    if entry.w == sender then own[#own + 1] = entry end
  end
  if #Lottery.Absorb(Data().deposits, own) > 0 then Changed() end
end

-- Alguém pediu os depósitos: responde depois de uma espera aleatória, se
-- tiver mais que ele e ninguém responder antes.
function GuildLottery.OnRequest(message)
  if response or GuildLottery.Count() <= ((message and message.count) or 0) then return end
  response = true
  local delay = ns.Protocol.RandomDelay(ns.Config.RESPONSE_DELAY_MIN, ns.Config.RESPONSE_DELAY_MAX)
  C_Timer.After(delay, function()
    if response then
      ns.Comm.SendLotteryList(ns.Protocol.LotteryList(ns.Donations.Encode(Data().deposits)))
    end
    response = nil
  end)
end

-- Depósitos repassados por outro membro (resposta a um pedido).
function GuildLottery.OnList(message)
  response = nil
  local entries = ns.Donations.Decode(message.payload)
  if not entries then return end
  local data = Data()
  local from = Lottery.KeepFrom(data.lotteries, GetServerTime())
  local recent = {}
  for _, entry in ipairs(entries) do
    if entry.t >= from then recent[#recent + 1] = entry end
  end
  if #Lottery.Absorb(data.deposits, recent) > 0 then Changed() end
end

-- Loterias recebidas: só valem do Grão Lorde ou de um Lorde.
function GuildLottery.OnLotteries(message, sender)
  local list = Lottery.Decode(message.payload)
  if not list then return end
  lotteriesResponse = nil
  ns.Guild.CheckSender(sender, function(trusted)
    if trusted and Lottery.Merge(Data().lotteries, list) then
      PruneOld()
      Changed()
    end
  end)
end

-- Alguém pediu as loterias: o Grão Lorde ou um Lorde responde depois de uma
-- espera aleatória, se ninguém responder antes.
function GuildLottery.OnLotteriesRequest()
  if lotteriesResponse or not GuildLottery.Current() or not ns.Guild.IsPlayerTrusted() then return end
  lotteriesResponse = true
  local delay = ns.Protocol.RandomDelay(ns.Config.RESPONSE_DELAY_MIN, ns.Config.RESPONSE_DELAY_MAX)
  C_Timer.After(delay, function()
    if lotteriesResponse then Announce() end
    lotteriesResponse = nil
  end)
end

ns.GuildLottery = GuildLottery
