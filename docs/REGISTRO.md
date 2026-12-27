# Registro de decisões e entregas

## Mapa atual

| Caminho | Conteúdo |
|---|---|
| [README](../README.md) e [AGENTS](../AGENTS.md) | Entrada do projeto e instruções para a próxima conversa |
| [Plano](../PLANO.md) | Experiência do jogador, regras, escopo e caminhos futuros |
| [Cidade](CIDADE.md) | Proposta de bairro, regras de estacionamento, viabilidade, hipótese de público e negócio |
| [Cais 07](LOBBY.md) | Pesquisa, interação social, entrada na partida e alcance dos convites |
| [Club](../roblox/src/server/Club.luau) e [ClubView](../roblox/src/client/ClubView.luau) | Entrada no cais, ações, filas, seletor de convites, câmera e liberação do Pátio |
| [QuayTrial](../roblox/src/server/QuayTrial.luau) e [teste](../roblox/tests/quay.test.luau) | Praça, avenida leste, fachada, pedestre e aproximação da varanda ocupada em T19 |
| [Promenade](../roblox/src/server/Promenade.luau) e [CityMap](../roblox/src/client/CityMap.luau) | Construção das nove quadras, terminais e mapa com direção e visita. [Teste de entradas](../roblox/tests/venues.test.luau) cobre espaço e orientação em Harbor |
| [Marquee](../roblox/src/server/Marquee.luau) | Estado das fachadas, bilheteria e telão. [Teste do Cine 07](../roblox/tests/marquee.test.luau) compara pilotos, espectadores, vida e fases |
| [MotorPool](../roblox/src/server/MotorPool.luau), [Parking](../roblox/src/server/Parking.luau) e [teste](../roblox/tests/parking.test.luau) | Carros urbanos, portas e reservas. checkLayout testa recuperação de montagem e checkLast disputa a última vaga em F7 |
| [CityTour](../roblox/src/server/CityTour.luau) e [teste](../roblox/tests/tour.test.luau) | Rotas automáticas até o cinema, velocidade de aproximação e frenagem diante de outro carro |
| [CityMetrics](../roblox/src/client/CityMetrics.luau) e [teste](../roblox/tests/citymetrics.test.luau) | Leitura de desempenho do cliente, câmera e apoio no piso durante T19 no Studio |
| [CameraArm](../roblox/src/client/CameraArm.luau) e [testes](../roblox/tests/camera-arm.test.luau) | Distância e altura da câmera na arena junto aos muros. Startup aplica o mesmo ajuste a quem assiste |
| [Pilot](../roblox/src/server/Pilot.luau), [PilotMotion](../roblox/src/client/PilotMotion.luau), [Stride](../roblox/src/shared/Stride.luau) e [teste](../roblox/tests/pilot.test.luau) | Corpo local do piloto, movimentos e poses |
| [Lineup](../roblox/src/server/Lineup.luau) e [Harbor](../roblox/src/shared/Harbor.luau) | Ordem das partidas, convites, confirmação da dupla e circulação. [Fila](../roblox/tests/lineup.test.luau) e [confirmação](../roblox/tests/ready.test.luau) cobrem prioridade, prazo e identidade da proposta |
| [Padrões](PADROES.md) | Preferências reutilizáveis, Git e modelos de registro |
| [Quadro](QUADRO.md) | Única lista de tarefas, estado e próxima ação |
| [PC](PC.md) e [Testes](TESTES.md) | Instalação, execução e critérios de aceite |
| [Impactos](IMPACTOS.md) | Pesquisa, calibração de colisões, zonas e contrato da armadura |
| [Rollover](../roblox/src/server/Rollover.luau) e [BodyMotion](../roblox/src/client/BodyMotion.luau) | Capotamento e retorno no servidor, suspensão e inclinação visual no cliente |
| [PanelDamage](../roblox/src/shared/PanelDamage.luau) e [PanelView](../roblox/src/client/PanelView.luau) | Desgaste, estágios das dez peças e efeitos visuais de quebra |
| [Feedback](../roblox/src/shared/Feedback.luau) e [CrashView](../roblox/src/client/CrashView.luau) | Eliminação única, restauração ao sair do combate, áudio, fumaça, faíscas e vibração. [Regressão](../roblox/tests/round.test.luau) |
| [Round](../roblox/src/shared/Round.luau) e [RoundView](../roblox/src/client/RoundView.luau) | Cronômetro e desempate no servidor, apresentação da largada e do placar no cliente |
| [ArenaRoom](../roblox/src/server/ArenaRoom.luau), [Duel](../roblox/src/server/Duel.luau) e [MatchRules](../roblox/src/shared/MatchRules.luau) | Sala, entrada conjunta dos dois pilotos, observadores e comandos aceitos pelo servidor |
| [StudioFrontal](../roblox/src/shared/StudioFrontal.luau) e [teste](../roblox/tests/studio-frontal.test.luau) | T06 na Arena padrão com dois clientes locais. T em cada janela combina um horário para acelerar |
| [T06](../roblox/tests/studio/StudioDuel/init.luau), [Observer](../roblox/tests/studio/StudioDuel/Observer.luau) e [projeto de teste](../roblox/tests/t06.project.json) | Ensaio isolado de dois clientes com leitura dos painéis |
| [Depot](../roblox/src/server/Depot.luau), [Yard](../roblox/src/shared/Yard.luau) e [Track](../roblox/src/server/Track.server.luau) | Pátio industrial, geometria das rampas, troca para pista plana |
| [Obstacles](../roblox/src/shared/Obstacles.luau) e [Roadblocks](../roblox/src/server/Roadblocks.luau) | Geometria das ilhas e caixas, desvio dos bots, quebra e restauração |
| [Supplies](../roblox/src/shared/Supplies.luau), [SupplyRound](../roblox/src/server/SupplyRound.luau) e [SupplyView](../roblox/src/client/SupplyView.luau) | Regras dos itens, arbitragem da coleta, contadores, indicadores e efeitos |
| [SupplyProbe](../roblox/src/server/SupplyProbe.luau) e [suíte T07](../roblox/tests/supplies.test.luau) | Ensaio com Shift no Studio e regressões isoladas |
| [SupplyEffects](../roblox/src/client/SupplyEffects.luau) | Contorno por feixes no perímetro do carro e ativação ou limpeza dos rastros |
| [ProbeKey](../roblox/src/shared/ProbeKey.luau) e [CombatProbe](../roblox/src/server/CombatProbe.luau) | Atalhos do Studio solo e medições dos ensaios de contato, piso, recuperação e efeitos |
| [SkidMarks](../roblox/src/client/SkidMarks.luau), [CombatHud](../roblox/src/client/CombatHud.luau) e [teste](../roblox/tests/tirefx.test.luau) | Apoio de cada pneu traseiro, poeira, marcas e aviso de vida do piloto |
| [Effects](../roblox/tests/studio/StudioDuel/Effects.luau) e [teste de leituras](../roblox/tests/duelfx.test.luau) | Critérios de efeitos por cliente em Arena-T06 e casos que devem reprovar |
| [Arquivo web](../legacy/) | Protótipo original, instruções antigas, dependências declaradas e testes |

Em `roblox/`, setup.ps1 prepara ferramentas, build.ps1 testa e gera o lugar mapeado por default.project.json. src/server/Track.server.luau cria o circuito, src/client/Startup.client.luau confirma a carga e src/shared/Drive.luau calcula aceleração com testes em tests/drive.test.luau.

## Decisões de 26/12/2026

| ID e estado | Decisão e motivo | Impacto e revisão |
|---|---|---|
| D01 · adotada | Congelar o projeto web em `legacy/` por solicitação do responsável. | Preservar o histórico e consultar ideias sem manter duas implementações ativas. Só reabrir com pedido explícito. |
| D02 · adotada para planejamento | Desenvolver no Roblox, em Luau, com validação local no Windows. | Reaproveitar regras e cenários de teste. Recriar física e controles no Studio. |
| D03 · proposta | Usar Rojo para reproduzir o lugar a partir do Git e entregar um arquivo local. | Validar ferramentas em P0. Rever se a entrega exigir plugin só para jogar. |
| D04 · proposta | Começar pela direção e testar solo e com dois clientes antes de escalar. | Os limites de participantes e o balanceamento dependem de evidências. Rever após P4. |
| D05 · adotada | Manter preferências, quadro, decisões, testes e commits no repositório para retomar sem chat. | A rotina chamada Hardness está em [Padrões](PADROES.md). Rever quando o responsável atualizar o padrão. |

## Referências do protótipo

- `legacy/src/index.ts` concentra menu, duas IAs, cores, partículas, colisão do jogador, câmera e reinício. O novo jogo precisa considerar também impactos entre adversários e vitória quando o último rival sai.
- `legacy/src/Car.ts` e `legacy/src/Damage.ts` inspiram os 200 pontos de vida e a proteção frontal. `legacy/src/PowerUp.ts` e `legacy/src/Upgrade.ts` servem de referência para bônus.
- `legacy/src/Physics.ts` e `legacy/src/index.ts` importam `legacy/src/stubs/cannon-es.ts`. Nessa implementação, `Body.applyForce`, `Body.addEventListener` e `World.step` têm corpos vazios. Isso explica por que testes isolados podiam passar sem simular o deslocamento. T01 exige medição no servidor.
- `legacy/AGENTS.md` preserva a cronologia original. As entradas históricas descrevem intenções e mudanças da época, sem garantia de funcionamento na versão arquivada.

## Sessões

### 2026-12-26 · P0-01 e P0-02 · Arquivamento e plano

- Base limpa em `ca9134cfc319e4f2c2e9ee148460a208a667c25c`. Antes do arquivamento, `npm.cmd test` passou em 40 de 40 testes e `npm.cmd run build` terminou com aviso de pacote acima de 500 kB. Não houve teste visual da versão web.
- `35da032` moveu 56 arquivos versionados sem alterações. Árvore Git original e de `legacy/` iguais a `ae0c17de02b131b52c23f52b28c060a00866d386`. As pastas locais ignoradas `node_modules` e `dist` também foram movidas, sem entrar no Git.
- `2dbe741` registrou o plano. `22f0d1a` documentou PC e testes. `5c5ae3e` registrou preferências. O commit com P0-02 no assunto reúne a navegação, o quadro, este histórico e as instruções de continuidade.
- Verificação concluída com 36 links locais válidos, 22 IDs de tarefas distintos e 10 cenários referenciados. Conferência por `git diff --check` e comparação de árvores com `git rev-parse 'ca9134c^{tree}'` e `git rev-parse HEAD:legacy`.
- Studio e Rojo não confirmados neste PC. Nenhum teste Roblox executado. Retomar em P0-03 pelo [guia do PC](PC.md).

### 2026-12-26 · D06 · Sincronização entre computadores

