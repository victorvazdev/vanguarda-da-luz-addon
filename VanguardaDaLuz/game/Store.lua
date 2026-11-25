-- SavedVariables (VanguardaDaLuzDB, por conta).
--
-- VanguardaDaLuzDB = {
--   schema = 1,
--   export = { raw, exportNumber, windowStart, windowEnd, count,
--              receivedAt, source = "import"|"guild", sender },
--   events = { [id] = { id, title, startsAt, description, organizer, status, updatedAt,
--              pending, origin, max, guests, by } },  -- os 5 últimos: logic/GameEvents.lua
--   deleted = { [id] = evento com status "excluido" },  -- exclusões do jogo: logic/GameEvents.lua
--   attendance = { [siteId] = { [personagem] = { s, t } } },     -- logic/Attendance.lua
--   professions = { [personagem] = { t, p = { { n, l, m } } } }, -- logic/Professions.lua
--   members = { [personagem] = { t, i, m } },                   -- logic/Members.lua
--   together = { [personagem] = segundos },                       -- logic/Together.lua
--   kills = { [personagem] = abates honrosos },                   -- logic/Kills.lua
--   donations = { { w = quem, a = cobre, t = horário aproximado } }, -- logic/Donations.lua
--   lottery = { deposits = { { w, a, t } }, lotteries = { atual, anterior } }, -- logic/Lottery.lua
--   settings = { minimap = { angle, hide }, main = personagem,
--                mainAsked = { [personagem] = true },  -- responderam "Não" ao popup do main
--                mainPromptOff = true,                 -- "Não perguntar mais"
--                keybind = "SHIFT-V",                  -- atalho para abrir o addon
--                guildWindow = { [funcionalidade] = false },  -- desligadas
--                map = { share = false, show = false, minimap = false }, -- mapa: desligados
--                nearby = { plates = false, tooltip = false, scale = 2 }, -- logo na placa e tooltip; tamanho do logo
--                recruitChannel = "Geral" },                   -- canal da mensagem de recrutamento
--   recruit = { text, at, by },  -- mensagem de recrutamento: logic/Recruit.lua
--   reminded = { [id] = startsAt },  -- eventos já lembrados: logic/Reminders.lua
-- }
local _, ns = ...

local L = ns.L

local Store = {}
local SCHEMA = 1

function Store.Init()
  VanguardaDaLuzDB = VanguardaDaLuzDB or {}
  local db = VanguardaDaLuzDB
  db.schema = db.schema or SCHEMA
  db.events = db.events or {}
  db.deleted = db.deleted or {}
  -- Versões anteriores guardavam aqui a ligação com o calendário do jogo.
  db.game = nil
  db.settings = db.settings or {}
  db.settings.minimap = db.settings.minimap or { angle = 210, hide = false }
  ns.db = db
end

-- Funcionalidades do addon na janela da guilda que podem ser desligadas, na
-- ordem da tela de Configurações.
Store.GUILD_FEATURES = {
  { key = "events", label = L["Aba Eventos"] },
  { key = "professions", label = L["Aba Profissões"] },
  { key = "admin", label = L["Aba Administração"], trusted = true }, -- só Grão Lorde e Lordes
  { key = "chat", label = L["Bate-papo do addon na aba Bate-papo"] },
  { key = "info", label = L["Início do addon na aba Informações"] },
  { key = "members", label = L["Lista de membros do addon na aba Membros"] },
  { key = "roster", label = L["Item level e main/alt na lista original de Membros"] },
}

-- A funcionalidade está ligada? Todas começam ligadas.
function Store.GuildFeature(key)
  local saved = ns.db.settings.guildWindow
  return not (saved and saved[key] == false)
end

function Store.SetGuildFeature(key, enabled)
  ns.db.settings.guildWindow = ns.db.settings.guildWindow or {}
  if enabled then
    ns.db.settings.guildWindow[key] = nil
  else
    ns.db.settings.guildWindow[key] = false
  end
  ns.Fire("SETTINGS_UPDATED")
end

function Store.ExportNumber()
  return ns.db.export and ns.db.export.exportNumber or nil
end

-- Valida uma string sem alterar nada. Retorna a importação preparada ou
-- nil e a mensagem do erro.
function Store.Prepare(raw)
  local prepared, code = ns.Import.Prepare(ns.db, raw)
  if not prepared then return nil, ns.Codec.ERRORS[code] and L[ns.Codec.ERRORS[code]] or code, code end
  return prepared
end

-- Aplica uma importação preparada. `source` é "import" ou "guild".
function Store.Commit(prepared, source, sender)
  local diff = ns.Import.Commit(ns.db, prepared, {
    source = source, sender = sender, receivedAt = GetServerTime(),
  })
  ns.Fire("DATA_UPDATED")
  return diff
end

-- Eventos de um dia (no horário de Brasília), ordenados pelo início.
function Store.EventsOn(year, month, day)
  local list, offset = {}, ns.Config.BRASILIA_OFFSET
  for _, event in pairs(ns.db.events) do
    local f = ns.Time.Fields(event.startsAt, offset)
    if f.year == year and f.month == month and f.day == day then list[#list + 1] = event end
  end
  table.sort(list, function(a, b)
    if a.startsAt ~= b.startsAt then return a.startsAt < b.startsAt end
    return a.id < b.id
  end)
  return list
end

-- Próximo evento ativo que ainda não começou (ou nil).
function Store.NextEvent(now)
  local best
  for _, event in pairs(ns.db.events) do
    if event.status == "ativo" and event.startsAt > now
      and (not best or event.startsAt < best.startsAt
        or (event.startsAt == best.startsAt and event.id < best.id)) then
      best = event
    end
  end
  return best
end

ns.Store = Store
