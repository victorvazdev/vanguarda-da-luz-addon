local addon = require("helpers.addon")

describe("Loteria da guilda", function()
  local ns, Lottery
  local DAY = 86400
  local BRT = -3 * 3600
  -- 01/12/2026 00:00 de Brasília
  local DEC1 = 1796094000

  before_each(function()
    ns = addon.Load()
    Lottery = ns.Lottery
  end)

  local function Lot(fields)
    local l = { id = 100, at = 100, by = "Grão", prize = "Montaria", starts = DEC1, ends = DEC1 + 31 * DAY - 1 }
    for k, v in pairs(fields or {}) do l[k] = v end
    return l
  end

  it("converte as datas de Brasília no período, do começo ao fim do dia", function()
    local starts, ends = Lottery.Period("01/12/2026", "31/12/2026", BRT)
    assert.are.equal(DEC1, starts)
    assert.are.equal(DEC1 + 31 * DAY - 1, ends)
    assert.are.same({ DEC1, DEC1 + DAY - 1 }, { Lottery.Period(" 1/12/2026", "01/12/2026", BRT) })
    assert.are.same({ nil, "date" }, { Lottery.Period("31/02/2026", "01/03/2026", BRT) })
    assert.are.same({ nil, "date" }, { Lottery.Period("2026-12-01", "31/12/2026", BRT) })
    assert.are.same({ nil, "order" }, { Lottery.Period("02/12/2026", "01/12/2026", BRT) })
  end)

  it("limpa o prêmio e recusa vazio ou longo", function()
    assert.are.equal("Montaria rara", Lottery.CleanPrize("  Montaria\n rara "))
    assert.is_nil(Lottery.CleanPrize("   "))
    assert.is_nil(Lottery.CleanPrize(string.rep("á", 201)))
    assert.are.equal(string.rep("á", 200), Lottery.CleanPrize(string.rep("á", 200)))
  end)

  it("diz a situação da loteria", function()
    local l = Lot()
    assert.are.equal("none", Lottery.Status(nil, DEC1))
    assert.are.equal("upcoming", Lottery.Status(l, DEC1 - 1))
    assert.are.equal("active", Lottery.Status(l, DEC1))
    assert.are.equal("active", Lottery.Status(l, l.ends))
    assert.are.equal("ended", Lottery.Status(l, l.ends + 1))
  end)

  it("conta 1 bilhete por gold no período, por pessoa com os alts no main", function()
    local deposits = {
      { w = "Ana", a = 25000, t = DEC1 + 10 },          -- 2g 50s
      { w = "AnaAlt", a = 5000, t = DEC1 + 20 },        -- + 50s do alt = 3g
      { w = "Bruno", a = 10000, t = DEC1 - 1 },         -- antes do início
      { w = "Bruno", a = 9999, t = DEC1 + 5 },          -- menos de 1 gold
      { w = "Caio", a = 10000, t = DEC1 + 31 * DAY - 1 }, -- no último segundo
      { w = "Dora", a = 10000, t = DEC1 + 31 * DAY },   -- depois do fim
    }
    local list = Lottery.Participants(deposits, Lot(), { AnaAlt = { i = 200, m = "Ana" } })
    assert.are.same({
      { name = "Ana", tickets = 3, amount = 30000 },
      { name = "Caio", tickets = 1, amount = 10000 },
    }, list)
    assert.are.equal(4, Lottery.TotalTickets(list))
    assert.are.same({}, Lottery.Participants(deposits, nil, {}))
    assert.are.equal("Ana\nAna\nAna\nCaio", Lottery.ExportText(list))
    assert.are.equal("", Lottery.ExportText({}))
  end)

  it("não repete o mesmo depósito, mas conta dois iguais em segundos diferentes", function()
    local deposits = {}
    local one = { w = "Ana", a = 10000, t = DEC1 }
    assert.are.equal(1, #Lottery.Absorb(deposits, { one }))
    assert.are.equal(0, #Lottery.Absorb(deposits, { one, { w = "Ana", a = 10000, t = DEC1 } }))
    assert.are.equal(1, #Lottery.Absorb(deposits, { { w = "Ana", a = 10000, t = DEC1 + 1 } }))
    assert.are.equal(0, #Lottery.Absorb(deposits, { { w = "Ana", a = 0, t = DEC1 } }))
    assert.are.equal(2, #deposits)
    -- mesma lista da mensagem de doações
    assert.are.same(deposits, ns.Donations.Decode(ns.Donations.Encode(deposits)))
  end)

  it("compara rápido mesmo com muitos depósitos", function()
    local deposits, list = {}, {}
    for i = 1, 5000 do list[i] = { w = "Membro " .. (i % 50), a = 10000, t = DEC1 + i } end
    assert.are.equal(5000, #Lottery.Absorb(deposits, list))
    local started = os.clock()
    assert.are.equal(0, #Lottery.Absorb(deposits, list))
    assert.is_true(os.clock() - started < 0.5)
  end)

  it("guarda 60 dias de depósitos, ou desde a loteria mais antiga guardada", function()
    local now = DEC1 + 90 * DAY
    assert.are.equal(now - 60 * DAY, Lottery.KeepFrom({}, now))
    assert.are.equal(DEC1, Lottery.KeepFrom({ Lot() }, now))
    local deposits = { { w = "Ana", a = 1, t = DEC1 - 1 }, { w = "Ana", a = 2, t = DEC1 },
      { w = "Saiu", a = 3, t = DEC1 + 1 } }
    assert.are.equal(1, Lottery.Prune(deposits, DEC1))
    assert.are.equal(2, #deposits)
    assert.are.equal(1, Lottery.Prune(deposits, DEC1, { Ana = true }))
    assert.are.same({ { w = "Ana", a = 2, t = DEC1 } }, deposits)
  end)

  it("junta loterias: a salva por último vale e ficam só a atual e a anterior", function()
    local lotteries = {}
    assert.is_true(Lottery.Merge(lotteries, { Lot() }))
    assert.is_false(Lottery.Merge(lotteries, { Lot() }))
    assert.is_true(Lottery.Merge(lotteries, { Lot({ at = 150, prize = "Ouro" }) }))
    assert.are.equal("Ouro", lotteries[1].prize)
    assert.is_false(Lottery.Merge(lotteries, { Lot({ at = 120, prize = "Velha" }) }))
    assert.is_true(Lottery.Merge(lotteries, { Lot({ id = 200, at = 200, prize = "Nova" }) }))
    assert.is_true(Lottery.Merge(lotteries, { Lot({ id = 300, at = 300, prize = "Mais nova" }) }))
    assert.are.same({ 300, 200 }, { lotteries[1].id, lotteries[2].id })
    assert.are.equal(2, #lotteries)
    -- inválida não entra
    assert.is_false(Lottery.Merge(lotteries, { Lot({ id = 400, ends = DEC1 - 1 }) }))
  end)

  it("codifica e decodifica as loterias e recusa dados ruins", function()
    local list = { Lot({ id = 200, prize = "Montaria | rara" }), Lot() }
    list[1].prize = Lottery.CleanPrize(list[1].prize)
    assert.are.same(list, Lottery.Decode(Lottery.Encode(list)))
    assert.are.same({}, Lottery.Decode(Lottery.Encode({})))
    assert.is_nil(Lottery.Decode("lixo"))
    assert.is_nil(Lottery.Decode(Lottery.Encode({ Lot(), Lot(), Lot() })))
    assert.is_nil(Lottery.Decode(Lottery.Encode({ Lot({ prize = "" }) })))
  end)

  it("viaja pelo protocolo", function()
    local P = ns.Protocol
    assert.are.same({ kind = "lotteryDeposit", payload = "1:1" }, P.Parse(P.LotteryDeposit("1:1")))
    assert.are.same({ kind = "lotteryRequest", count = 7 }, P.Parse(P.LotteryRequest(7)))
    assert.are.same({ kind = "lotteryRequest", count = 0 }, P.Parse(P.LotteryRequest()))
    assert.are.same({ kind = "lotteryList", payload = "1:0" }, P.Parse(P.LotteryList("1:0")))
    assert.are.same({ kind = "lotteries", payload = "1:0" }, P.Parse(P.Lotteries("1:0")))
    assert.are.same({ kind = "lotteriesRequest" }, P.Parse(P.LotteriesRequest()))
  end)
end)