Por preferência expressa, AGENTS.md e PADROES.md passam a exigir push verificado após cada commit. Os cinco commits anteriores já estavam em origin/main até 782cca2. A próxima atividade continua sendo P0-03.

### 2026-12-26 · P0-03 e P0-04 · Ambiente

Studio 0.751.0.7511605 encontrado. D03 adotada com ferramentas locais e versões fixas, sem alterar PATH. Luau retornou código 1 na asserção inválida de controle. Sete verificações de velocidade passaram, a compilação e o build Rojo geraram Arena.rbxlx. Próxima validação no Studio.

### 2026-12-26 · P1-01 e P1-02 · Primeira pista dirigível

- D07 · A validação de ambiente usou a própria pista duas vezes em vez da Baseplate genérica. O teste solo desativa o avatar e cria o carro diretamente. A posição de largada é única até P3.
- Em roblox/src, server/Vehicle.luau monta o chassi rígido e rodas visuais. server/Driver.server.luau controla velocidade, rotação, recuperação e teste de deslocamento no servidor. client/Startup.client.luau lê entradas, move a câmera e desenha o painel. shared/Drive.luau concentra as regras de direção. A velocidade é aplicada à montagem física a cada passo. Rever a resposta aos impulsos de colisão em P2.
- Build passou com 18 verificações em roblox/tests/drive.test.luau, incluindo frenagem a 30, 60 e 120 Hz. T00 e T01 passaram em Test solo. O painel registrou deriva 0,00 e avanço de 148,9 studs. Após ajustar a frenagem automática e reabrir o arquivo, deriva 0,00 e avanço de 146,6 studs. Velocímetro voltou a zero.
- Próximo passo em P1-02 — T02 ainda parcial. Confirmar manualmente curvas, ré, freio, órbita, perda de foco e recuperação. Registrar opinião do jogador em P1-03. Não há combate nesta entrega.

### 2026-12-26 · P1-02 e P1-03 · Revisão da direção

O jogador relatou atraso em A/D, giro excessivo, direção mecânica e câmera presa ao chassi. Em 99d1b80 havia coleta a cada 50 ms, giro instantâneo e remoção de toda velocidade lateral por passo. Não houve medição de latência ponta a ponta.

