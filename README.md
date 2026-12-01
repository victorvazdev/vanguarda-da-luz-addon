# Vanguarda da Luz: addon para WoW Forever

Calendário de eventos da guilda **Vanguarda da Luz** dentro do World of Warcraft: Forever.

Os eventos são criados no [site da guilda](https://vanguarda-da-luz.web.app/). Para levá-los ao jogo, um administrador gera uma string em **Exportar para o addon** e a importa no addon. Depois disso:

- o addon mostra os eventos num calendário próprio;
- a exportação é enviada aos membros da guilda pelo canal de addons;
- os membros confirmam presença nos eventos dentro do jogo, e as presenças voltam ao site por outra string;
- todos os membros veem as profissões primárias e o nível de cada membro, com um botão para sussurrar.

## Instalação

1. Baixe `VanguardaDaLuz-<versão>.zip`, que pode vir do artefato do GitHub Actions ou ser gerado com `scripts/package.sh`.
2. Extraia o arquivo na pasta de addons do WoW Forever:
   - Windows: `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns\`
   - macOS: `/Applications/World of Warcraft/_forever_/Interface/AddOns/`
3. Confira se existe a pasta `AddOns/VanguardaDaLuz/` com o arquivo `VanguardaDaLuz_Forever.toc` dentro.
4. No jogo, ative **Vanguarda da Luz** na lista de addons.

## Comandos

| Comando | O que faz |
| --- | --- |
| `/vdl` | Abre a janela do addon no Início, ou fecha se estiver aberta |
| `/vdl importar` | Abre o modal para colar a string do site |
| `/vdl sincronizar` | Pergunta à guilda qual é a exportação mais recente |
| `/vdl presencas` | Gera a string de presenças para colar no site (Grão Lorde e Lordes) |
| `/vdl profissoes` | Abre e fecha a lista de profissões dos membros |
| `/vdl main` | Define o personagem atual como main. Os outros personagens da conta na guilda viram alts dele ao logar |
| `/vdl alerta [texto]` | Envia um alerta de raide à guilda. Sem texto, abre o modal do alerta (Grão Lorde e Lordes) |
| `/vdl minimapa` | Mostra ou esconde o botão no minimapa |
| `/vdl membros` | Abre a janela do addon na aba Membros |
| `/vdl status` | Mostra o diagnóstico do addon no chat (ver abaixo) |
| `/vdl ajuda` | Lista os comandos |

Os comandos também aceitam os nomes em inglês, em qualquer idioma do jogo: `import`, `sync`, `attendance`, `professions`, `members`, `alert`, `minimap`, `status` e `help`.

O botão no minimapa e a entrada no compartimento de addons também abrem a janela no Início. O clique direito abre um menu de atalhos: Início, Eventos, Profissões, Membros, Sincronizar, Administração (só para o Grão Lorde e os Lordes), Configurações e Esconder botão do minimapa.

A janela tem as abas **Início**, **Bate-papo**, **Membros**, **Eventos**, **Profissões**, **Administração** (só Grão Lorde e Lordes) e **Configurações**. O rodapé mostra a última exportação recebida, o estado da sincronização e o botão **Sincronizar**.

Na janela **Guilda e comunidades** do jogo (J), com a guilda selecionada, o addon acrescenta três botões abaixo dos botões laterais da Blizzard: **Eventos**, **Profissões** e **Administração** (só Grão Lorde e Lordes). As abas **Bate-papo**, **Informações** e **Membros** mostram o bate-papo, o Início e a lista de membros do addon, com um botão para ver as originais da Blizzard.

## Permissões

| Ação | Quem pode |
| --- | --- |
| Ver o calendário do addon | Membros da guilda **Vanguarda da Luz** (`GUILD_NAME` em `core/Config.lua`) |
| Fora da guilda (sem guilda ou em outra) | Só a janela de boas-vindas, com o logo, o nome da guilda e o link do Discord (`DISCORD_URL`) para copiar. O addon não sincroniza nem recebe alertas |
| Importar uma string | Qualquer membro. A importação só atualiza o próprio calendário do addon. |
| Enviar a exportação à guilda | Cargos aceitos (`TRUSTED_MAX_RANK_INDEX` e `TRUSTED_RANK_NAMES` em [`core/Config.lua`](VanguardaDaLuz/core/Config.lua)). Hoje são o **Grão Lorde** (Mestre da Guilda, aceito pelo índice 0, mesmo que o cargo seja renomeado) e o **Lorde** (aceito pelo nome, que precisa ser idêntico ao do jogo). |
| Receber dados da guilda | Os membros só aceitam dados de remetentes com cargo aceito, conferido no roster da guilda |
| Confirmar ou cancelar presença | Qualquer membro, com o personagem logado, em eventos ativos que não começaram |
| Exportar presenças para o site | Cargos aceitos (Grão Lorde e Lorde) |
| Criar, editar e cancelar eventos no jogo | Cargos aceitos (Grão Lorde e Lorde). Os membros só aceitam alterações de remetentes com cargo aceito |
| Gerar e restaurar o backup do addon | Cargos aceitos (Grão Lorde e Lorde) |
| Ver as profissões e sussurrar | Qualquer membro |
| Enviar alerta de raide | Cargos aceitos (Grão Lorde e Lorde). Os membros só mostram alertas de remetentes com cargo aceito |
| Editar e enviar a mensagem de recrutamento | Cargos aceitos (Grão Lorde e Lorde). Os membros só aceitam o texto de remetentes com cargo aceito |

Contas trial e veteranas do WoW Forever não podem enviar mensagens de addon nem criar eventos no calendário.

Para mudar os cargos aceitos, edite `TRUSTED_MAX_RANK_INDEX` e `TRUSTED_RANK_NAMES` em `core/Config.lua` e distribua a nova versão a todos os membros.

## Como funciona

### Importação

`/vdl importar` → colar a string → **Validar** → conferir o resumo → **Confirmar importação**.

Antes de alterar qualquer dado, a validação confere:

- tamanho (até 30.000 caracteres);
- prefixo e versão do formato;
- codificação, compactação e Adler-32;
- estrutura dos campos;
- versão do jogo (só `forever`);
- se a exportação é mais nova que a última importada.

O resumo mostra os eventos novos, alterados, cancelados e removidos. Também mostra quantos ficaram sem alteração e quantos estão fora da janela.

A exportação é um **retrato completo** da janela de datas, seguindo [`docs/formato-string-addon.md`](docs/formato-string-addon.md):

| Situação | Resultado |
| --- | --- |
| Evento novo | Criado |
| Evento com `updatedAt` maior | Atualizado |
| Evento com situação `cancelado` | Marcado como cancelado |
| Evento salvo, dentro da janela, que não veio na exportação | Removido (foi excluído no site ou mudou para fora da janela) |
| Evento fora da janela | Mantido sem alteração |

### Calendário do jogo

O addon **não altera o calendário da Blizzard**. No WoW Forever, `C_Calendar.AddEvent()` é bloqueada para addons ("A ação falhou devido a um AddOn"), mesmo a partir de um clique ou de `/run`. Os eventos ficam só no calendário do addon. Quem quiser um anúncio no calendário do jogo precisa criá-lo à mão.

### Sincronização com a guilda

As mensagens usam o canal `GUILD` com o prefixo `VanguardaDaLuz`. A AceComm divide as mensagens grandes em partes, e a ChatThrottleLib controla o ritmo de envio.

| Mensagem | Significado |
| --- | --- |
| `Q\|<n>` | Pedido enviado ao entrar no jogo (após 5 a 15 s): "alguém tem uma exportação mais nova que `<n>`?" |
| `H\|<n>` | Aviso de que a exportação `<n>` vai ser enviada |
| `D\|<n>\|<string>` | A string original da exportação, para cada membro conferir o Adler-32 do site |
| `A\|<id>\|<texto>` | Alerta de raide (ver abaixo) |
| `P\|<evento>\|<1 ou 0>\|<horário>` | Presença do próprio remetente: confirmada (1) ou cancelada (0) |
| `R` | Pedido das presenças conhecidas, enviado junto com o `Q` |
| `L\|<VDLP1>` | Presenças conhecidas, numa string `VDLP1` |
| `F\|<horário>\|<lista>` | Profissões primárias e níveis do próprio remetente |
| `G` | Pedido dos níveis de profissão conhecidos, enviado junto com o `Q` |
| `K\|<lista>` | Níveis de profissão conhecidos de todos os membros |
| `J\|<horário>\|<lista>` | Como `F`, com o ID de cada profissão |
| `Y` | Pedido dos níveis com IDs, enviado junto com o `Q` (as versões antigas mandam `G`) |
| `X\|<lista>` | Como `K`, com IDs |
| `M\|<horário>\|<dados>` | Item level equipado e main do próprio remetente |
| `N` | Pedido dos item levels e mains conhecidos, enviado junto com o `Q` |
| `O\|<lista>` | Item levels e mains conhecidos de todos os membros |
| `T\|<total>` | Tempo de jogo com a guilda do próprio remetente, em segundos |
| `U` | Pedido dos tempos com a guilda conhecidos, enviado junto com o `Q` |
| `V\|<lista>` | Tempos com a guilda conhecidos de todos os membros |
| `E\|<VDLB1>` | Eventos criados, editados ou cancelados no jogo pelo remetente (cargo aceito), numa string `VDLB1` só com eventos |
| `B` | Pedido dos eventos do jogo que aguardam o site, enviado junto com o `Q` |
| `C\|<VDLB1>` | Eventos do jogo que aguardam o site, conhecidos pelo remetente (só cargos aceitos respondem) |
| `S\|<horário>\|<quem salvou>\|<texto>` | Mensagem de recrutamento salva por último (cargo aceito; ver abaixo) |
| `Z` | Pedido da mensagem de recrutamento, enviado junto com o `Q` (só cargos aceitos respondem) |
| `I\|<versão>` | Versão do addon do remetente, enviada junto com o `Q`; quem tem uma mais nova responde com a sua (ver abaixo) |
| `h\|<total>` | Abates honrosos do próprio remetente (as letras maiúsculas acabaram; as mensagens novas usam minúsculas) |
| `i` | Pedido dos abates honrosos conhecidos, enviado junto com o `Q` |
| `k\|<lista>` | Abates honrosos conhecidos de todos os membros |
| `g\|<lista>` | Depósitos de ouro achados no registro do banco da guilda por quem o abriu |
| `j\|<n>` | Pedido dos depósitos no banco conhecidos, enviado junto com o `Q`, com quantos o remetente já tem; só responde quem tem mais |
| `l\|<lista>` | Depósitos no banco conhecidos |
| `m\|<lista>` | Depósito no banco feito pelo próprio remetente com o addon ativo, para a loteria (só vale o do próprio remetente) |
| `n\|<n>` | Pedido dos depósitos da loteria conhecidos, enviado junto com o `Q`, com quantos o remetente já tem; só responde quem tem mais |
| `o\|<lista>` | Depósitos da loteria conhecidos |
| `p\|<lista>` | Loterias (a atual e a anterior) salvas pelo Grão Lorde ou por um Lorde (só aceitas de cargo aceito) |
| `q` | Pedido das loterias, enviado junto com o `Q` (só cargos aceitos respondem) |

- Só responde quem tem cargo aceito e dados mais novos. A resposta sai depois de uma espera aleatória de 1 a 6 s e é cancelada se outro remetente avisar (`H`) ou enviar (`D`) a mesma exportação ou uma mais nova.
- Ao confirmar uma importação, um Grão Lorde ou Lorde envia a exportação à guilda na hora.
- Os membros aplicam as mesmas validações e regras, ignoram dados antigos e só atualizam o calendário do addon.
- Durante encontros de chefe, M+ e partidas JxJ, a comunicação de addons fica bloqueada. Nesse caso, os envios esperam o fim do bloqueio. Um envio interrompido é refeito por inteiro.
- **Tempo de envio:** o servidor permite cerca de 1 mensagem de 255 bytes por segundo por prefixo. Uma exportação típica de 60 dias leva alguns segundos. O máximo de 30.000 caracteres leva cerca de 2 minutos.

### Início

A janela do addon abre sempre no Início, com:

- **Mensagem do dia** (`GetGuildRosterMOTD`) e **Informações da guilda** (`GetGuildInfoText`), atualizadas quando a guilda muda (`GUILD_MOTD` e `GUILD_ROSTER_UPDATE`);
- os links desses textos (`http://`, `https://` e `www.`) em azul. O jogo não deixa um addon copiar para a área de transferência, então o clique no link abre uma caixa por cima do texto, com o link já selecionado, para o Ctrl+C. Clicar fora da caixa, Esc ou Enter a fecham. Os links são hyperlinks do próprio addon (`|Hvdlurl:…|h`); se o jogo não aceitar hyperlinks no quadro, a caixa já mostra o primeiro link das informações;
- **Próximo evento** ativo, com o horário de Brasília, quantos confirmaram no jogo e o botão **Ver no calendário**, que abre a aba Eventos nesse dia;
- **Guilda**: total de membros, quantos estão online, o personagem com que você está jogando e um ranking de 10 pessoas, escolhido nos botões **Tempo** ("Mais tempo jogando com a guilda"), **Abates** ("Mais abates honrosos") e **Ouro** ("Mais ouro doado ao banco"). A escolha fica salva por conta (`settings.homeRanking`). As linhas alternam o fundo mais claro e mais escuro, como na lista de membros. Em todos, os alts somam no main, só entra quem ainda está na guilda e você aparece em destaque.

O cartão **Guilda** fica no espaço grande da esquerda, embaixo da mensagem do dia, e as **Informações da guilda** à direita, embaixo do próximo evento, com a dica "Clique num link para copiar" embaixo do título. Na janela da guilda (aba Informações coberta pelo addon) a ordem é a de antes: as informações no espaço grande e o cartão Guilda à direita, sem espaço para o ranking.

### Abates honrosos

O ranking "Mais abates honrosos" do Início mostra quem matou mais jogadores da facção inimiga com honra.

- O jogo só informa os abates honrosos do próprio personagem (`GetPVPLifetimeStats()`, o total desde sempre), então cada addon anuncia os seus. Quem não tem o addon não aparece.
- Não há um número confiável de "todos os abates de jogadores": a estatística "Total de golpes fatais" (1487) do WoW Forever também conta criaturas (confirmado no jogo).
- O addon lê os abates ao entrar no jogo, a cada abate (`PLAYER_PVP_KILLS_CHANGED`) e a cada 5 min. Anuncia (`h`) só quando o número mudou, 15 s depois de um abate (vários abates seguidos viram um anúncio). Ao entrar ou em **Sincronizar**, pede os totais (`i`), e qualquer membro responde com os que conhece (`k`). Como o total só cresce, vale sempre o maior valor recebido.
- O total é por pessoa: os alts somam no main. Só entra quem ainda está na guilda, e você aparece em destaque.
- Os abates não entram no backup `VDLB1`: o jogo guarda o número, e cada membro anuncia de novo.

### Ouro doado ao banco

O ranking "Mais ouro doado ao banco" do Início soma os depósitos de ouro no banco da guilda.

- O jogo não guarda um total por membro. O banco tem um registro de dinheiro com as últimas transações (`GetGuildBankMoneyTransaction`: tipo, quem, valor e há quanto tempo, em anos, meses, dias e horas), que só chega com o banco aberto num banqueiro (confirmado no WoW Forever).
- O addon guarda o próprio registro de depósitos (`db.donations`). Ao abrir o banco (`PLAYER_INTERACTION_MANAGER_FRAME_SHOW` com `GuildBanker`, ou `GUILDBANKFRAME_OPENED`), ele pede o registro ao servidor (`QueryGuildBankLog(MAX_GUILDBANK_TABS + 1)`), sem precisar abrir a aba de registro; pede de novo 1 s depois de o dinheiro do banco mudar (`GUILDBANK_UPDATE_MONEY`, o próprio depósito). A leitura acontece em `GUILDBANKLOG_UPDATE`, também quando a aba da Blizzard pede.
- Só entram os depósitos (`deposit`); saques e a renda automática da guilda (`depositSummary`) ficam de fora. Cada depósito ganha um horário aproximado (agora menos o tempo decorrido). Um depósito não é contado de novo se já houver um da mesma pessoa, com o mesmo valor e horário a até 2 h. Duas doações iguais na mesma hora aparecem duas vezes no registro e contam duas vezes.
- Os depósitos novos vão para a guilda (`g`). Ao entrar ou em **Sincronizar**, o addon pede os conhecidos (`j`, com quantos já tem), e responde quem tem mais (`l`). A lista recebida passa pela mesma regra, então todos ficam com o mesmo registro. Os depósitos de quem saiu da guilda são apagados quando o roster muda.
- Entra também quem doa sem o addon, desde que alguém com o addon abra o banco antes de o registro do banco descartar a transação. O histórico começa nas transações que o registro ainda guarda quando alguém usa a versão com o ranking.
- O valor aparece completo, em ouro, prata e cobre, com os ícones do jogo (`GetCoinTextureString`).
- Os depósitos não entram no backup `VDLB1`.

### Loteria

A aba **Loteria** da janela do addon mostra a loteria da guilda: o prêmio, o período, a situação (ativa e quanto falta, ainda não começou, ou encerrada), os seus bilhetes e a lista de participantes com os bilhetes de cada um, do maior para o menor, com o fundo alternado como nos rankings do Início.

- **Quem define:** o Grão Lorde e os Lordes. **Nova loteria** pede o prêmio (até 200 caracteres) e as datas de início e fim (`dd/mm/aaaa`, horário de Brasília, do começo do dia de início ao fim do dia final). **Editar loteria** muda o prêmio e as datas da atual, mesmo depois do fim. **Encerrar agora** muda o fim para o segundo anterior. Enquanto uma loteria está ativa ou ainda não começou, não dá para criar outra.
- **Bilhetes:** 1 a cada gold depositado no banco da guilda durante o período, somando os depósitos da pessoa (os alts contam para o main, como nos rankings). Saques não descontam.
- **Só depósitos com o addon ativo:** a loteria não usa o registro do banco nem mexe no ranking de ouro doado. O addon observa a função do jogo que deposita ouro (`hooksecurefunc("DepositGuildBankMoney")`, que só observa; confirmado no WoW Forever) e confirma o depósito quando o ouro do personagem cai exatamente esse valor em até 10 s (`PLAYER_MONEY`); uma tentativa sem ouro ou com o banco fechado não conta. O horário é o do servidor (`GetServerTime`), exato ao segundo, então a virada do período não erra.
- **Compartilhamento:** o próprio depósito vai para a guilda na hora (`m`; só vale o do próprio remetente). Ao entrar ou em **Sincronizar**, o addon pede os depósitos conhecidos (`n`, com quantos já tem; responde quem tem mais, `o`) e as loterias (`q`; respondem o Grão Lorde e os Lordes, `p`). As loterias só são aceitas de quem tem cargo aceito; numa mesma loteria vale a salva por último.
- **Loteria anterior:** ao criar uma loteria nova, a anterior fica em **Ver loteria anterior**, com a lista dela, para o caso de o sorteio atrasar. Ficam só a atual e a anterior.
- **Exportar** (Grão Lorde e Lordes): abre uma caixa com o nome de cada pessoa repetido uma vez por bilhete, um por linha (quem tem 3 bilhetes aparece 3 vezes), selecionada para copiar com Ctrl+C e colar num site de sorteio.
- **Quanto fica guardado:** os depósitos dos últimos 60 dias, e mais antigos só enquanto fazem parte da loteria atual ou da anterior. Os mais antigos saem ao entrar no jogo e a cada depósito novo; os de quem saiu da guilda, quando o roster muda.
- **Confiança:** o addon confia no depósito que cada membro anuncia. Um addon modificado poderia anunciar um depósito falso; antes do sorteio, dá para conferir no registro de dinheiro do banco.
- Os dados da loteria (`db.lottery`) não entram no backup `VDLB1`.

### Lista de presença

No detalhe de um evento ativo que ainda não começou, o botão **Confirmar presença** (ou **Cancelar presença**) registra o personagem logado. O detalhe mostra "Confirmados no jogo (N)" e, abaixo, um confirmado por linha: nome na cor da classe (cinza se offline), item level e main/alt.

- Na frente de cada confirmado online há um botão de grupo, com a mesma regra do menu do clique direito em Membros: **Convidar**, **Sugerir** (você está num grupo sem ser líder nem assistente) ou **Pedir** (você está sem grupo e a pessoa está num). Um convite por clique, para montar o grupo da raide. No lugar do botão aparece "você", "Offline" ou "no grupo".
- **Lembrete:** 15 minutos antes de um evento ativo em que você confirmou presença, o addon mostra "Lembrete: <evento> começa em N min (hh:mm de Brasília)." no centro da tela (quadro do aviso de raide, com o som) e no chat. Cada evento é lembrado uma vez (`reminded` nas SavedVariables, também depois de `/reload`); se o horário mudar, o lembrete vale de novo. A conferência roda a cada 30 s.

- Esta lista é do jogo e não mostra as presenças do site, porque a string `VDL1` não traz a lista de confirmados nem o limite de vagas.
- Cada membro anuncia só a própria presença (`P`), e o jogo garante quem é o remetente.
- Ao entrar no jogo ou em **Sincronizar**, o addon pede as presenças (`R`), e qualquer membro online responde com a lista que conhece (`L`), depois de uma espera aleatória. Em cada personagem e evento vale a resposta mais recente.
- Presenças de eventos que o addon não tem mais são apagadas.
- O Grão Lorde e os Lordes geram em **Administração** > **Gerar string** (ou `/vdl presencas`) a string `VDLP1`, com as confirmações e os cancelamentos dos eventos que ainda não começaram, para um administrador colar no site. Formato: [`docs/formato-string-presencas.md`](docs/formato-string-presencas.md).

### Eventos criados no jogo

O Grão Lorde e os Lordes podem criar, editar, cancelar e excluir eventos no jogo. As alterações vão para a guilda na hora e para o site no próximo backup.

- **Criar:** botão **+ Evento** no cartão do dia, na aba Eventos. O formulário pede:
  - título, data e hora de Brasília;
  - organizador, já preenchido com o personagem;
  - vagas (padrão 40) e se aceita visitantes;
  - descrição.

  Os limites são os do site (`GameEvents.LIMITS`). O evento ganha um ID de 20 letras e dígitos, no formato dos IDs do site, e o site cria o evento com esse mesmo ID.
- **Editar e cancelar:** botões **Editar** e **Cancelar evento** (que pede um segundo clique) no detalhe de um evento ativo que ainda não começou, do site ou do jogo. Nos eventos do site, vagas e visitantes não aparecem, porque a `VDL1` não traz esses dados; eles continuam como estão no site.
- **Excluir:** botão **Excluir evento** (que pede um segundo clique) no detalhe de um evento cancelado, do site ou do jogo, como no site. O evento sai do calendário e das presenças. Fica um registro oculto da exclusão (`db.deleted`), que aguarda o site: uma `VDL1` mais antiga ou a mensagem de outro Lorde não trazem o evento de volta. O registro sai quando uma `VDL1` gerada depois da exclusão não traz mais o evento, ou quando o evento já passou.
- **Guilda:** a alteração vai na hora pela mensagem `E`, e cada membro confere o cargo do remetente. Quem entra no jogo depois pede as alterações (`B`), e um Grão Lorde ou Lorde responde (`C`).
- **Aguardando o site:** o evento alterado no jogo mostra "Criado no jogo por…" ou "Alterado no jogo por…" e "aguardando o site".
  - Uma `VDL1` que não traz o evento não o remove. A exceção é o evento do site: se ele some de uma `VDL1` gerada depois da alteração no jogo, foi excluído no site, e o addon o remove.
  - Uma versão do site mais antiga que a alteração do jogo não a desfaz.
  - Quando o evento volta numa `VDL1` com `updatedAt` igual ou maior, ele passa a seguir o site.

  Em cada evento vale a alteração mais recente, do jogo ou do site.

### Backup do addon

Em **Administração** > **Backup do addon**, o Grão Lorde e os Lordes geram uma string `VDLB1` com:
- os eventos criados ou alterados no jogo que aguardam o site;
- as presenças;
- as profissões;
- o item level e o main;
- o tempo jogado junto.

Um administrador cola essa string no site. O site cria e altera os eventos, aplica as presenças e guarda o restante. Formato: [`docs/formato-string-backup.md`](docs/formato-string-backup.md). O pedido de implementação no site está em [`docs/prompt-site-backup.md`](docs/prompt-site-backup.md).

**Restaurar** recebe uma `VDLB1` copiada do site e só junta os dados:
- vale o registro mais recente de cada personagem e evento;
- no tempo junto, vale o maior total;
- nada que o addon tem é apagado.

Depois, o addon oferece os dados à guilda pela sincronização normal.

### Profissões

A aba **Profissões** da janela (ou `/vdl profissoes`, que abre uma janela só com a lista) abre a lista dos membros da guilda com as profissões primárias e o nível, para todos os membros.

- Quem é membro, quais profissões tem e se está online vem da lista da guilda do jogo (`C_Club`). Ela traz as profissões de todos, mesmo sem o addon, mas no WoW Forever o nível vem sempre 1.
- Por isso o nível vem do addon de cada membro: ele lê as próprias profissões (`GetProfessions` e `GetProfessionInfo`) e anuncia ao entrar no jogo e quando um nível muda (`SKILL_LINES_CHANGED`, 10 s depois, juntando vários pontos num envio). Só anuncia se algo mudou desde o último anúncio.
- O nível é casado com a profissão da lista da guilda pelo **ID da profissão** (164 = Ferraria, 393 = Esfolamento…), que é igual em todos os idiomas: `GetProfessionInfo` traz o ID no sétimo valor, e `C_Club` em `profession1ID`/`profession2ID`. Assim, quem joga em português e quem joga em inglês veem os níveis uns dos outros. Dados de versões antigas do addon, sem ID, são casados pelo nome.
- O anúncio sai em dois formatos: `J` (com IDs) e `F` (só nomes, para versões antigas). Ao entrar no jogo ou em **Sincronizar**, o addon pede os níveis (`Y`), e qualquer membro online responde com os que conhece (`X`), depois de uma espera aleatória. Versões antigas pedem com `G` e recebem `K`. Em cada personagem vale a leitura mais recente; no mesmo horário, a versão com IDs substitui a só com nomes. Níveis de quem saiu da guilda são apagados.
- Quem não tem o addon aparece com o nível como "—".
- Filtros: profissão (com a profissão escolhida, a lista fica do maior nível para o menor) e **Mostrar**, que começa em "só online" e alterna para "todos".
- **Sussurrar** abre o chat com `/w <Nome Sobrenome>`. Fica desativado para quem está offline e não aparece na linha do próprio jogador.

### Membros

A aba **Membros** (na janela do addon e por cima da aba Membros da janela da guilda) lista os membros com nome na cor da classe, nível, item level, main/alt ("Main" ou "Alt de Fulano"), zona, posto e tempo de jogo com a guilda. A bolinha é verde para online, amarela para ausente, vermelha para ocupado e cinza para offline (também na aba Profissões).

- Nome, nível, classe, zona, posto e online vêm do roster do jogo (`GetGuildRosterInfo`); a cor, de `RAID_CLASS_COLORS`. Item level e main/alt são os sincronizados (ver abaixo). Quem não tem o addon aparece com "—".
- Abre com **todos** os membros; **Mostrar** alterna para só online e **Personagens** para só os mains (o personagem marcado como main da conta; quem não marcou um main ou não usa o addon fica de fora). Os dois filtros se somam. Offline aparece em cinza, com "Offline" e há quanto tempo entrou pela última vez na zona ("Offline · há 3 d"; `GetGuildRosterLastOnline`).
- Ordem padrão: online primeiro, depois o posto (Grão Lorde primeiro), o nível (maior primeiro) e o nome. Clicar no título de uma coluna ordena por ela; de novo, inverte; uma terceira vez, volta à ordem padrão. A bolinha no título da primeira coluna (a de online) também volta à ordem padrão a qualquer momento; ela fica acesa quando a lista está na ordem padrão.
- O clique direito num membro abre um menu com **Sussurrar** (abre o chat com `/w Nome Sobrenome`) e um item de grupo que segue a mesma regra do menu da Blizzard (`GetDisplayedInviteType`): **Convidar para o grupo** (`C_PartyInfo.InviteUnit`); **Sugerir convite** quando você está num grupo sem ser líder nem assistente (o líder recebe a sugestão); ou **Pedir para entrar no grupo** (`C_PartyInfo.RequestInviteFromUnit`) quando você está sem grupo e a pessoa está num. As duas opções ficam desativadas para quem está offline e na linha do próprio jogador, e o convite fica desativado para quem já está no seu grupo. O menu fecha ao escolher, ao clicar fora ou com Esc.
- **Convidar para a guilda:** quem tem a permissão de convidar no posto (configurada nos postos da guilda; o addon pergunta ao jogo com `CanGuildInvite`, sem olhar o nome do posto) vê o botão **Convidar para a guilda** na barra da aba. Na janela da guilda, ele abre a janela de convite da própria Blizzard, onde se digita o nome; o jogo avisa no chat se o convite foi enviado. Na janela do addon, ele abre a janela da guilda e avisa para clicar em Convidar na aba Membros dela. Para quem não tem a permissão o botão não aparece. Addons não podem convidar no WoW Forever: `C_GuildInfo.Invite` e até `/ginvite` num botão seguro de macro são bloqueados (confirmado no jogo). Por isso o clique cai num botão seguro do addon (`SecureActionButtonTemplate`, `type = "click"`, `ui/GuildInviteButton.lua`) que aciona o botão de convite da Blizzard (`CommunitiesFrame.InviteButton`, que ela só mostra no Bate-papo; acionado escondido, abre a janela de convite e convida — confirmado no jogo) ou, na janela do addon, o botão Guilda do menu do jogo, como na edição da mensagem do dia. O botão seguro é posicionado pela tela em cima do botão do addon; em combate ele sai, e volta ao sair do combate.
- Promover, rebaixar, remover e editar notas ficam na lista original da Blizzard (**Ver original da Blizzard**), porque são ações protegidas. Na original, cada linha continua mostrando o item level e o main/alt.

### Bate-papo

A aba **Bate-papo** mostra o bate-papo da guilda com o tema do addon: hora, nome na cor da classe, "(alt de Fulano)" para quem é alt e links clicáveis, que abrem a caixa de copiar. Clicar num nome abre o menu Sussurrar / convite de grupo (o mesmo da aba Membros), e passar o mouse mostra o item level e o main/alt. Links de item, missão e outros do jogo mostram o tooltip junto do mouse ao passar por cima (`GameTooltip:SetHyperlink`) e, ao clicar, fazem o mesmo que no chat da Blizzard (`SetItemRef`; com Shift, o link vai para a caixa do chat). A caixa embaixo envia para a guilda (Enter ou **Enviar**). O Grão Lorde e os Lordes têm também o canal **Oficiais**, se o jogo deixar ler.

- As mensagens vêm do histórico do clube da guilda (`C_Club.GetStreams`, `GetMessageRanges` e `GetMessagesInRange`): o bate-papo da guilda e o de oficiais são "streams" do clube (tipos 1 e 2). Com isso a aba já abre com as mensagens de antes do login (confirmado no jogo: as últimas 100). Os eventos `CHAT_MSG_GUILD`, `CHAT_MSG_OFFICER` e `CLUB_MESSAGE_ADDED` só avisam que chegou algo, e a aba relê o histórico. O jogo só carrega o histórico de um canal quando alguém pede: o da guilda já vem pelo chat da Blizzard, o de oficiais não. Quando um canal está vazio, o addon pede as últimas 100 mensagens (`C_Club.RequestMoreMessagesBefore`) uma vez por sessão, e relê quando chega `CLUB_MESSAGE_HISTORY_RECEIVED`.
- O histórico carregado pode vir em vários blocos (`GetMessageRanges`), com buracos entre eles: as mensagens de quando o jogador estava offline formam um bloco à parte, que na Blizzard começa no separador "Mensagens não lidas" ou "Hoje". O addon junta todos os blocos em ordem (`Chat.MergeRanges`) e, quando há buraco, pede as mensagens anteriores ao bloco mais novo (`RequestMoreMessagesBefore` com o ID da mais antiga dele), uma vez por buraco e no máximo 5 vezes por canal na sessão.
- Separadores como no chat da Blizzard (`Chat.Rows`): "Hoje", "Ontem" ou a data antes da primeira mensagem de cada dia, no fuso do computador; e "Mensagens não lidas" antes da primeira mensagem mais nova que o marcador de leitura do canal (`C_Club.GetStreamViewMarker`). O marcador é lido uma vez por canal enquanto a aba está aberta, e o addon marca o canal como lido (`C_Club.AdvanceStreamViewMarker`) ao mostrar mensagens novas, como a Blizzard. Se o jogo não informar o marcador, só os separadores de dia aparecem.
- O envio usa `C_ChatInfo.SendChatMessage(texto, "GUILD" ou "OFFICER")`, o mesmo do alerta de raide. O texto vira uma linha, "|" vira "/" (menos dentro de links do jogo) e o que passa de 255 bytes é cortado; um link que não cabe inteiro fica de fora.
- Com a caixa do addon em foco, Shift+clique num item, missão etc. põe o link nela, como na caixa do chat da Blizzard: o addon observa a função do jogo que insere links (`ChatFrameUtil.InsertLink` / `ChatEdit_InsertLink`, com `hooksecurefunc`). Com a comunicação restrita (encontro, Mítica+, JxJ), a mensagem não é enviada e o chat avisa.
- O histórico entrega o texto de cada mensagem protegido (`|Kw774|k`): uma referência que o jogo troca pelo texto na hora de desenhar, sem o addon conseguir ler. Por isso o addon não escapa essas referências, e nas mensagens antigas não dá para achar links. As que chegam com o jogo aberto vêm em texto normal pelos eventos de chat; o addon guarda esse texto na sessão e usa no lugar do protegido (mesmo autor pelo GUID e horário com até 5 s de diferença), então os links dessas mensagens funcionam.
- Em luta com chefe o jogo também pode entregar a lista de membros, o roster e o histórico do clube como secretos (não dá para ler o tamanho nem os campos). O addon usa a última leitura legível de cada um até a luta acabar, sem erro.
- Durante encontros o jogo pode entregar o texto como valor secreto (`issecretvalue`). Essas mensagens aparecem como vieram, sem cor no nome, alt ou links.

### Tempo de jogo com a guilda

O addon soma quanto tempo cada pessoa joga junto com a guilda.

- A cada minuto, o addon verifica se o jogador está em grupo (ou raide) com pelo menos um membro da guilda que está conectado, na mesma zona e não está ausente, e se o próprio jogador não está ausente. Se sim, soma o minuto.
- Os membros do grupo são achados no roster pelo GUID (`UnitName("party1")` traz só o primeiro nome no WoW Forever); a zona e o estado de ausente vêm do roster e de `UnitIsAFK`. A leitura do grupo fica num `pcall`, porque o jogo pode esconder dados das unidades em encontros.
- Cada addon conta só o próprio tempo. Quem não tem o addon não acumula tempo. O tempo de antes da instalação não entra, e o total acumula para sempre.
- O total é por pessoa: os alts somam no main (main/alt das Configurações).
- O addon anuncia o próprio total (`T`) ao entrar no jogo e a cada 10 min enquanto ele cresce. Ao entrar ou em **Sincronizar**, pede os totais (`U`), e qualquer membro responde com os que conhece (`V`). Como o total só cresce, vale sempre o maior valor recebido.
- Aparece na coluna **TEMPO** da aba Membros da janela do addon (ordenável; na janela da guilda a coluna não aparece) e no ranking "Mais tempo jogando com a guilda" do Início da janela do addon (as 10 pessoas com mais tempo que ainda estão na guilda).

### Membros no mapa

Os membros online que têm o addon aparecem no mapa-múndi (M) como um quadrado na cor da classe (diferente dos pontos redondos de grupo e raide), no mapa da zona, no do continente e no de um bairro da zona. Quem está no seu grupo fica de fora, porque a Blizzard já mostra o ponto dele.

- A cada 5 s o addon lê a própria posição (`C_Map.GetBestMapForUnit` e `C_Map.GetPlayerMapPosition`) e a envia para a guilda (`W|mapa|x|y|em voo`) se o personagem andou ou mudou de mapa; parado, a cada 30 s. A posição só fica na memória, não nas SavedVariables.
- Em instâncias o jogo não dá a posição, e durante a restrição de mensagens (lutas com chefe, M+, JxJ) a posição não é enviada nem guardada para depois. Quem não envia há 75 s some do mapa, e só aparecem membros online no roster.
- A posição é levada para o mapa aberto com `C_Map.GetMapRectOnMap`. No mapa de Azeroth (os dois continentes juntos, ID 947, o do zoom todo afastado) o jogo não dá o retângulo das zonas: a posição vai pelo mundo em jardas (`C_Map.GetWorldPosFromMapPos`) e pelo retângulo de cada continente, os mesmos números do HereBeDragons para o WoW Forever (`Flavor.azerothMap`).
- **Com o addon [OpenMap](https://www.curseforge.com/wow/addons/openmap)** e o mapa contínuo dele ligado, o ponto na tela vem da API pública dele (`OpenMapAPI.CanvasFromWorldPos`, a partir da posição em jardas) e o quadrado fica acima da arte dele (`OpenMapAPI.ArtTopLevel`); o desenho refaz quando a vista dele muda (`OpenMap_ViewChanged`). O OpenMap é opcional (`OptionalDeps` no `.toc`, só para carregar antes): sem ele, com o mapa contínuo desligado ou com outra versão maior da API (`major` ≠ 1), vale o caminho normal, e as chamadas vão em `pcall`. Os quadrados são quadros do addon numa camada própria, filha da área de rolagem do mapa (`WorldMapFrame.ScrollContainer`) e não da tela, posicionados pela tela do mapa (`WorldMapFrame:GetCanvas()`) e com tamanho fixo; o addon não mexe nos quadros da Blizzard. Os quadrados só pegam o movimento do mouse; clicar e arrastar continuam com o mapa.
- Os quadrados ficam acima dos ícones do mapa e do minimapa, inclusive os de outros addons. No mapa-múndi, a camada deles fica no nível da área de rolagem do mapa mais `Config.MAP_PIN_ABOVE` (8900, até 9890). A camada é filha da área de rolagem porque um quadro que recorta o que tem dentro é desenhado como um bloco no nível dele: o OpenMap põe os ícones dele (mestres de voo, por exemplo) num quadro assim, filho da área de rolagem, e um quadrado dentro da tela do mapa (nível 3) ficava embaixo do bloco todo, mesmo com nível maior (confirmado no jogo). Assim ela fica acima dos ícones da Blizzard, do Questie e do OpenMap, e abaixo das barras e alças do OpenMap (9000 acima). No minimapa é pelo menos `Config.MAP_PIN_LEVEL` (3000), acima dos ícones do Questie, que ele fixa perto de 2016.
- O mouse em cima de um quadrado mostra nome, nível, posto, item level e main/alt, zona, "Em voo" e há quanto tempo a posição chegou.
- **No minimapa** aparece um quadrado menor para cada membro dentro do alcance do minimapa. Quem está no seu grupo fica de fora, porque a Blizzard já mostra o ponto dele. A própria posição e a de cada membro são convertidas para jardas no mundo (`C_Map.GetWorldPosFromMapPos`); só aparece quem está no mesmo continente. O alcance vem de `C_Minimap.GetViewRadius()` (ou, se não existir, de uma tabela pelo zoom, como no HereBeDragons). Com **Girar minimapa** ligado (`rotateMinimap`), os pontos giram com a direção do personagem (`GetPlayerFacing`). Se outro addon deixar o minimapa quadrado (`GetMinimapShape`), o alcance segue o formato. Os pontos são recalculados 10 vezes por segundo, mas as posições dos outros só chegam a cada 5 s andando, então eles andam aos saltos.
- Em **Configurações › Mapa**: **Compartilhar minha posição com a guilda**, **Mostrar os membros no mapa** e **Mostrar os membros no minimapa** (todos começam ligados, por conta). Sem compartilhar, o addon não envia nada, mas continua mostrando os outros.
- Não é ligado a outros addons de mapa (como o MapUtils): só aparecem membros com este addon.

### Configurações

A aba **Configurações** da janela do addon reúne as opções, salvas por conta:

- **Este personagem é o meu main:** o mesmo que `/vdl main`. Desmarcar tira o main da conta (os personagens deixam de aparecer como main ou alt).
- **Mostrar o botão no minimapa:** o mesmo que `/vdl minimapa`.
- **Atalho:** clique no botão e pressione a tecla (pode combinar com Shift, Ctrl ou Alt) para abrir e fechar a janela do addon, como `/vdl`. Esc cancela e **Limpar** remove o atalho. O atalho é do addon (`SetOverrideBindingClick`): não altera os atalhos da Blizzard e tem prioridade sobre eles; se a tecla já estiver em uso no jogo, a tela avisa qual ação ela substitui. Em combate o jogo não deixa trocar atalhos, então a troca é aplicada ao sair do combate.
- **Janela da guilda:** liga e desliga, uma por uma, as abas Eventos, Profissões e Administração (esta opção só aparece para o Grão Lorde e os Lordes), o bate-papo do addon na aba Bate-papo, o Início do addon na aba Informações, a lista de membros do addon na aba Membros e o item level e main/alt na lista original de Membros. Os botões que continuam ligados se juntam, sem deixar espaço vazio.
- **Mapa** e **Membros por perto:** ver as seções abaixo.

As opções passam da altura da aba, então o conteúdo rola com a roda do mouse.

### Membros por perto

Os jogadores da guilda perto de você ganham o logo da guilda em cima da placa de nome e uma linha no tooltip. Quem é da guilda vem do próprio jogo (`UnitIsInMyGuild`) e é conferido pelo GUID no roster da guilda, então funciona também para quem não tem o addon. Só o `UnitIsInMyGuild` não basta: no WoW Forever o logo chegou a aparecer em jogadores da Horda de outra guilda.

- **Logo na placa de nome:** quando aparece a placa de um jogador da guilda (`NAME_PLATE_UNIT_ADDED`), o addon põe um quadro próprio com o logo acima do nome da placa. O nome que o jogo desenha em cima do personagem não pode ser mudado por addons, por isso o logo vai na placa: ele só aparece com as **placas de aliados** ligadas (Shift+V). Em masmorras e raides as placas de aliados são protegidas e o logo não aparece. O addon não mexe nos quadros nem nos textos da Blizzard. O jogo reaproveita as placas entre jogadores, então o addon guarda qual logo foi mostrado para cada unidade e o esconde quando a placa dela sai (`NAME_PLATE_UNIT_REMOVED`), mesmo que a placa já não seja achada pela unidade. O roster novo (alguém entrou ou saiu da guilda) confere de novo as placas visíveis. Com um **marcador de alvo** (caveira, xis...) no membro, o addon desenha o próprio marcador no tamanho do logo, no lugar do marcador da placa (centrado no `RaidTargetFrame` da Blizzard e acima dele, cobrindo o menor; em placas de outros addons, em cima do nome), e o logo fica com 60% do tamanho, em cima do marcador. O addon confere de novo as placas visíveis quando um marcador é posto ou tirado (`RAID_TARGET_UPDATE`). Nas placas o jogo devolve o índice do marcador como valor secreto, então o addon só confere se há marcador (`type()`) e passa o índice direto para `SetRaidTargetIconTexture`, sem ler qual é.
- **Tooltip:** ao passar o mouse num jogador da guilda, o tooltip ganha uma linha com o logo, o posto e, para quem tem o addon, o item level e main/alt ("Lorde · Item level 231 · Alt de Victor Vaz"). O membro é achado no roster pelo GUID (`TooltipDataProcessor`).
- Na Midnight, em luta com chefe, o jogo pode esconder os dados da unidade (valores secretos): aí o logo e a linha não aparecem.
- Em **Configurações › Membros por perto**: **Logo da guilda na placa de nome** e **Posto, item level e main/alt no tooltip** (os dois começam ligados, por conta), e **Tamanho do logo**: os botões − e + mudam de 25 em 25%, de 100% (o padrão) a 300%.

### Item level e main/alt

Na lista de **Membros** da janela da guilda, cada linha mostra à direita o item level e se o personagem é main ou alt ("231 · Alt"). Passar o mouse na linha mostra o texto completo no tooltip ("Item level 231 · Alt de Victor Vaz"). Na lista estreita ao lado do bate-papo da guilda, o texto não aparece na linha (ficaria por cima de nomes longos), só no tooltip.

- O jogo só informa o item level do próprio personagem (`GetAverageItemLevel`, valor equipado, arredondado). Cada addon anuncia o seu (`M`) ao entrar no jogo e quando o equipamento muda (10 s depois, juntando várias peças num envio). Só anuncia se algo mudou.
- Ao entrar no jogo, se a conta não tem main na guilda, um popup pergunta "<personagem> é o seu main?". **Sim** define o main; **Não** deixa de perguntar neste personagem (continua perguntando nos outros da conta até definir um main); **Não perguntar mais** desliga o popup na conta. Fechar no × pergunta de novo no próximo login.
- `/vdl main` define o personagem atual como main. A escolha vale para a conta (as SavedVariables são por conta): ao logar, os outros personagens da conta que estão na guilda anunciam que são alts dele. Se o main sair da guilda, os alts deixam de mostrar o main.
- Ao entrar no jogo ou em **Sincronizar**, o addon pede os dados (`N`), e qualquer membro online responde com os que conhece (`O`). Vale a leitura mais recente de cada personagem. Dados de quem saiu da guilda são apagados.
- Quem não tem o addon fica sem texto na linha.
- O addon só acrescenta: observa o preenchimento das linhas (`hooksecurefunc` em `SetMember`) e cria o próprio texto, sem alterar os textos da Blizzard. Em outras comunidades, o texto não aparece.

### Abas na janela da guilda

O addon espera a janela "Guilda e comunidades" carregar (`Blizzard_Communities`) e põe três botões abaixo do botão de Informações da guilda, com o mesmo espaçamento dos botões da Blizzard. Os nomes dos quadros da Blizzard ficam em `Flavor.guildWindow`.

- **Eventos:** o calendário num layout compacto (células com o número do dia, o marcador e a quantidade de eventos), com a lista do dia, o detalhe e a presença.
- **Profissões:** a mesma lista da janela Profissões.
- **Administração:** estado da sincronização e cartões para importar a string, exportar as presenças e enviar o alerta (abrem os mesmos modais da janela do addon).
- Os botões só aparecem com a guilda Vanguarda da Luz selecionada (junto com o botão de Informações da guilda) e com a janela no tamanho normal (não minimizada).
- **Informações:** a aba Informações da Blizzard mostra o Início do addon (mensagem do dia e informações com links para copiar, próximo evento e membros). O botão **Ver original da Blizzard** mostra a original, com as notícias e o registro. Clicar de novo em Informações volta ao Início do addon.
- **Editar a mensagem do dia e as informações:** o Grão Lorde e os Lordes que o jogo deixa editar (`CanEditMOTD` / `CanEditGuildInfo`) clicam no texto, fora dos links, e abre a janela de edição da própria Blizzard, já com o texto atual. A dica ao lado de **Ver original da Blizzard** avisa disso só para eles. Addons não podem gravar esses textos no WoW Forever: `SetGuildInfoText` é bloqueado (ForceTaint_Strong), e abrir a janela de edição pelo código do addon faz o jogo bloquear o Aceitar. Por isso o clique cai num botão seguro do addon (`SecureActionButtonTemplate`, `type = "click"`) que aciona o botão "Editar" da Blizzard (`ui/GuildTextEdit.lua`); assim o código da Blizzard roda limpo e grava (confirmado no jogo). O texto deixa o clique passar para esse botão (`SetPropagateMouseClicks`), menos em cima de um link. Em combate o clique para editar fica desligado (botões seguros não podem ser mexidos), e volta ao sair. O jogo também não deixa ancorar o botão seguro em quadros do addon, então ele é posicionado pela tela no lugar do texto e acompanha a janela.
- **Editar pelo Início da janela do addon:** para quem pode editar, a dica "Clique no texto para editar na janela da guilda" aparece no cartão da mensagem do dia. O clique no texto abre a janela da guilda por outro botão seguro, que aciona o botão **Guilda** do menu do jogo (`GuildMicroButton`), fecha a janela do addon e avisa no chat para abrir Informações e clicar no texto. Abrir a janela da guilda pelo código do addon (`ToggleGuildFrame`) faz o jogo bloquear a gravação depois (confirmado no jogo); pelo botão Guilda, grava. A janela da guilda abre na última aba usada, porque o addon não pode escolher a aba. Com a janela da guilda já aberta, o clique não faz nada (o botão Guilda a fecharia).
- O painel do addon fica por cima da área de conteúdo. O addon não esconde nem altera os quadros da Blizzard: só acrescenta os botões e "escuta" os cliques nos botões dela (`HookScript`), que fecham o painel.

### Alerta de raide

O Grão Lorde ou um Lorde envia um alerta com `/vdl alerta <texto>` ou em **Administração** > **Enviar alerta** na janela, aba que só aparece para esses cargos.

- O texto vira uma linha só, sem `|`, com até 200 caracteres (e até 255 bytes com o prefixo no chat).
- O remetente envia a mensagem de addon `A|<id>|<texto>` pelo canal `GUILD` com prioridade `ALERT` e publica uma vez no chat da guilda: `[Alerta] <texto>`. Quem não tem o addon vê só essa linha.
- Quem tem o addon confere o cargo do remetente e mostra `<remetente>: <texto>` no centro da tela, no quadro do aviso de raide (`RaidNotice_AddMessage`), com o som padrão do aviso de raide, que não pode ser desativado. Se o quadro não existir, o addon usa uma faixa própria por 10 s.
- O alerta vale só para quem está online: não fica salvo nem é reenviado.
- Intervalo mínimo de 30 s entre envios. Quem recebe ignora IDs repetidos e alertas do mesmo remetente com menos de 20 s.
- Durante a restrição de comunicação (encontros de chefe, M+ e JxJ), o envio é recusado com um aviso, porque um alerta atrasado perde o sentido.

### Mensagem de recrutamento

Em **Administração** > **Mensagem de recrutamento**, o Grão Lorde e os Lordes escrevem um texto de recrutamento e o enviam num canal do chat, como o Geral.

- **Editar texto** abre a janela do texto: uma linha só, sem `|`, até 255 bytes (o limite de uma mensagem do chat). **Salvar** guarda o texto e o envia para a guilda (`S|<horário>|<quem salvou>|<texto>`); quem recebe confere o cargo do remetente e fica com o texto salvo por último. Ao entrar no jogo, o addon pede o texto (`Z`) e um cargo aceito responde. A janela mostra quem salvou e quando.
- O botão do canal troca entre os canais em que o personagem está (`GetChannelList`); a escolha fica salva por conta. Sem escolha, vai no canal 1 (o Geral, normalmente).
- **Enviar no canal** (no cartão) e **Salvar e enviar** (na janela) publicam com `C_ChatInfo.SendChatMessage(texto, "CHANNEL", nil, número)`. O jogo só aceita isso a partir de um clique ou tecla da pessoa, então não há envio automático. Intervalo mínimo de 60 s entre envios; durante a restrição do chat (encontros de chefe, M+ e JxJ), o envio é recusado com um aviso.
- O texto não entra no backup `VDLB1`.

### Aviso de versão nova

Nenhum addon consegue consultar a CurseForge de dentro do jogo. Por isso, cada addon conta a sua versão (a do `.toc`) para a guilda, como fazem o DBM e o BigWigs.

- A mensagem `I|<versão>` vai junto com o pedido `Q`, ao entrar no jogo e em **Sincronizar**.
- Quem tem uma versão mais nova responde com a sua, depois de uma espera aleatória de 1 a 6 s. A resposta é cancelada se outro membro anunciar a mesma versão ou uma mais nova antes.
- As versões são comparadas número por número (0.9.0 < 0.10.0); um texto que não é versão é ignorado.
- Ao ver uma versão mais nova, o addon avisa no chat uma vez por sessão: "Há uma versão nova do addon (0.7.0); a sua é 0.6.0. Atualize pela CurseForge." O aviso depende de alguém da guilda já ter atualizado e estar online.
- **Modo de desenvolvimento** (`DEV` em `core/Config.lua`): com `true`, o addon não anuncia a própria versão nem responde a quem tem uma mais velha, então uma versão em teste não avisa os outros membros. Fica `true` enquanto a versão muda sem commit e volta a `false` no commit que publica a versão. O `/vdl status` mostra quando está ligado.
- As versões antigas, sem esse aviso, ignoram a mensagem `I`.

### Diagnóstico

`/vdl status` (ou `/vdl diagnostico`) mostra no chat:

- a versão do addon e a mais nova vista na guilda;
- o personagem, o posto e se é Grão Lorde ou Lorde;
- quantos eventos o calendário tem e a última exportação recebida;
- o estado da sincronização;
- se a comunicação está restrita e quantas mensagens esperam na fila;
- quantos membros online mandaram alguma mensagem do addon nesta sessão (quem tem o addon e está ativo);
- se o mapa está compartilhando, mostrando e mostrando no minimapa, e quantos membros aparecem nele;
- a memória usada pelo addon (`GetAddOnMemoryUsage`, em KB) e quantos depósitos no banco estão guardados.

### Idiomas

O addon fala português no jogo em português do Brasil (`ptBR`) e inglês em qualquer outro idioma (`GetLocale()`).

- No código, os textos são escritos em português dentro de `L["..."]`. A tradução para o inglês fica em `core/Locale.lua`; sem tradução, o texto aparece em português. O teste `tests/locale_spec.lua` falha se algum texto usado não tiver tradução, se sobrar tradução sem uso ou se os marcadores de formato (`%s`, `%d`) forem diferentes.
- Datas em inglês: "Saturday, November 14, 2026" e "2026-11-14 20:00". O horário continua sendo o de Brasília.
- Não são traduzidos: o que vem do site (títulos e descrições dos eventos), o que vem do jogo (zonas, classes, postos e profissões, que já chegam no idioma do jogo), o texto do alerta e o prefixo "[Alerta]" no chat da guilda, os nomes dos postos "Grão Lorde" e "Lorde" e o conteúdo das strings `VDL1`, `VDLP1` e `VDLB1`.
- Os comandos aceitam os nomes em português e em inglês em qualquer idioma.

### Horários

Os horários do addon estão em **Brasília** (UTC−3). Quando o horário do servidor é diferente, ele aparece ao lado com o fuso (por exemplo, `UTC-8`). O horário do servidor é calculado com `C_DateAndTime.GetCurrentCalendarTime()` e `GetServerTime()`.

### Desempenho

- O roster da guilda é lido uma vez e guardado até o jogo avisar que ele mudou (`GUILD_ROSTER_UPDATE`, `PLAYER_GUILD_UPDATE`). Antes, cada mensagem do addon recebida (as posições do mapa chegam a cada poucos segundos) lia o roster inteiro de novo, o que numa guilda grande gerava muita memória e engasgos na coleta de lixo.
- Quando o jogo avisa várias vezes seguidas que o roster mudou (alguém entrou ou saiu, o pedido de atualização a cada minuto), o reanúncio do main/alt e a atualização das janelas rodam uma vez, 1 s depois do primeiro aviso, e o main/alt é conferido pelo roster guardado, sem ler a lista da comunidade membro por membro.
- O minimapa confere os pontos 10 vezes por segundo sem criar tabelas: a própria posição vem de `UnitPosition("player")` (só números; cada vetor de `C_Map` leva uma cópia de todos os métodos, ~1 KB), a lista de membros fica guardada em `GuildMap.Visible` até chegar uma posição, mudar o roster, o grupo (`GROUP_ROSTER_UPDATE`) ou uma opção (ou 1 s, para as posições vencidas), e os pontos só se redesenham quando muda a posição, a direção, o zoom ou a lista. Antes eram ~5 KB de lixo a cada conferência (~50 KB/s). Sem `UnitPosition`, vale o caminho pelo mapa (`GetPlayerMapPosition` + `GetWorldPosFromMapPos`, com um vetor de entrada só).
- O mapa-múndi aberto compara mapa, zoom e tamanho campo a campo, sem montar uma chave em texto.
- Com a janela da guilda aberta, o painel do addon confere a cada 0,5 s a camada dos quadros da Blizzard. A conferência percorre centenas de quadros lendo os filhos direto dos valores devolvidos (`select`), sem montar uma tabela por quadro.
- Dados que crescem com o tempo: presenças, profissões, item level e main/alt, tempo com a guilda, abates honrosos e depósitos no banco de quem saiu da guilda são apagados (os últimos três quando o roster muda, só com o roster da guilda do addon carregado).
- O registro de depósitos no banco é o único que cresce com o tempo. A comparação de um depósito novo só olha os guardados da mesma pessoa com o mesmo valor (5.000 depósitos recebidos de novo levam milissegundos), e o pedido do login leva quantos depósitos a pessoa já tem (`j|<n>`): só responde quem tem mais, então a lista inteira não é reenviada a cada login.
- A loteria não roda nada por tempo: o depósito é visto quando acontece, a lista de participantes fica guardada até mudar um depósito, uma loteria ou os mains, e a aba aberta só atualiza o tempo que falta uma vez por minuto (escondida, não roda). Os depósitos guardados ficam limitados a 60 dias (ou às duas loterias guardadas), e o pedido do login leva quantos a pessoa já tem (`n|<n>`).
- O teste de fumaça falha se mensagens recebidas ou o minimapa voltarem a ler o roster, ou se o minimapa parado criar lixo ou vetores. O teste das doações falha se a comparação de um registro grande ficar lenta.

## Estrutura

```
VanguardaDaLuz/                  addon (vai para a pasta AddOns)
  VanguardaDaLuz_Forever.toc     Interface 16001
  core/    Init, Locale (textos em inglês), Config, Flavor_Forever (o que depende da versão do jogo),
           Main (eventos e comandos)
  logic/   lógica pura, testada fora do jogo:
           Codec (string), Snapshot (retrato completo), Import,
           Time (fusos), Protocol (mensagens), Trust (cargos), Text (UTF-8 e links), Alert (alerta de raide),
           Attendance e PresenceCodec (lista de presença e string VDLP1), Professions,
           Members (item level e main/alt), Roster (lista de membros), Together (tempo com a guilda),
           Kills (abates honrosos), Donations (ouro doado ao banco), Lottery (loteria),
           Keys (combinação do atalho de teclado), Chat (linhas e canais do bate-papo),
           GameEvents (eventos criados no jogo), BackupCodec (string VDLB1), Recruit (mensagem de recrutamento),
           Version (comparação de versões), Reminders (lembrete antes do evento)
  game/    Store (SavedVariables), Guild, Comm (AceComm), Warning (alerta de raide),
           Presence (lista de presença), GuildProfessions (profissões), GuildMembers (item level e main/alt),
           GuildTogether (tempo com a guilda), GuildKills (abates honrosos),
           GuildDonations (ouro doado ao banco), GuildLottery (loteria), Keybind (atalho para abrir o addon), GuildChat (bate-papo),
           GuildEvents (eventos criados no jogo), Backup (backup e restauração),
           GuildRecruit (mensagem de recrutamento), VersionCheck (aviso de versão nova),
           EventReminder (lembrete antes do evento), Diagnostics (/vdl status)
  ui/      Theme (identidade do site), painéis reaproveitáveis HomePanel, CalendarPanel, ProfessionsPanel e AdminPanel,
           MembersPanel, ChatPanel, SettingsPanel, MainFrame, ImportDialog, AlertBanner, AlertDialog, WelcomeFrame, MainPrompt, PresenceExport,
           EventDialog (formulário de evento), BackupDialog (gerar e restaurar backup),
           RecruitDialog (mensagem de recrutamento), LotteryPanel e LotteryDialog (aba Loteria),
           ProfessionsFrame, GuildTabs (abas e Informações na janela da guilda),
           GuildRoster (texto na lista de membros), MinimapButton,
           GuildMapPins e GuildMinimapPins (membros no mapa e no minimapa),
           GuildNearby (logo na placa de nome e linha no tooltip)
  libs/    bibliotecas externas (ver libs/LIBRARIES.md)
  assets/  logo
  fonts/   Cinzel e Source Sans 3 (OFL)
assets/    logo original do site
docs/      formato da string, critérios de aceite e exemplos
tests/     testes busted (Lua 5.1) e teste de fumaça com a API do jogo simulada
scripts/   setup-dev.sh, check.sh, package.sh, install.sh
```

### SavedVariables

`VanguardaDaLuzDB` é salvo por conta:

```lua
{
  schema = 1,
  export = { raw, exportNumber, windowStart, windowEnd, count, receivedAt, source, sender },
  events = { [id] = { id, title, startsAt, description, organizer, status, updatedAt,
                      -- só nos criados ou alterados no jogo que aguardam o site:
                      pending = true, origin = "jogo"|"site", max, guests, by } },
  deleted = { [id] = { ...os mesmos campos, status = "excluido", pending = true } },  -- excluídos no jogo
  attendance = { [idDoSite] = { ["Nome Sobrenome"] = { s = 1|0, t = horário } } },
  professions = { ["Nome Sobrenome"] = { t = horário, p = { { n, l, m } } } },
  members = { ["Nome Sobrenome"] = { t = horário, i = itemLevel, m = main } },
  together = { ["Nome Sobrenome"] = segundos },
  kills = { ["Nome Sobrenome"] = abatesHonrosos },
  donations = { { w = "Nome Sobrenome", a = cobre, t = horárioAproximado } },  -- depósitos no banco
  lottery = { deposits = { { w = "Nome Sobrenome", a = cobre, t = horário } },  -- depósitos com o addon
              lotteries = { { id, at, by, prize, starts, ends } } },           -- a atual e a anterior
  settings = { minimap = { angle, hide }, main = "Nome Sobrenome",
               mainAsked = { ["Nome Sobrenome"] = true }, mainPromptOff = true, -- popup do main
               keybind = "SHIFT-V",                                           -- atalho do addon
               guildWindow = { events|professions|admin|chat|info|members|roster = false }, -- desligadas
               map = { share = false, show = false, minimap = false },        -- mapa: desligados
               nearby = { plates = false, tooltip = false, scale = 2 },       -- membros por perto: desligados, tamanho do logo
               recruitChannel = "Geral",                                      -- canal do recrutamento
               homeRanking = "kills"|"gold" },                                -- ranking do Início (nil = tempo)                                    -- canal do recrutamento
  recruit = { text, at = horário, by = "Nome Sobrenome" },                    -- mensagem de recrutamento
  reminded = { [id] = horárioDoEvento },                                      -- eventos já lembrados
}
```

A chave `game`, usada por versões anteriores para ligar os eventos ao calendário do jogo, é apagada ao carregar.

### Versão Retail (futuro)

O que depende da versão do jogo fica em `core/Flavor_Forever.lua` e no `.toc`:

- número de Interface;
- valor de `game` aceito na string;
- detecção do bloqueio de mensagens;
- chat da guilda, aviso de raide e som.

Uma versão Retail teria um `Flavor_Retail.lua` e um `VanguardaDaLuz_Standard.toc`, com o mesmo resto do código.

## Desenvolvimento

Requer Python 3. As ferramentas ficam dentro do projeto (`.venv/` e `.lua/`, ignorados pelo git):

```bash
scripts/setup-dev.sh
```

```bash
scripts/check.sh
```

```bash
scripts/package.sh
```

- `setup-dev.sh` instala Lua 5.1, LuaRocks, busted e luacheck.
- `check.sh` roda o luacheck e os testes.
- `package.sh` gera `dist/VanguardaDaLuz-<versão>.zip`.

O GitHub Actions ([`.github/workflows/ci.yml`](.github/workflows/ci.yml)) roda o luacheck, os testes e o pacote a cada push e pull request.

Os testes usam os arquivos de [`docs/exemplos-addon/`](docs/exemplos-addon/). Eles cobrem string corrompida, jogo diferente, exportação antiga, evento cancelado, evento excluído dentro da janela, evento fora da janela, idempotência, limite de tamanho, fusos e protocolo.

## Roteiro de teste no jogo

Use dois personagens na guilda: um Lorde (ou o Grão Lorde) e um membro comum. Os dois precisam do addon.

### Confirmações pendentes

Estes pontos vieram da documentação ou da comunidade e ainda precisam ser confirmados no jogo:

1. `/dump select(4, GetBuildInfo())` mostra `16001`, e o addon aparece na lista sem o aviso "desatualizado".
2. A fonte (Cinzel e Source Sans 3) e o logo (TGA) aparecem na janela.
3. A diferença do horário do servidor está correta. Compare a linha "servidor" do detalhe com o relógio do jogo.
4. A mensagem de addon é adiada num encontro de chefe e enviada depois.
5. Sussurrar para `"Nome Sobrenome"` (com espaço) pelo `ChatFrame_SendTell` chega ao personagem, e `Enum.ClubMemberPresence` marca online/ausente/ocupado como no Retail.
6. `RaidNotice_AddMessage(RaidWarningFrame, …)` mostra o alerta no centro da tela, e `C_ChatInfo.SendChatMessage(…, "GUILD")` publica no chat da guilda sem clique. Se o quadro não existir, aparece a faixa própria.

### Administrador

1. `/vdl` abre a janela e `/vdl` de novo fecha. O botão no minimapa e o compartimento de addons fazem o mesmo.
2. `/vdl importar`: cole `abc` e clique em **Validar**. Deve aparecer o erro de prefixo.
3. Cole o conteúdo de `docs/exemplos-addon/corrompida.txt` e clique em **Validar**. Deve aparecer o erro de string incompleta ou corrompida.
4. No site, gere uma exportação real, cole e clique em **Validar**. Confira o resumo e clique em **Confirmar importação**.
5. Os eventos aparecem no calendário do addon. Os cancelados aparecem como "Cancelado". O cabeçalho mostra quando os dados foram gerados e recebidos.
6. Importe a mesma string de novo. Deve aparecer o aviso de exportação antiga.
7. No site, edite um evento, cancele outro e exclua um terceiro, que precisa estar cancelado antes. Exporte e importe. O resumo deve mostrar 1 alterado, 1 cancelado e 1 removido, e o calendário do addon deve refletir as três mudanças.
8. O calendário da Blizzard não muda.

### Eventos criados no jogo e backup

1. Com um Lorde, abra **Eventos**, escolha um dia futuro e clique em **+ Evento**. Preencha e salve. O evento aparece no dia com "Criado no jogo por… · aguardando o site".
2. Com o membro comum online, o evento aparece no calendário dele na hora. O membro comum não vê **+ Evento**, **Editar** nem **Cancelar evento**.
3. Edite o evento (título e vagas) e um evento do site (só título e horário; vagas e visitantes não aparecem). Cancele outro com dois cliques.
4. O membro comum sai e entra no jogo: as alterações chegam pelo pedido `B`.
5. Importe uma `VDL1` mais nova que não tenha o evento criado: ele continua no calendário, e o resumo mostra "Alterações do jogo aguardando o site (mantidas)".
6. **Administração** > **Gerar backup**: a string `VDLB1` aparece selecionada, com as quantidades.
7. **Restaurar**: cole `abc` e valide (erro de prefixo). Cole a string do passo 6, valide e restaure. Quase nada deve mudar ("0 … atualizados").
8. Edite no jogo um evento do site, exclua-o no site, gere uma `VDL1` nova e importe-a: o evento aparece em "Removidos" e sai do calendário, também para o membro comum.
9. Exclua no jogo um evento cancelado (dois cliques): ele some do calendário, também para o membro comum. No site, sem aplicar o backup, gere uma `VDL1` nova (ela ainda traz o evento cancelado) e importe-a: ele continua excluído, e o resumo o conta em "Alterações do jogo aguardando o site".
10. Depois de o site aplicar o backup e gerar uma `VDL1` nova, importe-a: o evento criado no jogo perde a marca "aguardando o site" e não fica duplicado, e o evento excluído no passo 9 não volta.

### Início

1. Clique no botão do minimapa: a janela abre no **Início**, com a mensagem do dia e as informações da guilda iguais às da janela da guilda (J).
2. Clique no link `https://vanguarda-da-luz.web.app` das informações: uma caixa abre por cima do texto, com o link selecionado, e Ctrl+C copia. Clicar fora da caixa a fecha. Passar o mouse no link mostra "Clique para copiar o link".
3. **Próximo evento** mostra o evento futuro mais próximo. **Ver no calendário** abre a aba Eventos com o dia e o evento selecionados.
4. Mude a mensagem do dia na janela da guilda: o Início atualiza.
5. Feche e abra a janela em outra aba: ela volta ao Início.
6. O cartão **Guilda** fica embaixo da mensagem do dia e as **Informações da guilda** à direita, embaixo do próximo evento, com a rolagem e os links funcionando. Na janela da guilda (J › Informações), a ordem é a de antes.
7. Os botões **Tempo**, **Abates** e **Ouro** trocam o ranking e o título. Feche e abra a janela: continua no último escolhido.

### Abates honrosos

1. No Início, "Mais abates honrosos" mostra você com o mesmo número de `/run print(GetPVPLifetimeStats())` (somado aos seus alts que já entraram com o addon).
2. Mate um jogador da Horda que dê honra: o seu número no ranking sobe na hora (confirma que `PLAYER_PVP_KILLS_CHANGED` dispara no WoW Forever). Se não subir, sobe em até 5 min.
3. Em até 15 s depois do abate, outro membro online vê o número novo no Início dele. Faça `/reload` e **Sincronizar**: os números continuam.

### Ouro doado ao banco

1. Abra o banco da guilda num banqueiro, sem abrir a aba de registro. No Início › **Ouro**, aparecem os depósitos do registro do banco (compare com a aba de registro de dinheiro).
2. Feche e abra o banco de novo: os valores não dobram.
3. Deposite 1 ouro: o seu valor sobe em 1 ouro em poucos segundos. Outro membro online vê o mesmo valor no Início dele.
4. Um membro que não abriu o banco faz `/reload` e **Sincronizar**: recebe os depósitos.

### Loteria

1. Como Grão Lorde ou Lorde, abra a aba **Loteria** › **Nova loteria**, escreva o prêmio e as datas e salve. Outro membro online vê a loteria na aba dele em poucos segundos.
2. Deposite 1 ouro no banco da guilda: em poucos segundos você aparece na lista com 1 bilhete, e o outro membro também vê. Deposite 50 prata duas vezes: passa para 2 bilhetes.
3. Tente depositar mais ouro do que tem (ou feche o banco antes): nada muda na lista.
4. Saque ouro do banco: os bilhetes não mudam. O ranking **Ouro** do Início continua como antes.
5. Com um alt, deposite 1 ouro: os bilhetes somam no nome do main.
6. **Exportar**: a caixa mostra o nome de cada pessoa uma vez por bilhete, um por linha; cole num site de sorteio.
7. **Encerrar agora**: a situação muda para "Encerrada" e um depósito depois disso não conta. Crie uma loteria nova: a anterior aparece em **Ver loteria anterior**, com a lista dela.
8. Um membro que estava offline entra no jogo: recebe a loteria e os depósitos.

### Menu do minimapa

1. Clique direito no botão do minimapa: o menu abre junto ao botão com Início, Eventos, Profissões, Sincronizar, Administração e Esconder botão do minimapa. Cada atalho abre a janela na aba certa e fecha o menu.
2. Com um personagem sem cargo, o menu não mostra Administração, e `/vdl importar` só mostra a mensagem "Somente o Grão Lorde e os Lordes podem importar eventos.".
3. Tire o mouse do menu: ele fecha em cerca de 2 s. Esc também fecha.
4. Clique direito na entrada do compartimento de addons: o menu abre junto do cursor.
5. **Esconder botão do minimapa** some com o botão e avisa no chat. `/vdl minimapa` traz de volta.

### Lista de presença

1. Com o Lorde e o membro online, o membro abre um evento futuro e clica em **Confirmar presença**. Os dois veem o nome dele em "Confirmados no jogo".
2. O membro clica em **Cancelar presença**: o nome sai da lista nos dois.
3. Com o Lorde offline, o membro confirma presença. O Lorde entra no jogo e, em alguns segundos, vê a confirmação.
4. O Lorde clica em **Administração** > **Gerar string**: a string `VDLP1` aparece selecionada, com o resumo de eventos, confirmações e cancelamentos.
5. Eventos cancelados ou que já começaram não mostram o botão de presença.
6. Com dois confirmados online, o Lorde (sem grupo) vê **Convidar** na frente do outro e "você" na própria linha. Clique em **Convidar**: o convite chega. Depois que o outro entra no grupo, a linha mostra "no grupo".
7. Sem grupo, com um confirmado que está em outro grupo: o botão mostra **Pedir** e o líder recebe o pedido.
8. Confirme presença num evento que começa em 20 minutos. Aos 15 minutos, o aviso "Lembrete: …" aparece no centro da tela com som e no chat, uma vez só (também depois de `/reload`).

### Profissões

1. Abra **Profissões** com o Lorde e o membro online, os dois com o addon. Cada um vê as próprias profissões com o nível (por exemplo, "Ferraria 88/150") e as do outro em poucos segundos.
2. Membros sem o addon aparecem com as profissões e o nível "—". A contagem de membros bate com a janela da guilda.
3. Suba um ponto de profissão no membro. Cerca de 10 s depois, o Lorde vê o nível novo.
4. Com o membro offline, o Lorde sai e entra no jogo: o nível do membro continua aparecendo (repasse `K`, ou SavedVariables).
5. Filtre por uma profissão: só aparece quem a tem, do maior nível para o menor. A lista abre só com os online; **Mostrar: só online** alterna para todos e de volta.
6. **Sussurrar** num membro online abre o chat com `/w Nome Sobrenome` e a mensagem chega a ele. Para offline, o botão fica desativado.

### Abas na janela da guilda

1. Abra a janela da guilda (J) com a guilda selecionada. Abaixo dos 4 botões laterais aparecem **Eventos** e **Profissões** e, no Lorde, **Administração**. Os botões têm a mesma moldura dos da Blizzard e mostram o nome ao passar o mouse. No membro comum, **Administração** não aparece.
2. **Eventos** mostra o calendário compacto: dá para trocar o mês, escolher o dia, ver o detalhe e confirmar presença. O conteúdo da Blizzard não aparece por baixo.
3. **Profissões** mostra a lista, com filtro e Sussurrar.
4. **Administração**: **Importar**, **Gerar string** e **Enviar alerta** abrem os modais por cima da janela da guilda.
5. Clique em Chat ou Membros: o painel do addon some e o conteúdo da Blizzard volta, com o botão certo marcado.
6. Selecione outra comunidade na lista da esquerda: os botões do addon somem. Volte à guilda: eles voltam.
7. Minimize a janela da guilda: os botões do addon somem.
8. Feche e abra a janela, troque de aba várias vezes e entre em combate com a janela aberta: não deve aparecer o erro "ação bloqueada" (`/console taintLog 1` registra a causa, se aparecer).
9. Os ícones de ferraria e de chave aparecem. Se aparecer um quadrado verde, o ícone não existe no WoW Forever e precisa ser trocado em `Flavor.guildWindow.icons`.
10. Clique em **Informações**: aparece o Início do addon, com a mensagem do dia, as informações e o próximo evento. Uma mensagem do dia longa ganha barra de rolagem, sem cobrir as informações. A dica "Clique num link para copiar" não aparece aqui. **Ver no calendário** abre a aba Eventos no dia do evento.
11. **Ver original da Blizzard** mostra a aba original. Clique em Informações de novo: volta o Início do addon. Feche e abra a janela: volta o Início do addon.
12. No Lorde, no Início da aba Informações: a dica diz para clicar na mensagem do dia ou nas informações para editar. Clique na mensagem do dia, fora de um link: abre a janela de edição da Blizzard com o texto atual. Mude e clique em Aceitar: grava, sem aviso de bloqueio, e o Início mostra o texto novo em cerca de 1 s. Repita nas informações da guilda.
13. Clique num link das informações: abre só a caixa de copiar, sem a janela de edição.
14. Entre em combate com a aba Informações aberta e troque de aba e volte: nenhum aviso de bloqueio; clicar no texto não abre a edição. Saia do combate: o clique volta a abrir.
15. No membro sem cargo: a dica é só a de notícias e registro, e clicar no texto não abre nada.
16. Abra e feche a janela da guilda várias vezes, alternando entre **Bate-papo**, **Informações** e **Membros** (inclusive logo depois de entrar no jogo, com a lista da guilda ainda carregando): o painel do addon sempre aparece, sem a tela da Blizzard por cima dele.
17. No Lorde, com a janela da guilda fechada, abra o addon (`/vdl`): no Início, a dica "Clique no texto para editar na janela da guilda" aparece. Clique nas informações, fora de um link: a janela do addon fecha, a da guilda abre e o chat avisa uma vez para abrir Informações. Abra Informações, clique no texto, edite e aceite: grava.

### Configurações

1. Com um membro sem cargo, as abas da janela do addon ficam juntas (sem espaço onde estaria Administração). Abra a aba **Configurações**. As opções refletem o estado atual (main, minimapa e todas as funcionalidades da janela da guilda ligadas).
2. Desligue **Aba Eventos** com a janela da guilda aberta: o botão some e **Profissões** sobe para o lugar dele. Ligue de novo: volta na ordem.
3. Desligue **Início do addon na aba Informações**: Informações mostra a original da Blizzard. Desligue **Item level e main/alt**: os textos somem da lista de Membros.
4. Desmarque **Mostrar o botão no minimapa**: o botão some; marque de novo: volta.
5. Marque **Este personagem é o meu main** num alt: a nota muda e a lista de Membros mostra "· Main" nele. Desmarque: some o main/alt.
6. Em **Atalho**, clique no botão e pressione Shift+V: o botão mostra a tecla. Feche a janela e aperte Shift+V: a janela abre; de novo, fecha. Escolha uma tecla já usada pelo jogo (ex.: M): a nota avisa qual ação ela substitui, e a tecla passa a abrir o addon. **Limpar** devolve a tecla ao jogo.
7. Entre em combate, troque o atalho: a nota diz que será aplicado ao sair do combate; ao sair, o novo atalho funciona.
8. Faça `/reload`: as opções e o atalho continuam como foram deixados.

### Membros

1. Abra a aba **Membros** da janela do addon: aparecem todos os membros, com o nome na cor da classe (offline em cinza), nível, item level, main/alt, zona e posto, iguais aos da janela da guilda.
2. Clique em **NV**: ordena do menor nível para o maior; de novo, do maior para o menor; uma terceira vez, volta à ordem padrão (online, posto, nível do maior para o menor, nome). Faça o mesmo com as outras colunas.
3. **Mostrar: todos** alterna para só online. Clique direito num membro online: o menu mostra o nome, **Sussurrar** abre o chat e **Convidar para o grupo** envia o convite (confirme que não aparece "ação bloqueada" e que o convite chega com o nome "Nome Sobrenome"). Num membro offline ou em você, as opções ficam desativadas. Clicar fora ou Esc fecha o menu. Sem grupo, clique direito num membro que está num grupo: o item vira **Pedir para entrar no grupo** e o líder dele recebe o pedido (confirme que não aparece "ação bloqueada"). Num grupo sem ser líder, o item vira **Sugerir convite**; num membro que já está no seu grupo, o convite fica desativado.
4. Na janela da guilda (J), clique em **Membros**: aparece a lista do addon. **Ver original da Blizzard** mostra a original, com o "27 · Main" nas linhas. Clique em Membros de novo: volta a lista do addon.
5. Com um personagem cujo posto pode convidar (Grão Lorde, Lorde, Cruzado...), abra a aba **Membros** da janela da guilda (J): aparece **Convidar para a guilda**. Clique: deve abrir a janela de convite da Blizzard, **sem** "ação bloqueada" (confirmado). Convide "Nome Sobrenome" de um personagem sem guilda e confira que o convite chega; teste também só o primeiro nome. Na janela do addon, **Convidar para a guilda** abre a janela da guilda e avisa no chat onde clicar. Em combate, o clique só avisa que não dá; ao sair, volta. Com um posto sem a permissão, o botão não aparece.
6. Em Configurações, desligue **Lista de membros do addon na aba Membros**: a aba Membros da guilda volta a ser só a da Blizzard.

### Bate-papo

1. Abra a aba **Bate-papo**: aparecem as mensagens recentes da guilda, inclusive as de antes de entrar no jogo, com a hora, o nome na cor da classe e "(alt de …)" para alts.
2. Peça para alguém escrever no chat da guilda: a mensagem aparece na aba em menos de 1 s, sem precisar reabrir.
3. Escreva na caixa e aperte Enter: a mensagem sai no chat da guilda (e aparece na aba). Uma mensagem com "|" sai com "/". Com a caixa em foco, Shift+clique num item da bolsa ou numa missão: o link entra na caixa e sai como link no chat.
4. As mensagens antigas aparecem com o texto normal, sem `|Kw…|k`. Links só ficam clicáveis nas mensagens que chegaram com o addon aberto.
5. Passe o mouse num link de item ou de missão: o tooltip aparece junto do mouse e some ao sair. Clique: abre o tooltip da Blizzard, como no chat. Clique num nome: abre o menu Sussurrar / Convidar. Passe o mouse: o tooltip mostra o item level e o main/alt. Clique num link: abre a caixa de copiar.
6. No Lorde: os botões **Guilda** e **Oficiais** aparecem; em Oficiais, o histórico do canal de oficiais aparece em cerca de 1 s (mesmo sem ter aberto o canal na Blizzard), e o envio vai para ele. No membro sem cargo, só a guilda.
7. Na janela da guilda (J), a aba **Bate-papo** mostra o bate-papo do addon, sem a dica do topo. **Ver original da Blizzard** mostra o chat e a lista de membros da Blizzard; clicar em Bate-papo de novo volta ao do addon. Em Configurações, **Bate-papo do addon na aba Bate-papo** desliga a cobertura.
8. Role com a roda do mouse até mensagens antigas: a rolagem não volta sozinha para o fim enquanto ninguém escreve.
9. Quando o chat da Blizzard mostra o separador "Mensagens não lidas" ou "Hoje", o Bate-papo do addon mostra também as mensagens de antes dele, como a Blizzard ao rolar para cima. Se faltar alguma logo antes do separador, reabra a aba depois de 1 s: o pedido ao servidor deve preencher o buraco.
10. Separadores no Bate-papo: "Hoje", "Ontem" e a data aparecem antes da primeira mensagem de cada dia. Com mensagens novas de quando você estava offline, "Mensagens não lidas" aparece antes delas. Feche e abra a aba: o separador de não lidas some, e na janela da Blizzard ("Ver original da Blizzard") essas mensagens também deixam de aparecer como não lidas. (Não confirmado no WoW Forever: se `GetStreamViewMarker` e `AdvanceStreamViewMarker` funcionam para addons; sem eles, só os separadores de dia aparecem.)
11. Numa masmorra ou raide, durante um encontro (com o roster atualizando): nenhum erro de Lua do addon; a lista de membros, o Início e o bate-papo continuam mostrando o que havia antes da luta.
12. Numa masmorra ou raide, durante um encontro: as mensagens continuam aparecendo (talvez sem cor e sem links), e enviar mostra o aviso de comunicação restrita.

### Tempo de jogo com a guilda

1. Agrupe com um membro da guilda na mesma zona, os dois sem ausente. Depois de alguns minutos, a coluna **TEMPO** da aba Membros mostra o tempo na sua linha (e nas dos seus alts).
2. Fique ausente (`/afk`), ou vá para outra zona, ou saia do grupo: o tempo para de subir. Volte: continua.
3. Em até 10 min, o outro jogador vê o seu tempo na lista dele. Faça `/reload` e **Sincronizar**: o tempo continua o mesmo.
4. No Início da janela do addon, "Mais tempo jogando com a guilda" mostra as pessoas com mais tempo, com você em destaque.
5. Num membro ausente, a bolinha da lista de Membros e de Profissões fica amarela.

### Membros no mapa

1. Com dois personagens da guilda online, os dois com o addon, abra o mapa (M) num deles: em até 5 s o outro aparece como um quadrado na cor da classe, no lugar certo da zona. Ande com o outro: o quadrado acompanha.
2. Abra o mapa do continente e o de uma cidade (bairro) da zona: o quadrado continua no lugar certo. Num mapa de outro continente, ele não aparece. Afaste o zoom até o mapa de Azeroth (os dois continentes): o quadrado aparece no lugar certo, nos Reinos do Leste e em Kalimdor. Com o OpenMap e o mapa contínuo dele ligado: o quadrado aparece no lugar certo, por cima do mapa, e acompanha ao arrastar, dar zoom e afastar até o mundo todo. Desligue o OpenMap: o mapa da Blizzard continua mostrando o quadrado.
3. Dê zoom no mapa: o quadrado fica do mesmo tamanho. Clique e arraste em cima do quadrado: o mapa continua respondendo, sem "ação bloqueada".
4. Com o Questie e o OpenMap ligados, ponha o quadrado em cima de um ícone de missão, de mestre de voo ou de caixa de correio, no mapa (com e sem o mapa contínuo do OpenMap) e no minimapa: o quadrado fica por cima. As barras e botões do OpenMap continuam por cima do quadrado.
5. Passe o mouse no quadrado: aparecem nome, nível, posto, item level e main/alt, zona e há quanto tempo a posição chegou. Em voo, aparece "Em voo".
6. Entre numa masmorra com o outro: em até 75 s o quadrado some. Saia: volta.
7. Em Configurações › Mapa, desligue **Compartilhar minha posição** no outro: em até 75 s ele some do seu mapa. Desligue **Mostrar os membros no mapa** no seu: os quadrados somem na hora.
8. **Minimapa** (fora de grupo com o outro): fique a umas 50 jardas dele. O quadrado aparece no minimapa na direção certa e acompanha (aos saltos) quando ele anda. Confirme que `C_Minimap.GetViewRadius` existe no WoW Forever: `/run print(C_Minimap and C_Minimap.GetViewRadius and C_Minimap.GetViewRadius())` deve mostrar um número.
9. Mude o zoom do minimapa (+/−): o quadrado se aproxima ou afasta do centro e some quando o outro sai do alcance. Entre num prédio (minimapa de lugar fechado): continua no lugar certo.
10. Ligue **Girar minimapa** (Interface › Minimapa) e gire o personagem: o quadrado gira junto e continua apontando para o outro.
11. Convide o outro para o grupo: o quadrado do addon some do minimapa e do mapa-múndi (M) e fica só o ponto da Blizzard. Desligue **Mostrar os membros no minimapa**: os quadrados somem.

### Membros por perto

1. Ligue as placas de aliados (Shift+V) e chegue perto de um membro da guilda: o logo da guilda aparece em cima do nome da placa dele. Um jogador de fora da guilda fica sem logo, inclusive jogadores da Horda (de outra guilda) que aparecem e somem perto de membros da guilda. Se um deles mostrar o logo, alvo nele e rode `/run print(UnitIsInMyGuild("target"), UnitGUID("target"))`.
2. Passe o mouse no membro: o tooltip mostra a linha com o logo, o posto e, se ele tem o addon, o item level e main/alt. Num jogador de fora da guilda, nada muda.
3. Entre numa masmorra com o membro: o logo não aparece (placas protegidas) e não há erro de Lua.
4. Em Configurações › Membros por perto, desligue **Logo da guilda na placa de nome**: o logo some na hora. Desligue **Posto, item level e main/alt no tooltip**: a linha some.
5. Ponha um marcador de alvo (caveira, xis...) em um membro da guilda: o marcador aparece em cima do nome no tamanho do logo, e o logo menor fica em cima dele. Tire o marcador: o logo volta para cima do nome. Com placas de outro addon (EllesmereUI, por exemplo), confira que o logo não cobre o marcador.
6. Em **Tamanho do logo**, clique em + até 300%: o logo nas placas visíveis cresce na hora, até o triplo. O − volta até 100%.
7. Na aba Configurações, a roda do mouse rola até o fim das opções.

### Item level e main/alt

1. Com o Lorde e o membro online, os dois com o addon, abra a lista de **Membros** (J). Na linha de cada um aparece o item level à direita, igual ao da ficha do personagem (arredondado). Quem não tem o addon fica sem texto.
2. No membro, `/vdl main`. Em poucos segundos, a linha dele no Lorde mostra "· Main".
3. Logue com outro personagem da mesma conta que esteja na guilda: a linha dele mostra "· Alt", e o tooltip mostra "Item level N · Alt de <main>".
4. Numa conta sem main (apague `main` nas SavedVariables ou desmarque nas Configurações), entre no jogo: poucos segundos depois aparece "<personagem> é o seu main?". **Não**: some e não volta neste personagem após `/reload`, mas aparece num alt. **Sim**: vira main e o popup não aparece mais em nenhum personagem.
5. Troque uma peça de equipamento: cerca de 10 s depois, o item level muda no outro jogador.
6. Role a lista e alterne "Mostrar Membros Desconectados": os textos acompanham as linhas certas (nenhum texto fica na linha de outro membro).
7. Selecione outra comunidade: a lista dela não mostra os textos do addon.
8. Abra o **Bate-papo** da guilda: a lista de membros à direita não mostra o item level na linha, nem com nomes longos; o tooltip continua com "Item level N · …". Volte para **Membros** (original da Blizzard): o texto volta nas linhas.

### Idioma

1. Com o jogo em português, tudo continua em português.
2. Mude o idioma do jogo para inglês (no Battle.net, nas opções do jogo) e entre: janelas, abas, botões, menus, dicas, Configurações, boas-vindas e mensagens no chat aparecem em inglês, e as datas como "Saturday, November 14, 2026". Os títulos e descrições dos eventos continuam como no site.
3. `/vdl help` mostra os comandos em inglês; `/vdl import`, `/vdl members` e `/vdl importar` funcionam nos dois idiomas.
4. Um oficial em português envia um alerta: no chat da guilda aparece "[Alerta] …" para todos.
5. Com um membro em português e outro em inglês, os dois com o addon: na aba Profissões, cada um vê o nível do outro (casado pelo ID da profissão).

### Fora da guilda

1. Com um personagem sem guilda, `/vdl`, o botão do minimapa e `/vdl importar` abrem só a janela de boas-vindas, com o link do Discord selecionado. Ctrl+C copia o link.
2. Com um personagem de outra guilda: o mesmo comportamento, e nenhuma mensagem de addon é enviada.

### Membro

1. Com o Lorde online e com dados, entre no jogo com o membro. Em até cerca de 20 s, o calendário do addon do membro recebe os eventos. O cabeçalho diz "Recebido … de <Lorde>".
2. Com os dois online, o Lorde importa uma string nova. O membro recebe sem fazer nada.
3. `/vdl sincronizar` no membro, sem dados novos: nada muda.
4. No membro, `/vdl importar` com uma string mais antiga: deve aparecer o aviso de exportação antiga.
5. Com dois Lordes online, entre com o membro: só um deles deve responder. Para conferir, ative o log de mensagens de addon com `/etrace` ou um addon de debug.
6. Mova temporariamente um personagem para um cargo diferente de Grão Lorde e Lorde e importe com ele uma string mais nova: os membros não devem aceitá-la.
7. Saia e entre no jogo: os eventos continuam no calendário (SavedVariables).

### Alerta de raide

1. No Lorde, `/vdl alerta Raide no Núcleo às 20h | entrem`. O chat da guilda mostra `[Alerta] Raide no Núcleo às 20h / entrem`. O Lorde e o membro veem o aviso no centro da tela e ouvem o som do aviso de raide.
2. Envie outro alerta antes de 30 s: deve aparecer "Aguarde … s".
3. No membro, `/vdl alerta teste`: deve aparecer que só o Grão Lorde e os Lordes podem enviar. A aba **Administração** não aparece na janela do membro.
4. Num encontro de chefe, tente enviar: deve aparecer o aviso de comunicação restrita, e nada é publicado.
5. Um membro que entra depois do alerta não o vê.

### Mensagem de recrutamento

1. No Lorde, **Administração** > **Editar texto**: escreva o texto, escolha o canal no botão **Canal** e clique em **Salvar e enviar**. A mensagem aparece no canal escolhido (confirme que não aparece "ação bloqueada") e o cartão mostra o texto e o canal.
2. Clique em **Enviar no canal** antes de 60 s: deve aparecer "Aguarde … s".
3. No Grão Lorde (ou outro Lorde), o cartão mostra o mesmo texto, e a janela mostra quem salvou e quando. Mude o texto: o primeiro Lorde recebe a versão nova.
4. Saia e entre no jogo num Lorde sem o texto: o texto chega pela guilda depois de alguns segundos.
5. No membro, a aba **Administração** não aparece.

### Aviso de versão nova

1. Num personagem, instale uma versão mais nova do addon (mude o número no `.toc` para testar); no outro, deixe a atual.
2. Entre no jogo com o personagem de versão antiga com o outro online: depois de alguns segundos, o chat mostra "Há uma versão nova do addon (…); a sua é …". O aviso não se repete ao clicar em **Sincronizar**.
3. No personagem de versão nova, nenhum aviso aparece.

### Diagnóstico

1. `/vdl status` mostra a versão, o personagem e o posto, o calendário, a sincronização, a comunicação, os membros online com o addon e o mapa.
2. Num encontro de chefe, `/vdl status` mostra "Comunicação restrita: sim".
3. Na aba **Membros**, um membro offline mostra "Offline · há N d" (ou h, mês) na zona.

### Desempenho

1. Numa hora movimentada, olhe a memória do addon (por exemplo, no menu de addons ou com `/run UpdateAddOnMemoryUsage() print(GetAddOnMemoryUsage("VanguardaDaLuz"))`, em KB) por alguns minutos: ela deve subir devagar e não ficar entre as maiores.
2. Quando alguém da guilda entra no jogo, não há engasgo.
3. Perto de um membro da guilda com o addon (o quadrado dele no minimapa), parado: a memória do addon fica estável, sem subir a cada segundo. Confirme que `/run print(UnitPosition("player"))` mostra números fora de instâncias (sem eles, o addon usa o caminho pelo mapa, que cria lixo só enquanto você anda).
4. Andando, o quadrado do membro continua no lugar certo do minimapa (igual à 0.7.0), também com **Girar minimapa** ligado.
