-- Configuração geral do addon. Valores que dependem da versão do jogo ficam em
-- core/Flavor_<Jogo>.lua.
local _, ns = ...

ns.Config = {
  -- Modo de desenvolvimento: com true, o addon não anuncia a própria versão
  -- (mensagem I) nem responde a quem tem uma mais velha, então quem joga com
  -- a versão publicada não é avisado de uma versão nova ainda em teste. Fica
  -- true enquanto a versão do .toc muda sem commit; volta a false no commit
  -- que publica a versão.
  DEV = false,

  -- Prefixo das mensagens de addon (até 16 caracteres).
  COMM_PREFIX = "VanguardaDaLuz",

  -- Formato da string (docs/formato-string-addon.md).
  FORMAT_VERSION = 1,
  MAX_STRING_LENGTH = 30000,

  -- O addon só funciona para quem está nesta guilda (nome igual ao do jogo).
  -- Os demais veem só a janela de boas-vindas com o convite do Discord.
  GUILD_NAME = "Vanguarda da Luz",
  DISCORD_URL = "https://discord.gg/uGyPjtEsBw",

  -- Cargos aceitos como fonte de dados. O índice do cargo começa em 0, que é
  -- sempre o Mestre da Guilda ("Grão Lorde" na Vanguarda da Luz), mesmo se o
  -- cargo for renomeado.
  TRUSTED_MAX_RANK_INDEX = 0,
  -- Nomes de cargo aceitos além dos índices acima. O nome precisa ser igual ao
  -- do jogo, com acentos e maiúsculas.
  TRUSTED_RANK_NAMES = { "Lorde" },

  -- Horário de Brasília: UTC-3, sem horário de verão desde 2019.
  BRASILIA_OFFSET = -3 * 3600,

  -- Sincronização: esperas aleatórias, em segundos.
  REQUEST_DELAY_MIN = 5,
  REQUEST_DELAY_MAX = 15,
  RESPONSE_DELAY_MIN = 1,
  RESPONSE_DELAY_MAX = 6,
  -- Espera depois de o roster mudar antes de reanunciar e redesenhar (junta
  -- vários avisos seguidos do jogo num só).
  ROSTER_UPDATE_DELAY = 1,

  -- Profissões: espera depois de uma mudança de nível antes de anunciar, em
  -- segundos (vários pontos seguidos viram um anúncio só).
  PROFESSIONS_ANNOUNCE_DELAY = 10,

  -- Item level: espera depois de uma troca de equipamento antes de anunciar,
  -- em segundos (várias peças seguidas viram um anúncio só).
  MEMBERS_ANNOUNCE_DELAY = 10,

  -- Popup "é o seu main?": espera depois do pedido do login, em segundos.
  MAIN_PROMPT_DELAY = 3,

  -- Novo evento criado no jogo: hora sugerida (Brasília).
  NEW_EVENT_CLOCK = "21:00",

  -- Tempo com a guilda: intervalo da contagem e de anúncio do total, em segundos.
  TOGETHER_TICK = 60,
  TOGETHER_ANNOUNCE_INTERVAL = 600,
  -- Abates honrosos: anuncia KILLS_ANNOUNCE_DELAY segundos depois de um abate
  -- (junta vários seguidos num anúncio) e confere a cada KILLS_CHECK segundos.
  KILLS_ANNOUNCE_DELAY = 15,
  KILLS_CHECK = 300,
  -- Banco da guilda: espera antes de pedir o registro de dinheiro (ao abrir o
  -- banco e depois de o dinheiro mudar; junta vários pedidos seguidos).
  DONATIONS_QUERY_DELAY = 1,
  -- Loteria: segundos para o ouro do personagem cair depois de chamar o
  -- depósito no banco (confirma o depósito).
  LOTTERY_DEPOSIT_WINDOW = 10,

  -- Membros no mapa-múndi: envio da própria posição a cada MAP_SEND_INTERVAL
  -- segundos se andou mais que MAP_MOVE_EPSILON (fração do mapa) ou mudou de
  -- mapa; parado, a cada MAP_HEARTBEAT. Quem não envia há MAP_EXPIRE segundos
  -- some do mapa.
  MAP_SEND_INTERVAL = 5,
  MAP_MOVE_EPSILON = 0.0015,
  MAP_HEARTBEAT = 30,
  MAP_EXPIRE = 75,
  MAP_PIN_SIZE = 12,
  MINIMAP_PIN_SIZE = 8, -- quadrado no minimapa
  -- Nível mínimo dos quadrados no minimapa, para ficarem acima dos ícones de
  -- outros addons: o Questie fixa os dele em 2016 até perto de 2100 (o máximo
  -- do jogo é 10000).
  MAP_PIN_LEVEL = 3000,
  -- No mapa-múndi, os quadrados ficam este tanto acima da área de rolagem do
  -- mapa, acima de todos os ícones (o OpenMap sobe os dele e os do Questie
  -- acima da arte), mas abaixo das barras e alças do OpenMap, que ficam 9000
  -- acima (até 9900).
  MAP_PIN_ABOVE = 8900,
  MAP_PIN_MAX_LEVEL = 9890,
  MAP_VISIBLE_REFRESH = 1, -- segundos até refazer a lista de membros no mapa sem mudanças
  NAMEPLATE_ICON_SIZE = 20, -- logo na placa de nome dos membros por perto
  -- Com marcador de alvo, o addon desenha o marcador no tamanho do logo e o
  -- logo fica em cima dele, com esta fração do tamanho.
  NAMEPLATE_MARKED_ICON_RATIO = 0.6,

  -- Alerta de raide.
  ALERT_MAX_CHARS = 200,          -- tamanho máximo do texto, em caracteres
  REMINDER_LEAD = 15 * 60,        -- lembrete antes dos eventos confirmados, em segundos
  REMINDER_CHECK = 30,            -- intervalo da conferência dos lembretes, em segundos
  RECRUIT_INTERVAL = 60,          -- segundos entre envios da mensagem de recrutamento no canal
  ALERT_CHAT_PREFIX = "[Alerta] ", -- prefixo da mensagem no chat da guilda
  ALERT_SEND_INTERVAL = 30,       -- espera mínima entre dois envios, em segundos
  ALERT_RECEIVE_INTERVAL = 20,    -- intervalo mínimo aceito do mesmo remetente
  ALERT_DISPLAY_SECONDS = 10,     -- tempo do aviso na tela (faixa própria)
}

return ns.Config