- D08 · Em Studio solo, o motorista simula o carro a cada PreSimulation. O servidor assume em T01, reinício e fora do solo local. O cliente envia mudanças imediatamente no modo servidor, com repetição a cada 100 ms. Referência de [propriedade de rede](https://create.roblox.com/docs/physics/network-ownership). Antes de estender ao multiplayer, validar movimentos e colisões com dois clientes.
- D09 · Manter chassi arcade próprio nesta comparação. [A-Chassis](https://github.com/lisphm/A-Chassis/blob/main/Scripts/Drive.luau) separa velocidade de esterço, retorno e redução com velocidade. [Raycer](https://github.com/Ransomwave/Raycer) oferece suspensão por raycasts e forças de pneu e é candidato para um teste separado caso falte sensação de peso. Nenhuma dessas dependências foi instalada.
- Em roblox/src/shared/Drive.luau, modelo de bicicleta com 7 studs entre eixos, ângulo máximo de 24 graus em baixa e redução com velocidade. Aderência progressiva em shared/Simulate.luau, chamada por server/Driver.server.luau ou client/Startup.client.luau. C alterna a câmera rígida e a câmera com amortecimento angular e visão adiante, padrão no início.
- Testes em roblox/tests/handling.test.luau e drive.test.luau passaram. A 40 studs/s, toque ideal de 100 ms passou de 10,03 graus para 3,67–3,69 graus incluindo retorno a 30/60/120 Hz. Resultado de cálculo, não latência real.
- Studio solo na cópia Arena-Direcao.rbxlx. U completou a curva local com 16,1 studs à direita, 71,4 à frente e parada. T registrou 0,00 de deriva, 146,1 de avanço e parada. R e C retornaram à largada e exibiram FIXA / LOCAL. Pendente comparar a sensação das duas câmeras, controle manual e demais casos T02.

### 2026-12-26 · P1-03 · Experimento Raycer

A direção local de d985450 foi aprovada pelo jogador. D10 · Preservar a física atual como padrão e oferecer uma comparação opcional em Studio solo antes de escolher um chassi para combate.

- O build gera Arena.rbxlx e Arena-Raycer.rbxlx separadamente. O segundo usa roblox/raycer.project.json, experiment/Pilot.server.luau, experiment/Tune.luau e uma adaptação de [Raycer ce1d4ab](https://github.com/Ransomwave/Raycer/tree/ce1d4ab3f0e171da7cee6b2e288d6d93df5ed661) em experiment/Raycer, com licença MIT no módulo. Foram adaptados controle sem avatar, freio comum, reset e compatibilidade Luau, sem áudio. Os cálculos de mola e pneus são do Raycer.
- A montagem dos painéis em src/server/Vehicle.luau e o controle de câmera em src/client/Startup.client.luau são compartilhados. O experimento usa quatro rodas com suspensão e simulação local. O driver original permanece exclusivo do lugar padrão.
- Suítes Luau aprovadas, incluindo tests/raycer.test.luau. Ambos os lugares foram gerados. No Studio, T no Raycer mostrou 0,00 de deriva e 146,1 studs de avanço. U mostrou 28,3 à direita e 62,2 à frente, com parada. R retornou à largada. Referência anterior d985450 em U foi 16,1 à direita e 71,4 à frente. Uma execução por versão não mede preferência. T no Raycer é local, no padrão é medido pelo servidor.
- Pendente ouvir a preferência entre as versões e completar a avaliação manual T02. Manter o experimento fora do multiplayer.

### 2026-12-26 · P1-03 · Velocidade

D11 · O jogador percebeu pouca diferença entre os chassis e pediu mais velocidade e freio de mão. Manter o arcade aprovado como principal para a derrapagem. Em roblox/src/shared/Drive.luau e roblox/experiment/Tune.luau, aumentar a máxima de 80 para 96 studs/s e a aceleração de 34 para 42 studs/s². Freio reto de 95 para 100 studs/s² para manter parada em até um segundo. Ré e esterço comum preservados. Suítes e builds passaram. O ensaio de reta em tests/drive.test.luau passou a exigir velocidade 96 e distância de 177 a 181 studs a 30, 60 e 120 Hz.

### 2026-12-26 · P1-02 e P1-03 · Freio de mão

D12 · Reutilizar o chassi arcade e variar a aderência pela velocidade longitudinal. [A-Chassis](https://github.com/lisphm/A-Chassis/blob/main/Scripts/A-Chassis%20Tune.luau) permite configurar a força e a distribuição do freio de mão, mas exigiria migrar o veículo. [Raycer](https://github.com/Ransomwave/Raycer) não oferece derrapagem nativa. O [guia da comunidade Roblox](https://devforum.roblox.com/t/how-to-implement-vehicle-mechanics-using-constraints/3575431) descreve a perda de aderência traseira. Aqui o efeito é uma aproximação arcade sobre o corpo rígido, sem simular pneus isoladamente.

- Em roblox/src/shared/Drive.luau e Simulate.luau, a perda de aderência cresce entre 12 e 84 studs/s para a frente. Espaço intensifica o deslizamento e o giro em curva. Em reta mantém o freio. Startup.client.luau e SkidMarks.luau mostram aviso e marcas temporárias conforme o movimento lateral medido.
- Build e testes Luau passaram. tests/handling.test.luau agora informa velocidade ao calcular aderência. tests/drift.test.luau verifica curva normal, freio, simetria, ré e recuperação a 30/60/120 Hz. A 60 Hz, a manobra de meio segundo com freio atingiu picos laterais de 0,26 / 7,66 / 33,78 studs/s entrando a 20 / 50 / 85. Sem freio a 85, pico de 8,69.
- Studio solo na cópia Arena-Drift.rbxlx do build principal. T01 registrou 0,00 de deriva e 181,8 studs de avanço. G passou com pico de 30,8 e recuperação para 0,6 studs/s, seguido de parada. Marcas e aviso visíveis na repetição. R restaura a largada. Pendente avaliação do jogador sobre a intensidade e os controles manuais de T02.

### 2026-12-26 · P1-03 e P2-01 · Aceite da direção e regras de combate

O jogador aprovou a versão com freio de mão e autorizou avançar. Restam casos manuais de T02, sem bloquear o combate. O módulo roblox/src/shared/Combat.luau calcula danos, vida e abates por par. roblox/tests/combat.test.luau cobre T03, contato prolongado, separação, intervalo, empate e sete impactos fortes. Todas as suítes e os dois builds passaram. Próximo passo em P2-02.

### 2026-12-26 · P2-02 · Regressão na velocidade de impacto

Na primeira série de seis investidas em Studio solo, sobraram 148/44 pontos em vez de 140/20. A diferença é compatível com uma leitura de velocidade após a desaceleração. D13 · Em roblox/src/shared/Combat.luau, guardar a aproximação plausível por até 120 ms perto do contato, descartar quando os veículos se afastam e consumir no contato. roblox/tests/combat.test.luau cobre queda abrupta antes do toque, validade, frenagem e afastamento. Suíte Luau aprovada. A janela é uma estimativa para o treino, a reavaliar em rede.

### 2026-12-26 · P2-02 e P2-03 · Treino validado

Em roblox/src/server, Training.luau mede a separação dos chassis e decide o dano no servidor. Driver.server.luau liga o treino ao jogador e Vehicle.luau permite mudar a pintura. Em roblox/src/client, CombatHud.luau exibe as vidas e o impacto. Startup.client.luau trata B, R e N. O alvo é fixo neste treino solo.

- T03 · Na primeira versão, impactos a 11 e 58 studs/s causaram respectivamente 1/4 e 7/22 pontos de dano. Após a correção 37a593d, a primeira investida a 96 descontou 10/30.
- T04 · No Studio, B seguido de R e B até sete investidas. Vidas observadas após a primeira, quarta, sexta e sétima foram 190/170, 160/80, 140/20 e 130/0. Não houve cobrança extra no contato prolongado. O alvo desapareceu e o painel mostrou ALVO DESTRUÍDO. N restaurou a largada, o alvo, o painel e 200/200. Uma janela do Studio ficou aberta.
- Suítes Luau e builds padrão e Raycer passaram. Crédito único e empate verificados em testes de lógica. A validação entre carros móveis depende dos bots de P3-01. Os efeitos de destruição estão previstos em P4.

### 2026-12-26 · P3-01 · Decisões de direção dos bots

D14 · Usar os controles contínuos de Simulate em vez de mover os bots diretamente. roblox/src/shared/BotBrain.luau calcula direção e aceleração, escolhe alvos e alterna ré e saída de bloqueios. roblox/tests/bots.test.luau passou a 30, 60 e 120 Hz e validou os três pares de contato. Todas as suítes e os dois builds passaram. Próximo passo — ligar os carros à pista.

### 2026-12-26 · P3-01 · Combate solo no Studio

D15 · O modo padrão agora coloca o jogador contra dois rivais que também podem se atacar. O azul persegue diretamente e o vermelho antecipa mais o movimento. Em roblox/src/server, Battle.luau controla a partida e os bots, Contact.luau mede os impactos também usados por Training.luau e Driver.server.luau alterna os modos. Em roblox/src/client, Startup.client.luau lê os atalhos e CombatHud.luau mostra vida, dano, abates e resultado.

- T04 e T05 parciais no Studio · Houve dano nos três carros. O painel registrou 9 pontos perdidos pelo jogador e pelo vermelho no mesmo impacto. Os bots circulavam demais perto do alvo. Acrescentamos ré para realinhamento em BotBrain.luau e teste de regressão em bots.test.luau.
- Após o ajuste, as vidas de jogador, azul e vermelho passaram de 181/135/169 para 181/69/120. Os bots podem duelar por algum tempo enquanto o jogador fica parado. Avaliar a frequência com o jogador dirigindo.
- N restaurou os três carros com 200 de vida. M e B repetiram o ensaio contra o alvo fixo a 96 studs/s com vidas 190/170. M retornou à arena com três carros aguardando a largada.
- Suítes Luau e builds padrão e Raycer passaram. Ainda falta observar a recuperação junto à parede no Studio e jogar até o fim para validar eliminações, crédito e resultado em P3-02.

### 2026-12-26 · D16 · Ordem do piloto

Após jogar com dois bots, o jogador pediu peso nas colisões, arrasto, capotamento e amassados. PLANO.md antecipa física e destruição localizada para P3.1 e P3.2. docs/QUADRO.md preserva os IDs da rodada e multiplayer. docs/TESTES.md acrescenta T10–T15. Começar pelo T10 no modo padrão. Rever o equilíbrio com o jogador antes de aumentar a complexidade.

### 2026-12-26 · P3.1-01 · D17 · Resposta à pancada

Contact.luau fornece a normal. Battle.luau calcula a velocidade do centro de massa e estima o ponto atingido pela sobreposição na tangente. O servidor calcula a resposta uma vez por contato com dano. O dono da física aplica apenas a parcela de velocidade que falta para separar os carros. Startup.client.luau recebe a resposta no solo e Driver.server.luau limpa o estado ao reiniciar. shared/Impact.luau e Simulate.luau misturam giro e aderência temporários à direção por até 0,74 s. Manter o treino fixo como referência de dano.

Suítes Luau, incluindo tests/impact.test.luau a 30, 60 e 120 Hz, e ambos os builds passaram. Studio solo com Enter, sem acelerar, marcou 40 studs/s após as batidas e vidas 188/173/179. A barreira atrás do carro encobriu a câmera. M e B deram IMPACTO OK a 95 studs/s com vidas 190/170. T10 parcial. Corrigir a visibilidade, repetir T02 e comparar porta e quinas em movimento.

### 2026-12-26 · P3.1-01 · D18 · Visibilidade junto à parede

O recuo colocou a câmera atrás da barreira. Em roblox/src/client, Startup.client.luau consulta obstáculos na linha de visão e FadeWalls.luau altera somente a transparência local das barreiras que encobrem o carro. Preserva colisões e restaura a aparência após sair. roblox/tests/walls.test.luau cobre filtragem, repetição e restauração. Todas as suítes e os dois builds passaram.

No Studio, Enter sem acelerar levou o carro à parede, visível através dela com vidas 181/172/171. M e U confirmaram T02 automático OK, X 17,8 e Z 94,6. M restaurou a arena com 200 por carro. T10 ainda requer comparar em movimento o centro da porta e as duas quinas a velocidades diferentes antes de ajustar o arrasto em P3.1-02.

### 2026-12-26 · P3.1-01 e P3.1-02 · D19 · Arrasto durante contato

Conservar o contato físico do Roblox. Em roblox/src/shared, Push.luau estima esforço na direção do contato com base nos comandos, orientação e massa. A altura e inclinação estimam apoio no piso plano. Simulate.luau reduz a correção lateral enquanto o carro cede. BotBrain.luau sustenta um ataque na porta por até 1,05 ou 1,4 s antes da ré. Em src/server, Contact.luau separa a velocidade atual da amostra de dano, Battle.luau combina as cargas sem somar a de vários atacantes e Driver.server.luau recebe comandos mesmo com direção local. src/client/Startup.client.luau mostra a disputa. A prensagem permanece em P3.1-03.

CombatProbe.luau organiza ensaios isolados no Studio solo. tests/push.test.luau cobre força, freio, liberação, IA e contato prolongado a 30/60/120 Hz. Suítes Luau e dois builds passaram. No Studio, P marcou T11 OK com 49,1 studs, 2,2 s sob pressão e uma cobrança. Vidas 199/196, separação em ré. J/K/L a 75 studs/s iniciais mediram 16,2 / 13,3 / 15,9 studs e +31° / 0° / −31,9°. Shift+K a 35 iniciais mediu 2,3 studs e 0°. Os ensaios rápidos permitem novos impactos após separação. N e Enter retomaram a disputa com os dois rivais.

O ensaio manual O usa a direção local com os dois bots sem acelerar. Durante a tentativa de completar as duas quinas lentas, a automação do Studio deixou de responder. Falta confirmar O com W e S, as duas quinas lentas e a disputa lado a lado contra IA. Se houver um resultado na tela, pressionar N e aguardar um segundo antes do próximo ensaio.

### 2026-12-26 · P3.1-02 · D20 · Atalho do treino livre

Após recuperar o controle do Studio, Shift+J e Shift+L mostraram 2,4 studs e respectivamente +5,6° e −5,6°. O atalho O não abriu o treino em duas tentativas. Substituído por H em Startup.client.luau, CombatProbe.luau, push.test.luau e guias. Repetidos testes Luau e os dois builds com sucesso. No Studio, H posicionou o azul de lado, com TREINO LIVRE e três vidas em 200. O ensaio automático P confirmou o arrasto no servidor. Resta avaliar a sensação segurando W com direção local, a fuga em S e a disputa com IA em movimento.

### 2026-12-26 · P3.1-03 · D21 · Pressão na parede

Prioridade do jogador para prensagem e capotamento. T10 e T11 seguem com pendências. Em roblox/src/server, Pressure.luau compartilha os limites com Track.server.luau. Battle.luau escolhe uma fonte por vítima e exige esforço para dentro da barreira. Carros parados sem esforço não cobram dano. Atraso de 0,75 s, 4 pontos por cobrança com intervalo mínimo de 0,5 s. A troca de atacante reinicia a espera. Driver.server.luau, CombatProbe.luau e client/Startup.client.luau ligam o ensaio V. No Studio o azul caiu de 200 para 192 e depois 184. T12 OK com −16 e interrupção em ré. pressure.test.luau a 30/60/120 Hz, demais testes e ambos os builds passaram.

### 2026-12-26 · P3.1-04 · D22 · Capotamento e recuperação

Em roblox/src/server, Rollover.luau exige pancada frontal na lateral com aproximação a partir de 78 studs/s. Battle.luau desacelera o atacante e o servidor assume a física do alvo durante o giro. Vehicle.luau adiciona colisão no teto. shared/Simulate.luau suspende a direção nesse período e client/Startup.client.luau preserva o horizonte. Queda custa 6 uma vez. Driver.server.luau recebe R para desvirar no local após aterrissar e pelo menos 0,65 s. Recuperação automática em 3,5 s, limite de segurança de 5 s e intervalo de 1,5 s antes de outro capotamento induzido. A posição é limitada ao interior da arena plana. Não há cura. Rever altura de aterrissagem e limites ao construir rampas.

A primeira versão parou de lado. Ajustamos a velocidade do atacante e o giro durante a subida até passar no teste de inversão de CombatProbe.luau. Corrigimos o registro da recuperação manual que chegava e terminava no mesmo passo. tests/rollover.test.luau cobre critérios de impacto, queda, crédito único, tempos e identificação manual. Todas as suítes e builds padrão e Raycer passaram. No Studio solo, F automático, F com R e Shift+F indicaram T13 OK com vítima em 164. V repetiu T12 OK com 16 pontos. Enter confirmou combate com danos entre os três. N restaurou a largada com 200 por carro. Ainda falta medir frequência, retorno da IA após capotamento em partida livre e colisões simultâneas junto à parede.

### 2026-12-26 · P0-05 · D23 · Sincronização local com Rojo

A pedido do jogador, adotar a sincronização do disco para o editor no desenvolvimento da Arena. Abrir Arena.cmd chama roblox/dev.ps1, que usa o Rojo 7.8.1 do projeto, o plugin local RojoManagedPlugin.rbxm, a porta 34872 em loopback e o mapeamento default.project.json. Sem instalação de serviço ou publicação. O build continua disponível para entregas independentes. Usar o editor para sincronizar e reiniciar somente o teste. Ver docs/PC.md e T00.

Instalado o plugin local, iniciado o servidor e conectado Arena.rbxlx. O Studio mostrou ROJO OK / TESTE LOCAL após mudança temporária no CombatHud e voltou à mensagem original após restauração e novo F5. Nenhum rebuild entre os dois testes. Diff do HUD limpo. Atalho reutilizou o processo e a janela em uso. roblox/tests/dev.test.ps1 passou no Windows PowerShell e no PowerShell 7. Verificação local -Check passou. O caminho de primeira abertura pelo atalho em PC sem ferramentas foi simulado apenas na parte de abertura, sem ensaio de instalação em um segundo computador. Próxima sessão de jogo retoma T10 e T11.

### 2026-12-26 · P3.1-01 e P3.1-05 · D24 · Frontal e armadura

O jogador percebeu os carros se repelindo na frontal e pediu proteção maior atrás. O teste de referência reproduziu recuo positivo no Impact, ré imediata em BotBrain e dano traseiro igual ao lateral em Combat. Em roblox/src/shared, esses módulos agora absorvem a aproximação central, separam no máximo 2 studs/s adicionais nas quinas, dão um intervalo aos bots na frontal e aplicam divisores 5/3/1 para traseira, frente e portas. Ver pesquisa em IMPACTOS.md. Os testes em roblox/tests/impact, bots e combat.test.luau mudaram as expectativas antigas deliberadamente. Cobrem também massas diferentes, perfil inválido e isolamento de upgrade.

Em roblox/src, server/Battle e Training publicam as regiões no client/CombatHud. server/CombatProbe e client/Startup acionam X e Z. Studio solo T10 em X e Shift+X mostrou pico de ré 0,0 studs/s nos dois e perdas 10/10 e 8/8. Em Z e Shift+Z o azul avançou 36,5 e 6,9 studs em 1,4 s com perdas frente/traseira de 9/5 e 4/2. Todos mostraram OK. Suítes e builds Arena e Raycer passaram. Próximo passo em P3.1-06, comparar F e K e medir o tempo para recuperar. Referência Git pelo ID P3.1-05.

### 2026-12-26 · P3.1-06 · D25 · Capotamento e suspensão

O jogador relatou transições bruscas. O ensaio novo reproduziu a inversão a 85 studs/s com a regra anterior. Em roblox/src/server, Rollover passou a ponderar direção, massa, ponto do impacto e freio de mão. A animação acompanha o apoio do chassi e do teto. A recuperação normal usa velocidades limitadas em vez do reposicionamento instantâneo de D22. Ver parâmetros, assistência e exceção de segurança em IMPACTOS.md. Battle e Training enviam o evento de Driver ao cliente. Vehicle separa carroceria e rodas. BodyMotion e shared/Impact aplicam balanço local. Startup reduz a variação vertical da câmera. CombatProbe mede etapas do giro e da recuperação.

Em roblox/tests, impact.test.luau e rollover.test.luau cobrem os pulsos, apoio, severidade, ângulos, massas, duração e retorno sem salto a 30/60/120 Hz. A primeira curva de inclinação não atingiu 0,2 rad aos 150 ms no ensaio forte. Antecipamos a inclinação. Suítes e dois builds passaram. No Studio solo, F mostrou CAPOTANDO com 170, DESVIRANDO com 164 e T13 OK / AUTO 164. A sessão foi interrompida durante a nova tentativa. O jogador relatou travamento do PC. Sem causa estabelecida. O teste manual e os demais cenários desta versão continuam abertos no quadro. Referência Git pelo ID P3.1-06.

### 2026-12-26 · P3.1-06 · D26 · Apoio durante a inclinação

Ao comparar o sinal da normal de contato com a rotação de Rollover, a fórmula anterior em roblox/src/client/BodyMotion levantava o lado oposto ao impacto. A regressão em roblox/tests/impact.test.luau falhou no apoio do pneu oposto. Passou com a correção em shared/Impact.axles nos dois sentidos a 30/60/120 Hz. BodyMotion agora lê o eixo real da articulação e Startup mostra o pico nos testes K e Shift+K. A medição é exclusiva do Studio. O chassi permanece no solo nesta fase.

Na retomada, a única janela de Arena reconectou com Rojo. Em Studio solo, T13 F com R mostrou OK MANUAL 164. Shift+F mostrou OK AUTO 164 no azul, com 190 no jogador. X repetiu ré 0,0 e perdas 10/10. V repetiu T12 OK com 16 de pressão. Em combate com Enter os dois rivais atacaram, recuaram e alcançaram novamente o jogador junto à parede, com a câmera livre. Após corrigir o apoio, K mostrou 12,4 studs, giro de cerca de zero e 7° de rodas. Shift+K mostrou 2,5 studs, giro de cerca de zero e 0° de rodas. Perdas frontais/laterais de 9/27 e 4/11, sem queda. A frequência em partidas longas e o retorno da IA em colisões múltiplas ainda merecem observação em P4-04. Próximo passo em P3.1-02. Referência Git por P3.1-06.

### 2026-12-26 · P3.1-02 · D27 · Arrasto com direção local

Em roblox/src, shared/TrialInput alimenta os eixos em server/Driver e client/Startup. server/CombatProbe mede P no servidor e Shift+H começando no cliente. O teste novo mostrou que a aprovação de P não bastava. P avançava 49,7 studs com uma cobrança. Shift+H avançava 1,4 e 1,5 studs em duas tentativas, sem dano. Ao transferir a física apenas perto do toque, avançou cerca de 40 studs mas o pico observado foi 8 e a chegada foi zero. shared/Push.near e server/Battle passaram a antecipar a aproximação inclusive na saída do repouso. Driver preserva velocidades na troca. Ver IMPACTOS.md. A mudança limita D08 durante a disputa. A direção em pista livre continua local.

Studio solo, Shift+H aprovou três vezes com 51,3, 51,9 e 51,3 studs, 2,2 a 2,3 s de pressão, um impacto e controle local recuperado. P fez 50,6 studs em 2,2 s com um impacto. Q mostrou 8,3 studs laterais em 0,90 s de esforço e saída após virar e frear. Shift+P acionava a câmera livre do Studio e foi substituído por Q. Enter mostrou disputa dos bots entre si e retorno ao jogador. F repetiu T13 OK AUTO 164. A sequência local usa os eixos de W e S por código. A sensação ao manter teclas físicas no treino H fica para a avaliação do jogador. A suíte roblox/tests/push.test.luau inclui falhas de retorno, aproximação, tempo esgotado, contato repetido e falta de separação. Próximo passo P3.2-01. Referência Git por P3.1-02.

### 2026-12-26 · P3.2-01 · D28 · Painéis amassáveis

Com o combate validado, avançamos para os danos visuais previstos no plano. Em roblox/src, server/Contact identifica o ponto atingido e shared/PanelDamage acumula desgaste após a armadura. server/Vehicle separa painéis, portas e luzes mantendo os volumes de colisão. client/PanelView anima o estágio recebido, apaga a luz e solta uma cópia local do acabamento. Battle e Training restauram a aparência ao iniciar outra partida. A forma visual é compartilhada com Raycer, sem alterar a direção experimental. Ver limites em IMPACTOS.md.

O ensaio E de server/CombatProbe e client/Startup inicialmente reposicionava no mesmo passo do impulso e falhou após três golpes. Passou a aguardar 80 ms e restaurar as posições antes de cada ataque. A regressão em roblox/tests/panels.test.luau protege o atraso e os resultados. Studio solo mostrou esquerda 2 e direita 0 na segunda pancada, lanterna apagada, peça solta na quinta, T14 OK com esquerda 3 e direita 1 na sexta. Vidas 164/140, massa preservada e N reparou os dois lados. Shift+F deu T13 OK AUTO 164, Shift+H deu T11 L OK 50,0 studs e 2,2 s com uma cobrança. M e B marcaram 96 studs/s com 190/170. Próximo passo P3.2-02. Referência Git por P3.2-01.

### 2026-12-26 · P3.2-02 · D29 · Efeitos proporcionais

Em roblox/src/server, Driver cria CrashCue. Contact, Battle e Training usam o dano confirmado. Vehicle.health desliga as colisões de teto e chassi e emite uma única destruição por carro. No cliente, Startup e CrashView aplicam um pulso de até 0,32 s, limitado pela distância, e até oito efeitos simultâneos, removidos em até 1,8 s. CombatHud avisa ao atingir 30% de vida. A explosão é visual e não adiciona força. AudioStreamWriter estava indisponível no Studio local. Para evitar publicação e instalação, usamos três sons internos do Roblox com equalização e velocidade ajustadas. Rever as amostras ao trabalhar no motor. [Sound.PlaybackLoudness](https://create.roblox.com/docs/reference/engine/classes/Sound#PlaybackLoudness) mede o sinal interno.

Em roblox/tests/feedback.test.luau, testar mortes simultâneas, limites, trajetórias e amortecimento. Em Studio solo, cinco execuções de Y em CombatProbe com N entre elas mostraram uma eliminação, zero efeitos pendentes e cerca de 17 ms por quadro. As faíscas iniciais ficavam escondidas. Após trocar por traços de néon com gravidade, L mostrou as faíscas e o sexto Y repetiu T15 OK com 17 ms e pico 637. M e G deram DRIFT OK de 30,9 para 0,6. O teste curto não mede desempenho de partidas inteiras nem o volume nos alto-falantes. Próximo passo P3-02. Referência Git por P3.2-02.

### 2026-12-26 · P3-02 · D30 · Rodada solo e espectador

O jogo parava assim que o jogador era eliminado. Em roblox/src/server, Battle mantém os bots em disputa, Driver bloqueia movimento antes da largada e após a eliminação e recusa comandos da sessão anterior pelo SessionId. O relógio de shared/Round usa os instantes do servidor. A decisão ocorre após o passo de contatos, quedas e pressão. Se ninguém sobreviver, abates não desfazem o empate. A ordem estável no placar não desempata a partida. O ponto inicial atende como garagem provisória. R preserva vida e relógio. No solo, N encerra o teste para todos os carros. Em client, CombatHud e RoundView exibem a decisão e Startup acompanha a direção do sobrevivente, com transição de câmera em 0,4 s e som de impactos relativo ao carro observado.

O ensaio Shift+Y de CombatProbe no Studio solo terminou com 185 de vida e dois abates, depois voltou a 200/200/200. Shift+E exibiu VIDA CRÍTICA e permitiu observar a disputa com D e A. R não reviveu o jogador. Vimos o vermelho sair do canto, vencer com 13 de vida e um abate. O azul também fez um abate. Os carros atravessavam a carroceria laranja eliminada porque o chassi continuava sendo usado pelo painel. CrashView e shared/Feedback passaram a esconder as peças na explosão e restaurar as transparências ao reiniciar. Repetir Shift+E mostrou apenas os dois rivais na linha de largada. N restaurou o carro e a câmera. roblox/tests/round.test.luau repete a ocultação e restauração cinco vezes e cobre 30/60/120 Hz, relógio, empates e desempates.

No mesmo Studio, Shift+V manteve os bots parados por 180 s, o relógio mudou de cor nos segundos finais e EMPATE confirmou 200 de vida e zero abates nos três carros. Após o placar, W iniciou a contagem e N devolveu a espera. Shift+H deu T11 L OK com 49,0 studs em 2,2 s e um impacto. X deu T10 OK com recuo de 0,1 e dano 10/10. F deu T13 OK AUTO 164. Y deu T15 OK com 17 ms, um efeito de eliminação e nenhum restante. M e T deram T01 OK com deriva 0,00 e avanço de 180,4 studs. R e U deram T02 OK com X 17,6 e Z 91,6. Faltam a avaliação ao volante com W mantido e o bloqueio manual em canto na bateria final. A suíte e os dois builds passaram. Próximo passo P3-03. Referência Git por P3-02.

### 2026-12-26 · P3-03 · D31 · Duelo em sala única

A pista é compartilhada. Duas simulações solo simultâneas duplicariam os bots e divergiriam no dano. Em roblox/src/server, ArenaRoom seleciona os dois primeiros pilotos, liga observadores e refaz a largada. Duel usa os contatos de Battle para aplicar dano, pressão e capotamento. Vehicle identifica os carros por cor. Driver e shared/MatchRules mantêm a propriedade no servidor no duelo, recusam ações de espectadores, dados inválidos, reinício e sessões antigas. Após 0,35 s sem comando válido, cortam a aceleração e freiam. R permite desvirar. Startup, PanelView, CombatHud e RoundView exibem o estado replicado.

T06 no Studio com servidor e dois clientes locais. O roteiro controlado registrou T06 OK, entrada atrasada, comando inválido, frontal com 190/190 nos dois painéis e empurrão de 48 studs. Com 1 de vida programado por piloto, a frontal real deu empate e um abate para cada um. Após a revanche, fechar o azul deu vitória laranja e retorno aos três carros. O teste de entrada controlada atrasa o registro do piloto. Para manter o jogo normal livre dessa instrumentação, roblox/build.ps1 confere que StudioDuel só está em Arena-T06. roblox/tests/multiplayer.test.luau cobre as regras.

Na Arena padrão, iniciamos F7 com um jogador e adicionamos outro pelo botão do Studio durante a disputa. O espectador viu vidas 96/0/97 a 1 min 55 s, seguiu o vermelho com S e viu a vitória laranja com 10 de vida e um abate. A próxima largada trouxe dois pilotos com 200. A saída do laranja após iniciar concedeu vitória ao azul e restaurou o solo com dois bots. O vencedor podia ficar em segundo no placar por desistência. Reproduzido em roblox/tests/round.test.luau e corrigido em shared/Round e client/RoundView com indicação SAIU. A repetição confirmou a volta ao solo. A ordem final foi conferida pelo teste automatizado. T14 com E repetiu três níveis à esquerda e um à direita, vidas 164/140.

Os testes do iniciador, as 15 suítes Luau e os três builds passaram. Em F5 após o duelo, X mostrou T10 OK, ré 0,0 e 190/190/200. Testes locais sem publicação. Fechadas as janelas temporárias, uma Arena em Teste, Rojo na porta 34872. Antes de P4-01, rever o piso plano de Rollover e os limites de Pressure para a rampa. Referência Git por P3-03.

### 2026-12-26 · P4-01 · D32 · Pátio 07

Quatro acessos físicos de 24 studs sobem 5,25 até o platô. Depot cria o cenário industrial. Track mantém a pista plana para M e Raycer. Este último não mapeava Pressure e agora usa Yard compartilhado. Simulate inclina o chassi e suspende tração em voo. Rollover calcula o apoio no piso local. Battle usa esse apoio ao empurrar. Startup estabiliza o horizonte e FadeWalls trata a pintura do muro.

As 16 suítes e os três builds passaram. No Studio, G em CombatProbe e TrialInput deu T02 OK, pico 7,2, 12°, erro máximo exibido 0,00 e parada em Z −104. Shift+G mostrou capotamento sobre a plataforma com 164/190/200 e queda de 6. A sessão foi interrompida antes de confirmar o retorno. O Windows registrou reinício inesperado sem causa determinada. Repetir Shift+G, V e M no próximo teste. Referência Git por P4-01.

### 2026-12-26 · P4-01 · D33 · Rotas externas

Quatro ilhas de concreto separam o corredor central das laterais. Quatro caixas de madeira abrem caminho com aproximação normal de pelo menos 22 studs/s. Obstacles projeta o chassi e calcula desvios para os bots. Roadblocks resolve a quebra uma vez na sala e restaura em Battle.reset e Duel.new. R não reconstrói as caixas. Pressure reconhece a face pressionada da ilha e Rollover mantém a área de retorno livre. CrashView usa nove lascas locais e FadeWalls inclui as travessas. O último impacto controlado de StudioDuel mudou de Z ±30 para 121 e 61 para preservar a separação de 60 sobre piso plano.

As 17 suítes, incluindo obstacles.test.luau e walls.test.luau, e os três builds passaram. Conferidos aproximação, raspão, saída, limiar, quina diagonal, desvio, pressão e recuperação em geometria isolada. Novo reinício inesperado registrado às 19h16. Causa não confirmada. Ensaios B e Shift+B pendentes no Studio. Próximo passo T07. Referência Git por P4-01.

### 2026-12-26 · P4-01 · D34 · Recursos da rodada

Mantidos os limites do plano. O centro é mais disputado, com nitro a cada 12 s. Cada lateral oferece um escudo a cada 15 s. Carga inicial vazia, máxima de 132 e aceleração de 85 studs/s² para que o ganho seja perceptível em 2 s. Shift dispara uma vez, inclusive parado. Espaço, ré, reposicionamento ou capotamento encerram o impulso. O servidor só aceita o pedido na fase ativa da sessão correta. Drive e Simulate aplicam a aceleração com apoio. Battle e Duel compartilham SupplyRound. O bot usa a carga em reta quando o alvo está distante. ArenaRoom encerra o estado ao trocar a formação.

Supplies centraliza a absorção depois da resistência permanente em Combat, Pressure e Rollover. A blindagem não impede a resposta física, não recupera vida e limita desgaste ao dano pago. SupplyView apresenta itens, rastro, realce e indicadores do carro observado. Startup preserva os atalhos Shift na largada. SupplyProbe dirige o ensaio T07 em solo.

As 18 suítes, o iniciador e os três builds passaram. supplies.test.luau cobre distância, empate, espera, reentrada, vida baixa, renovação, absorção de três fontes, estado inválido, limpeza e controle de 30 a 120 Hz. A medição no Studio tem roteiro próprio em docs/TESTES.md. Próximo passo T07 no Studio, depois repetir os ensaios de piso e obstáculos. Referência Git por P4-01.

### 2026-12-26 · P4-01 · D35 · Validação solo e leitura da proteção

Rojo voltou a conectar em 34872. Uma janela do Studio, apenas F5. T e Shift deram T07 OK com pico 132, uma carga em disputa, escudo absorvendo 5 na traseira, 200/191/200 de vida, renovação para 20 e expiração em 10 s. B deu 3/4 em Z 7,0. N e Shift+B deram 4/4 em Z 76,5, sem dano. Shift+G confirmou T13 OK AUTO 164 no alto. V deu T12 OK com 16 de pressão. No treino M, U deu curva X 17,8 e Z 92,5. R e G deram derrapagem de 30,9 para 0,6. T deu T01 OK, deriva 0,00 e avanço 186,0. M e G retornaram às rampas com pico 7,2, inclinação 12°, erro 0,00 e parada em Z −110.

A silhueta do chassi transparente não aparecia com Highlight. O texto de absorção exibia “−0”, reproduzido em supplies.test.luau antes da correção. SupplyEffects passou a usar oito feixes sem colisão. SupplyView usa dois rastros azuis e oculta o contador próximo do carro. Combat.lossText também compõe as mensagens de pressão e queda em Battle. T07 repetido até a segunda coleta mostrou o contorno verde nos para-choques e lados, BLINDAGEM −5 e vida 200. N durante a proteção removeu a faixa e recolocou os três itens. Enter iniciou combate normal, os dois bots passaram pelas ilhas e houve dano nos três e pressão no azul. 18 suítes e três builds passaram. Próximo passo, testar pressão interna e coleta fora da demonstração. Referência Git por P4-01.

### 2026-12-26 · P4-01 · D36 · Pressão interna e recursos no duelo

Shift+P ativou a câmera livre do Studio e ocultou o painel. A câmera foi restaurada. ProbeKey mapeia Shift+Q para o ensaio da ilha e preserva Q e P. CombatProbe repete a sequência do muro no obstáculo interno. Em F5 houve T12 OK, 16 de pressão, azul com 184 e fim do dano na ré.

Em Arena-T06, StudioDuel comanda os dois clientes pelos eixos da partida. Observer lê carros, painéis, caixas e os rastros identificados em SupplyView. A primeira tentativa ganhou os escudos, mas falhou na contagem das caixas. A frenagem começava só ao chegar ao item. Em obstacles.test.luau bastaram 80 ms de atraso para o ensaio anterior atingir a segunda fileira. A nova aproximação parte de Z 78 e manda frear em Z 20. A regressão cobre 30, 60 e 120 Hz e atrasos de 0 a 200 ms. A física dos jogadores foi mantida.

F7 repetido com dois clientes locais deu T06 OK e T07 Blue. Na subida desde a largada, um nitro e vida 190/190. Empurrão de 47 studs. Após alinhar os carros nas laterais, cada um quebrou uma caixa e coletou 20 de blindagem em movimento. Ambos os clientes confirmaram duas caixas intactas, duas faixas verdes, rastros apenas no dono da carga e limpeza no freio e na expiração. Empate 1/1, quatro caixas na revanche, vitória laranja por saída e retorno aos três carros. O teste automatizou os comandos. A avaliação livre com teclado em Shift+V faz parte da volta do piloto em P4-04. Não houve teste pela internet.

Passaram o iniciador, as 18 suítes e os três builds. Sessão de rede encerrada, um editor em Teste e Rojo local em 34872. Próximo passo P4-02, poeira e leitura da vida baixa. Referência Git por P4-01.

### 2026-12-26 · P4-02 · D37 · Derrapagem e vida baixa

O efeito anterior marcava apenas os pneus do jogador no plano. SkidMarks agora acompanha cada ArenaCar localmente, sem transmitir partículas. Cada pneu traseiro projeta as extremidades da marca no piso de Yard. A emissão depende do deslizamento lateral, com teto de 32 partículas/s por pneu e duração de até 0,58 s. Um pneu sem apoio, a recuperação da aderência e o capotamento cortam a emissão. A troca de sessão limpa os efeitos. Feedback e CombatHud usam o mesmo limite da fumaça, 30% de vida. O aviso já existente ganhou os pontos restantes e sai ao assistir ou ver o resultado.

O iniciador, 19 suítes e três builds passaram. Em F5, M e G deram DRIFT + PÓ / OK, pico lateral 31,8, recuperação 0,7 e parada. O ensaio em Startup agora também exige os dois emissores e marcas em atividade e desligamento após recuperar a aderência. R e B deram IMPACTO OK a 96 com vidas 190/170. Voltando ao pátio, Shift+E mostrou VIDA CRÍTICA / 1 HP, que sumiu na eliminação ao seguir o azul. N e Y deram T15 OK, 1 explosão, 0 efeitos pendentes, 17 ms médios, pico de áudio 637 e vidas 190/0/200. O pico mede sinal interno. Próximo passo, repetir Y e conferir efeitos nos dois clientes do diagnóstico. Referência Git por P4-02.

### 2026-12-26 · P4-02 · D38 · Efeitos em dois clientes

Ampliei o diagnóstico isolado StudioDuel após T07. Observer mede os efeitos locais em cada cliente. Effects exige amassados centrais e faíscas na frontal, marcas e poeira nas quatro rodas traseiras do par, reprodução do atrito no próprio carro e interrupção da emissão ao parar. O ensaio aplica velocidade lateral no servidor para provocar o deslizamento. A sequência com 60/61 e depois 1/1 de vida distingue fumaça nos carros do alerta pessoal. A leitura do placar espera 2,2 s para medir os sons até o fim das duas explosões. duelfx.test.luau reprova amostras com objetos a mais ou a menos, alerta incorreto e áudio sem sinal.

No Studio F7, Arena-T06 passou com T07 Blue, 190/190, empurrão de 49 studs e picos T08 + T15 de 635/634. Cada cliente registrou duas explosões com áudio carregado. Empate 1/1, revanche sem resíduos, saída do azul e retorno aos três carros. Ainda no cliente laranja, em modo solo, cinco execuções de Y com N entre elas deram T15 OK, uma explosão por vez, zero efeitos pendentes, 17 ms médios por quadro e picos 638, 637, 637, 637 e 637. São ensaios de eliminação, não as cinco partidas de P4-04.

O iniciador, 20 suítes e três builds passaram. Janelas temporárias encerradas e modo Teste restaurado. A sessão principal em uso pelo jogador foi preservada. A audição da mixagem no PC continua aberta com roteiro em T15. Próxima implementação P4-03, garagem com cores e estatísticas da sessão. Referência Git por P4-02.

### 2026-12-26 · P4-05 e P4-06 · D39 · Prioridade do lobby

O jogador pediu uma área social a pé e formação de partidas antes de concluir a personalização. PLANO.md e docs/LOBBY.md definem a praça, o circuito externo e o alcance por servidor. A arquitetura mantém a arena física já validada, sem duplicar simulações nem depender de teleporte durante o desenvolvimento. T16 e T17 em docs/TESTES.md orientam o trabalho. A pesquisa e os links foram registrados. Ainda sem alteração jogável nesta decisão. Próximo passo, implementar a seleção voluntária e a praça. Referência Git por P4-05.

### 2026-12-26 · P4-05 e P4-06 · D40 · Regras do cais

Lineup ordena os grupos pela hora em que ficam completos. Cada oferta tem um número próprio para uma resposta antiga não dar consentimento a outro convite. Harbor separa os limites da praça e do circuito e define três largadas. As suítes lineup.test e harbor.test cobrem 100 inscrições com desistências, expiração em 30 s, recusa, autorização, distância e freio por ausência de comando. Essa camada é isolada. A integração com o Studio vem a seguir. Referência Git por P4-06.

### 2026-12-26 · P4-05 e P4-06 · D41 · Do cais ao combate

A entrada da Arena padrão passa por Club e ClubView. O jogador começa a pé no Promenade, pode aguardar um duelo enquanto conversa e usa MotorPool para testar o chassi arcade fora da praça. O servidor reserva três boxes, decide quem entra na única ArenaRoom e reaproveita o carro pessoal. Driver mantém a autoridade da pista e o diagnóstico Arena-T06 continua separado. Na Arena padrão, o retorno após o placar passa a ser ao cais. O seletor nativo de convites só abre sob comando do jogador fora do Studio e com verificação de disponibilidade. O identificador de chegada serve de aviso ao anfitrião. O aceite local ainda é necessário.

No primeiro F5, falhas HTTP 403 ao carregar malhas e animações deixaram o avatar invisível. Pilot, Stride e PilotMotion passaram a construir e animar um piloto próprio sem baixar a aparência da conta. A primeira versão da oficina perdeu as peças soldadas dos carros ao deslocar o chassi já montado. Vehicle agora monta cada exposição na posição final. Repeti a cena e confirmei os três carros com rodas e teto, a porta em movimento e a volta da câmera ao sair. MotorPool verifica no Studio as oito peças das rodas e o colisor do teto.

T16 em F5 na Arena sincronizada mostrou caminhada e pose sentada com 6, fila em 1 com 2 e retorno a zero ao sair da fila. O piloto sentado entrou em Solo e voltou com Backspace. Em 4, T mostrou T16 OK com 75,9 studs. E devolveu à oficina. Em 1 e Shift+Y, vitória com 174 de vida e dois abates, placar e retorno automático ao cais. Toques curtos de Espaço não levantaram o piloto de forma confiável. O controle da tela foi interrompido por Esc antes de repetir a curva e abrir F7. Faltam esses passos e o teste do convite entre clientes conforme o [roteiro](TESTES.md). Sem publicação ou convite externo. Referência Git por P4-05.

### 2026-12-26 · P4-05 · D42 · Levantar no café

O toque curto de Espaço não tirou o piloto da cadeira em duas tentativas no Studio. ClubView agora substitui Café por Levantar enquanto há assento. Club aceita 6, o botão ou o atalho Espaço, valida o ocupante, solta a junta e coloca o piloto atrás do encosto sem alterar a fila. Harbor calcula a saída e harbor.test cobre as quatro orientações das seis mesas e o limite do passeio. A rotina não lê uma posição enviada pelo jogador.

O iniciador, as 23 suítes e os três builds passaram em D41 e D42. Conferidos 141 links locais, 34 IDs do quadro, T00 a T17 e a árvore de legacy. A validação visual de D41 foi interrompida pelo Esc. Retomar com F5, 2, 6, aguardar o assento, usar Levantar, conferir a fila e cancelar. Depois testar 4, curva e E e executar T17 com dois clientes conforme [Testes](TESTES.md). Referência Git por P4-05.

### 2026-12-26 · P5-01 · D43 · Cidade e garagem pessoal

O jogador quer circular por ruas, ter vários carros, retirar um em uma vaga livre e encontrar café, cinema e prédios separados de partida. Pediu opinião sobre a experiência e o potencial de negócio. A [proposta](CIDADE.md) distingue essa direção de escolhas a testar, como nove quadras, 24 vagas, uma unidade urbana por dono, dois caminhos até o cinema e confirmação da dupla antes de sair da rua. Começar por uma região com destinos próximos permite observar encontros mesmo em servidores pouco povoados. Preservar os atalhos reduz o risco de atrasar o combate.

Conferi Harbor, MotorPool, Vehicle, Club, Lineup e Startup. Hoje os limites físicos, os três pontos fixos de retirada, a devolução no box e a exigência de estar a pé para entrar na partida precisam mudar em conjunto. A reserva de vaga e a consulta de ocupação física tratam falhas diferentes. PLANO.md e docs/LOBBY.md apontam para o estudo. O quadro separa P5-01 do desenvolvimento futuro. T18 a T21 em docs/TESTES.md descrevem verificações futuras, sem resultados de audiência ou receita.

Sem alteração em Luau ou na experiência publicada. O teste do iniciador, 23 suítes Luau e três builds da versão atual passaram. Conferidos os vínculos locais, IDs, roteiro T00 a T21 e integridade de legacy. O próximo passo no piloto atual continua sendo levantar do café com 6 na fila, testar a curva e depois executar F7 em dois clientes. Para começar a cidade, P5-02 usa T18 como primeiro critério de aceite. Referência Git por P5-01.

### 2026-12-26 · P5-06 · D44 · Circulação livre no Cais 07

O jogador corrigiu a proposta de D43. O carro pode sair das ruas e atravessar todo o espaço aberto. A revisão de docs/CIDADE.md e do plano antecipa só a circulação do bairro. Continuam os três boxes e a devolução à oficina. A coleção, o cinema e o estacionamento maior continuam no planejamento.

Reproduzi a recusa em X −96 com o teste de Harbor. A regra de limite agora usa o mesmo contorno externo para carro e pedestre. Promenade remove a mureta e a divisória transparente, mantém um plano físico contínuo, sinaliza calçadas e faixas e abre as passagens entre prédios de 5 para 13 studs. Fachadas fechadas e objetos sólidos continuam físicos. Club, Pilot e MotorPool isolam o pedestre dos colisores do carro de passeio e restauram o grupo padrão ao devolver. Startup e FadeWalls cuidam da câmera no cais. ClubView usa U no Studio. QuayTrial e as suítes de cais, câmera e geometria conferem limites, distâncias, bloqueio e proteção.

Na Arena sincronizada, F5 e U a pé levaram o piloto da praça à faixa no asfalto. Em 4 e U, T19 OK com 226,9, 181,7 e 39,5 studs. T16 repetido em T com 74,9. Desloquei o eixo da travessia de Z 20 para 22 para testar a sobreposição com um pedestre real na chegada. Em F7 com dois clientes, T19 OK com 228,2, 182,6 e 39,5 studs. O piloto a pé permaneceu com a vida intacta e deslocamento máximo exibido de 0,00 stud. Depois entrou na fila, caminhou até o café e sentou. Levantar preservou a fila, mas o personagem ficou em pé na cadeira. Fechei a sessão local. Próximo passo, corrigir a saída de T16. Referência Git por P5-06.

### 2026-12-26 · P4-05 · D45 · Volta ao chão no café

Em F7 com dois clientes, reproduzi a falha de D44 e o primeiro ajuste também falhou. Reposicionar o piloto junto com a remoção da solda o deixava sobre a cadeira. Em roblox/src/server/Club.luau o servidor mantém o piloto imóvel por um instante, espera 0,09 s antes de reposicionar e solta após mais 0,08 s. Confere o personagem e o modo antes de cada ação para preservar a entrada em partida ou no carro. Harbor.standing em roblox/src/shared/Harbor.luau e roblox/tests/harbor.test.luau verificam altura e distância até o ponto de saída. O Studio mede a posição após 0,7 s sem outra ação.

No segundo ensaio com dois clientes, T16 OK pelo botão Levantar e pela tecla 6, em ambas as vezes com X 34,5, Y 3,0, Z 36,0 e fila 1. Backspace zerou a fila. U levou o piloto de volta à rua, passando pela praça. Fechei a sessão e restabeleci Teste na janela principal. As 24 suítes Luau, o iniciador e os três builds passaram. Conferidos links, IDs, T00 a T21 e integridade de legacy. Próximo passo em T16, validar a curva manual na praça com A e D antes de T17. Referência Git por P4-05.

### 2026-12-26 · P5-06 · D46 · Identificar a versão que abriu

O jogador relatou que o teste parecia abrir a versão anterior. Em docs/PC.md registrei os sinais que distinguem o Cais 07 com circulação livre, o combate e a proposta de nove quadras. Em docs/QUADRO.md incluí a referência no item da circulação. O desenho do bairro com cinema ainda não corresponde ao lugar gerado nesta revisão.

Conferi a janela única de Arena.rbxlx, o servidor local e o plugin com roblox/dev.ps1 -Check. O arquivo gerado inclui QuayTrial, Cruzar a praça e a medição T19. No F5 observei o piloto a pé no cais, as três fachadas e a faixa com a calçada livre. Deixei o jogador no controle. Esta verificação não repete o percurso de D44 nem comprova a curva manual de T16. Sem mudança em Luau. Vínculos locais, IDs, T00 a T21 e integridade de legacy conferidos. Retomar pelo quadro. Referência Git por P5-06.

### 2026-12-26 · P5-02 · D47 · Reserva de vagas

O jogador pediu a cidade da prévia no Roblox. Antecipamos a entrega de P5 sem dar por concluída a curva manual de P4-05. Em roblox/src/server/Parking.luau cada pedido tem identidade, dono, prazo e vaga. Separar a reserva curta da ocupação física permite reutilizar a vaga assim que o carro sai, mantendo a proteção entre escolha e colocação. Em docs/CIDADE.md consta o caminho do módulo.

Em roblox/tests/parking.test.luau simulei disputa da última vaga, dono incorreto, obstrução após a reserva, expiração, repetição, falha de montagem e resposta atrasada. Iniciador, 25 suítes, compilação e três builds passaram. O módulo ainda não altera a partida. Integrar consulta física, coleção e nova planta e conferir T18 no Studio. Referência Git por P5-02.

### 2026-12-26 · P5-02 e P5-03 · D48 · Cidade de nove quadras jogável

O jogador pediu para jogar no bairro da prévia. Mantive Arena.rbxlx como única entrada padrão, com 720 × 672 studs de área compartilhada e os mesmos atalhos da arena. Harbor descreve a planta e as vagas, Promenade constrói a cidade e CityMap acompanha o piloto. Os três prédios de partida chamam as ações existentes. Club e ClubView integram café, mapa e garagem. Cine 07 exibe um painel de rodadas. A proposta, o plano, o guia do cais, o README e o guia do PC agora distinguem o piloto dos passos futuros.

Os modelos Brasa GT e Maré SUV usam o mesmo chassi com carrocerias diferentes. Parking e MotorPool verificam obstrução na retirada e em R. A porta abre no próprio carro, inclusive na rua. Para facilitar a avaliação, 4 retorna ao veículo e G permite guardar de qualquer ponto a pé. A seleção dura a sessão. O novo traçado substitui o beco de D44 pela avenida leste em U, preservando as distâncias exigidas. CityTour usa a simulação do carro para chegar ao cinema. Atualizei harbor.test, quay.test, tour.test e T16 a T19 para abranger a nova geometria.

F5 exibiu o portal e o mapa. Corrigi a inicialização da velocidade de U e o cálculo de distância do mapa após falhas no Studio. T19 OK em U com 228,0, 181,3 e 39,5 studs. P e o botão da orla terminaram em OK no Cine 07. E deixou o SUV estacionado e 4 voltou a ele. O atalho 1 abriu a largada com dois bots. Troquei a tecla O por L após O não responder. O café exigiu duas ações na primeira tentativa. Separei a aproximação e o início da caminhada.

Em F7, a verificação física da última vaga, pedestre, saída parcial, lotação e portas passou antes de entrar. O primeiro jogador ocupou A12. U registrou 229,5, 182,8 e 39,5 com PÉ 0,00 e vida preservada. R voltou ao estacionamento. O outro jogador recebeu B12 e viu o primeiro carro. L concluiu ORLA OK. E, 6 e 6 mostraram o piloto sentado com um toque e depois em pé em Y 3,0, mantendo o carro no cinema. G, G e 4 trocaram o Brasa pelo Maré em B12. T registrou 76,4 studs. Encerrei F7 e voltei a Teste com uma única janela. No novo F5, marcar Cine 07 mostrou 284 studs desde a chegada. Próximo passo, completar os pontos de T18 e T19 indicados no quadro. Referência Git por P5-03.

A verificação final de D48 incluiu o iniciador, 26 suítes Luau, compilação e os três builds. Conferi a presença de CityMap, CityTour, ParkingChecked e dos dois modelos no Arena.rbxlx gerado, além dos vínculos, IDs, sessões históricas e integridade de legacy.

### 2026-12-26 · P5-02 · D49 · Última vaga, montagem e desconexão

Em MotorPool, a reserva terminava assim que o chassi ocupava a vaga. Forcei a interrupção da criação do comando de entrada depois de montar o SUV. O Studio acusou “carro órfão após falha”. Agora o servidor desmonta os acessórios, desativa os colisores e devolve o chassi ao local de espera. A escolha do modelo só muda quando a montagem termina. Mantive a consulta física e a colocação sem espera. A regressão em checkLayout confirmou a nova tentativa na mesma vaga e R com lotação, combinando as verificações de D47 e D48.

ClubView e Club oferecem J a pé somente no Studio. Em F7, dois pedidos confirmados em clientes diferentes passam por MotorPool.enter na mesma atualização, com 23 volumes temporários. O servidor registrou Player2 embarcado na única A12 e Player1 a pé. Vi o Brasa parado e o aviso de lotação no cliente do Maré. Fechei o cliente do Brasa, aguardei um piloto no cais e 4 entregou o Maré SUV na A12 sem sobreposição. O ensaio usa duas instâncias locais. A medição de capacidade fica em E-01.

Atualizei AGENTS, o mapa, o quadro e T18. O iniciador, as 26 suítes, a compilação, os três builds, os links locais, os IDs, o histórico e legacy passaram na revisão. Próximo passo em T19, repetir a avenida bloqueada com T e E no primeiro cliente e L no segundo. Referência Git por P5-02.

### 2026-12-26 · P5-03 · D50 · Passeio com a avenida bloqueada

Em F7, T percorreu 75,5 studs. E deixou o primeiro piloto ao lado do carro. O passeio L do segundo bateu no carro parado, continuou acelerando e terminou em FALHA aos 36 s. MotorPool agora consulta o espaço à frente do para-choque nos passeios. CityTour considera a distância de frenagem e dá três segundos para a passagem liberar. Se a via continuar ocupada, interrompe o passeio com o carro parado. O motorista pode assumir a qualquer momento. A consulta só considera carros urbanos. Direção livre, travessia a pé e combate seguem iguais. A primeira reta da orla agora permite atingir 96 studs/s para a medição de T19.

Na repetição, o primeiro piloto permaneceu em pé. O segundo freou com espaço visível, mostrou AGUARDANDO VIA e depois VIA OCUPADA. Após G no primeiro e novo L no segundo, o painel confirmou ORLA OK no Cine 07. A retomada antes do limite ficou coberta pela simulação. tour.test verifica as duas rotas, as paradas a três distâncias e a velocidade da reta em 30, 60 e 120 Hz. Atualizei o mapa, AGENTS, PC, T19 e quadro. Próximo passo, medir quadro, memória e continuidade do piso durante os passeios. Referência Git por P5-03.

### 2026-12-26 · P5-03 · D51 · Medição local dos passeios

MotorPool identifica cada viagem separadamente e limpa a identificação ao cancelar, reposicionar, descer ou terminar. Startup conecta CityMetrics apenas no Studio da Arena padrão. O cliente registra duração e intervalos entre quadros, pico de velocidade, trocas de câmera e ausência de asfalto sob o centro do chassi. A memória e a contagem de instâncias são lidas só nas extremidades da amostra. As leituras ficam na Saída local. A suíte citymetrics.test cobre percentil, quadro lento, mudança de câmera, ausência de piso, amostras inválidas e dados de memória indisponíveis.

Em F5 no Brasa GT, quatro viagens consecutivas registraram 60,0 FPS em média cada, zero quadros sem piso e p95 entre 17,6 e 17,8 ms. A orla durou 17,18 e 17,80 s e a praça 22,53 e 22,95 s. O uso total de memória aumentou 28,6, 29,1, 25,8 e 16,4 MB durante essas viagens. Em outras duas saídas pela reta, toques de A e D interromperam L em movimento com pico de 96,1 studs/s e deslocamento para lados opostos. Uma volta completa no teclado segue como teste separado.

Reiniciei o teste para também medir a memória do Luau e a quantidade de instâncias. Confirmei os dois destinos no painel. Todos os trechos seguintes tiveram 60,0 FPS e zero quadros sem piso.

| Trecho | Tempo | p95 / pior quadro | Memória total em MB | Luau em MB | Instâncias |
|---|---|---|---|---|---|
| Embarque | 1,38 s | 17,8 / 18,7 ms | 2924,7 → 2925,4 | 2,7 → 2,8 | 67153 → 67183 |
| Orla, duas trocas de câmera, 96,0 studs/s | 17,28 s | 17,7 / 18,6 ms | 2925,6 → 2930,1 | 2,3 → 2,6 | 67183 → 67183 |
| Praça, 64,9 studs/s | 22,25 s | 17,7 / 18,8 ms | 2930,1 → 2959,7 | 2,9 → 2,4 | 67183 → 67180 |
| Desembarque após cerca de 26 s parado | 1,42 s | 18,3 / 19,3 ms | 2976,5 → 2977,1 | 3,1 → 3,2 | 67182 → 67209 |

O total subiu inclusive em repouso. A amostra curta não permite atribuir a variação a uma causa nem estimar capacidade. Repetir com T09. Atualizei o mapa, T19, AGENTS e o quadro. Conferidos o inicializador, as 27 suítes, compilação, três builds, links, IDs, sessões e legacy. Próximo passo, aproximar o carro de uma mesa ocupada na varanda. Referência Git por P5-03.

### 2026-12-26 · P5-03 e P4-05 · D52 · Saída do café com um carro junto ao encosto

Em F7, com o primeiro piloto na chegada, U confirmou T19 com 228,2, 184,7 e 39,5 studs e PÉ 0,00. Adicionei ao mesmo atalho no Studio uma aproximação da varanda em QuayTrial, Club e MotorPool. Com o piloto na mesa, o carro percorreu 52,9 studs e parou junto ao encosto. O piloto permaneceu sentado na mesma cadeira com a vida intacta e deslocamento de 0,00. Ao levantar com 6, apareceu dentro do capô, embora T16 indicasse OK em X -156,5, Y 3,0 e Z 163,0. O diagnóstico verificava a posição e a altura sem medir o espaço ocupado pelo carro.

Harbor.stand procura a saída atrás da cadeira e, se necessário, nas laterais a 6,5 e 10 studs. Club consulta um volume de 4,6 × 5,6 × 4,6 studs antes de soltar o piloto e de novo ao reposicionar, ignorando apenas o próprio personagem. Quando falta espaço, avisa o jogador. T16 agora exige o entorno livre. Em harbor.test, simulei os dois lados livres separadamente e todas as saídas ocupadas nas quatro orientações. Em quay.test, medi as aproximações de ambos os lados da varanda nas três fileiras a 30, 60 e 120 Hz.

Na repetição com dois clientes, T19 registrou VARANDA 52,9 e Δ 0,00. O primeiro piloto levantou pela lateral, fora do carro, com T16 OK em X -156,5, Y 3,0 e Z 156,5. Encerrei os clientes e restaurei o modo Teste. Em F5, com o espaço livre, usei 6, 2 e o botão Levantar. T16 confirmou a posição original em Z 163,0 e FILA 1 permaneceu visível.

Atualizei AGENTS, mapa de arquivos, quadro, guia do PC e T16/T19. Conferi o iniciador, 27 suítes, compilação, três builds, links, IDs, histórico e legacy. Próximo passo em T16 e T19, retirar o carro com 4 e dar uma volta manual sustentando as curvas com A e D, passando pela praça e voltando ao estacionamento. Referência Git por P5-03.

### 2026-12-27 · P4-06 e P5-04 · D53 · Confirmação da dupla na cidade

Antecipei a integração a pedido do responsável, mantendo a volta manual de P5-03 no quadro. O primeiro teste de ready.test falhou ao exigir que a dupla aguardasse. D53 atualiza D40 e D41. Lineup reserva a dupla quando a pista fica livre. Escolhi 20 s para responder, além dos 30 s do convite. O prazo vem do servidor. Cada proposta tem uma identidade própria para rejeitar respostas antigas. Uma recusa conserva a posição pública do outro piloto. Ao expirar, só fica na fila pública quem confirmou. Uma dupla privada nunca recebe substituto. O solo continua disponível se houver apenas um piloto procurando rival.

Club trata fila e sala separadamente do deslocamento. Somente depois das confirmações e do fim das animações de porta o servidor entrega a dupla à arena. ClubView mantém a direção e mostra rival, posição, prazo e resposta. Ajustei lineup.test para exigir duas confirmações em cada dupla, mantendo as verificações de ordem com cem participantes. ready.test cobre desistências, identidade, prazo, espera pela porta e isolamento de sala.

Em F7 com dois clientes, 2, U e Backspace permitiram caminhar até a faixa e voltar à fila zero. Com G, 2 e 4, o Maré SUV saiu em A12 na posição 1. Em L vi a oferta na orla, confirmei dirigindo e recusei no outro cliente. O SUV chegou a ORLA OK no cinema e continuou em primeiro. Repeti confirmando só o segundo. Após 20 s ele virou o primeiro e o carro do piloto sem resposta permaneceu no cinema. Com novo 2 e dois F, contagem a 200/200, laranja e azul nas telas certas. M e N não trocaram o duelo. O azul saiu por Backspace e voltou com Maré selecionado. O laranja viu vitória por saída e voltou ao cais.

Em 3, testei recusa, expiração de 30 s e novo convite para o motorista. Ele aceitou e confirmou pelo botão. O anfitrião confirmou na mesa com F. A dupla iniciou a contagem. Após a saída do laranja, 1 aguardou o placar e abriu o solo com os bots. Com a disputa em curso, 5 mostrou a vida e a câmera do laranja, S seguiu o vermelho e Backspace devolveu o espectador à cidade com o treino ainda em curso. T17 passou. O toque curto em W não comprovou a batida de T06. O diagnóstico T06 isolado ficou fora dessa sessão. Encerrei os clientes temporários.

Conferidos inicializador, 28 suítes, compilação e três builds, vínculos, IDs, histórico e legacy. Atualizei o plano, README, guias, mapa de arquivos, testes, quadro e AGENTS. Próximo passo em T20, chegar ao prédio pelo mapa e verificar o mesmo fluxo no terminal com outro piloto ao volante. Referência Git por P5-04.

### 2026-12-27 · P5-04 · D54 · Do mapa aos terminais

Harbor e CityMap apontam para a entrada de cada quadra em vez do centro do quarteirão. Mantive a marcação para dirigir e acrescentei uma visita opcional a pé para quem quer chegar rápido. O cliente só escolhe o destino. Club valida o estado e procura espaço entre 15 pontos próximos, com a mesma consulta usada ao levantar do café. Em Promenade, E aciona os três terminais, o balcão do café e a bilheteria. Vagas ganhou uma retirada no poste da fileira A. ClubView ajusta a câmera na chegada. A suíte venues.test verifica as nove entradas, bloqueios, alcance e oito direções.

Em F7, o Studio passou na consulta física dos nove pontos. Marquei Duelo a 307 studs, visitei a entrada, usei E e recebi a posição 1. No outro cliente, 4, P e 2 abriram a confirmação em movimento. Dois F iniciaram a contagem. Fechei a janela laranja. O azul viu AZUL VENCEU, LARANJA / SAIU e voltou sozinho à praça. No café, E no balcão deixou o piloto sentado na varanda. Vi sobreposição da placa com os avisos de chegada. Passei as instruções para o mapa e afastei a lista de convites do centro.

Em novo F7, E no Clube abriu a lista à direita. O convidado aceitou e confirmou sozinho. Visitou a mesma entrada e apareceu ao lado do anfitrião, com a reserva mantida até terminar o prazo. O painel mostrou confirmação expirada, fila zero e arena livre. Em Solo, E abriu a largada com bots. Durante a partida o outro cliente visitou o Cine 07 e E abriu o espectador aos 02:47 com vidas 147, 160 e 178. Na entrada, parte do texto do cinema ficou fora do enquadramento. A contagem antiga usa o tamanho do grupo da arena, incluindo quem assiste. Próximo passo, revisar o telão e as informações das fachadas em T20.

Atualizei README, cidade, PC, testes, mapa de arquivos, quadro e AGENTS. Conferi inicializador, 29 suítes, compilação, três builds, links, IDs, histórico e legacy. Referência Git por P5-04.

### 2026-12-27 · P5-04 e P4-06 · D55 · Fachadas, bilheteria e retirada

Na primeira leitura em F7, o comando E cobriu o resultado do Cine 07. Centralizei a visita em Harbor e a bilheteria em Promenade e deixei a ação sobre o balcão. Marquee usa os dados da rodada e separa os espectadores pelo slot zero. Club atualiza as fachadas de Solo, Duelo e Amigos e confere os comandos de sete destinos no Studio. A garagem exigia segurar E quando os outros terminais respondiam ao toque. Uniformizei a interação, preservando as verificações de distância, dono e vaga. Ampliei venues.test e incluí marquee.test.

Em F7, E no expositor retirou o Brasa em A12, E desceu e E voltou ao volante. Depois da devolução e troca, visitei Vagas a 28 studs e um toque retirou o Maré em A12. Abri o solo com 1 e W e adicionei um jogador durante a partida. A fachada indicava AO VIVO. No Cine 07, o visitante viu 02:39 e vidas 113, 138, 166 com 1 piloto e 0 espectadores legíveis. Em rodadas distintas testei E e 5 para assistir e A, D e S para trocar a câmera. O resultado da segunda rodada nos dois clientes foi vermelho com 66 HP e um abate, azul e laranja com zero de vida. Ambos voltaram à praça, o Maré permaneceu selecionado e 2 e F nas duas telas abriram a contagem a 200/200.

Duas falhas de T06 ficaram visíveis. Ao prensar o laranja no muro, o cenário externo cobriu a câmera dele e a de quem assistia. No duelo depois da eliminação, o laranja viu o grid vazio mesmo após o início, enquanto o azul viu o próprio carro. Encerrei os clientes. A próxima etapa é corrigir e repetir essa sequência, incluindo o contato em duelo. Conferi inicializador, 30 suítes, compilação e três builds, mapa de arquivos, links, IDs, histórico e legacy. Referência Git por P5-04.

### 2026-12-27 · P4-06 e P5-04 · D56 · Câmera no muro e carro invisível na volta

T06 reproduziu as duas falhas de D55. Troquei os lados depois de um solo com espectador. O ex-espectador via 71 peças no carro e o piloto eliminado via zero mesmo sendo azul, com o chassi em Z −120. CrashView descartava o registro de transparências ao remover ArenaCar, antes de Life voltar a 200. Feedback.restoreShell repõe o estado tanto na retirada da marca como na recuperação. Estendi round.test para a retirada seguida de novo observador, incluindo vidro translúcido, teto invisível e limpeza repetida.

A consulta de obstáculos não enxerga as peças decorativas externas do pátio. CameraArm encurta e eleva a câmera nos limites de Yard, preservando direção e distância em pista aberta. Startup aplica o mesmo cálculo aos espectadores. Não alterei a câmera da cidade nem a do Raycer. Testei os dois comprimentos, os portões, os lados, os cantos em 360 direções e a aproximação progressiva. Em F7 o laranja ficou visível contra o muro nas duas telas. A vista alta mostrou o céu sob o cenário. Depot ganhou um piso só visual e o ajuste final eleva a traseira na tela. Repeti com pressão e vi o carro inteiro acima do painel e o piso abaixo do muro tanto ao dirigir quanto ao assistir.

Na nova eliminação com espectador, saí por Backspace com zero de vida e ambos voltaram à praça. 4 mostrou o Brasa completo em A12. Entrei na fila ao volante e confirmei o duelo com F nos dois clientes. A inspeção temporária no Studio passou a mostrar 71 de 71 peças visíveis a até 6 studs do chassi nos dois lados, em Z 120 e −120. Removi a leitura temporária. Falta fazer a batida pela fila da Arena padrão. Conferidos inicializador, 31 suítes, compilação, três builds, documentos, histórico e legacy. Referência Git por P4-06.

### 2026-12-27 · P4-06 e P5-04 · D57 · Entrada conjunta e frontal após a fila

Em F7, E para descer e 4 para voltar mantiveram FILA #1. O Cine 07 passou de FALTA UM RIVAL para RESERVADO ao entrar o segundo. O primeiro ensaio de aceleração sincronizada produziu 196 de vida em ambos porque só o laranja acelerou. Duel.set ignorava o segundo carro ainda em Walk ao publicar as vidas. CombatHud exibia 200 como valor inicial mesmo sem receber os atributos. Club agora prepara ambos antes de ArenaRoom.joinPair montar o duelo de uma vez. Isso evita criar e destruir uma rodada solo com bots durante a entrada da dupla. No Studio, verifico a propriedade no servidor e as duas vidas nos dois carros antes de autorizar a contagem.

StudioFrontal, ClubView e Startup permitem repetir a frontal na Arena padrão em um único teclado. T em ambos agenda a aceleração dos clientes pelo relógio compartilhado. A entrada passa por DriveInput. O ensaio exige pilotos parados na largada, sessão atual e confirmação dos dois. Termina por tempo, dano ou comando manual. O teste studio-frontal cobre o prazo, cancelamento, recusa de espectador e sessão antiga, carros em movimento e frenagem. Mantive o diagnóstico separado.

Na nova fila pública a frontal foi central. As duas telas indicaram 190/200 para cada carro, frente −10 e nitro só no azul. Adicionei o terceiro jogador em plena rodada. Na bilheteria viu 01:55, 190 e 190, dois pilotos e zero espectadores. E abriu a transmissão, D seguiu o azul, W e T não moveram o carro. Desconectei o laranja. O terceiro viu AZUL VENCEU e LARANJA / SAIU. Voltaram os dois à praça com fila zero. O vencedor criou a sala, convidou o ex-espectador, ambos confirmaram e repetiram a frontal em 190 e 190 com nitro só no laranja.

Depois da sala, reservei o solo sem acelerar e pedi solo no outro cliente. O segundo ficou aguardando indefinidamente pelo código atual. Próximo passo em P4-06, liberar a reserva parada se houver outra partida pronta. Encerrei os clientes temporários. Conferidos inicializador, 32 suítes, compilação, três builds, documentos, histórico e legacy. Referência Git por P4-06.
