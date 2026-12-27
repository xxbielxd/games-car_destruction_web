# Guia de continuidade · Car Destruction Arena

O projeto ativo é um jogo Roblox em Luau. Este arquivo substitui o guia da versão web na raiz. O guia antigo em `legacy/` descreve apenas o protótipo arquivado.

## Ao iniciar qualquer conversa

1. Leia [padrões e preferências](docs/PADROES.md), [README](README.md), [quadro](docs/QUADRO.md) e a última sessão do [registro](docs/REGISTRO.md). Confira `git status --short --branch` e o diff, inclusive o índice. Preserve alterações locais.
2. Consulte a seção correspondente do [plano](PLANO.md), os [testes](docs/TESTES.md) e, se necessário, o [ambiente](docs/PC.md).
3. Siga o pedido atual. Ao receber apenas “continuar”, retome o ID em andamento ou a próxima tarefa indicada no quadro. Confira suas dependências e informe o resultado jogável esperado.
4. `legacy/` é somente consulta. Nunca editar, formatar, instalar dependências, executar builds ou migrar código ali. Não executar ferramentas recursivas que escrevam nessa pasta. Novos arquivos do jogo ficam em `roblox/`.

## Hardness · rotina de trabalho

- Mantenha um único quadro de tarefas. Identifique a tarefa ativa, o que falta e qualquer bloqueio. Não replique listas de status em outros arquivos.
- Toda funcionalidade exige novos testes. Em correções, reproduza a falha e inclua regressão. Execute os testes existentes do projeto ativo, ajuste os testes quando o comportamento aprovado mudar e registre o motivo. Não enfraqueça as verificações para obter aprovação.
- Para alterações jogáveis, valide no Studio conforme o roteiro. Build ou teste com simulação isolada não comprova movimento real. Se faltar acesso ou evidência, deixe o item aberto e indique o passo exato para validar.
- Antes de encerrar, mesmo em trabalho parcial, atualize o quadro e acrescente uma sessão ao registro com caminhos, resultados, pendências e próximo passo. Registre decisões com motivo e impacto. Atualize o mapa de arquivos e os documentos afetados. Atualize este guia ao implementar algo relevante, com ID e referência ao registro.
- Documentação exige checagem dos links locais, IDs, consistência e integridade do arquivo histórico. Não publique experiências nem faça compras para testar localmente.

- Faça um commit local por alteração coerente, com testes e documentação relacionados. Siga a seção Git dos padrões, confira o índice e o estado final e informe os hashes. Sempre faça push após cada commit e confirme a revisão no remoto. Não misture alterações de terceiros nem use push forçado.

## Marcos

- 2026-12-27 · P4-06 e P5-04 · D57 no [registro](docs/REGISTRO.md). Club prepara os dois pilotos antes de ArenaRoom.joinPair publicar o placar. No Studio em F7, 2 e F em ambos. Após a contagem, T nos dois pilotos testa a frontal em T06.

- 2026-12-27 · P4-06 · D56 no [registro](docs/REGISTRO.md). CrashView restaura a carroceria ao sair da arena. CameraArm usa os limites de Yard para manter piloto e espectador dentro do perímetro visual. Repetir T06 junto ao portão e aos contêineres.

- 2026-12-27 · P5-04 · D55 no [registro](docs/REGISTRO.md). E imediato nos sete destinos atendidos e no veículo. Marquee informa o estado das fachadas e do Cine 07. Repetir T20 e T06.

- 2026-12-27 · P5-04 · D54 no [registro](docs/REGISTRO.md). O mapa aponta para as entradas definidas em Harbor. A pé, marcar a quadra e usar Ir à entrada. E aciona o terminal. T20 exige duas chegadas ao mesmo local e preservação da fila.

- 2026-12-27 · P4-06 e P5-04 · D53 no [registro](docs/REGISTRO.md). Em F7 com dois clientes, 2 nos dois ou 3 e convite local aceito com F. Em seguida, ambos confirmam a largada com F em 20 s. T06, T17 e T20. Só liberar o carro urbano na admissão.

- 2026-12-26 · P5-03 e P4-05 · D52 no [registro](docs/REGISTRO.md). Em F7, 6 em um cliente e 4 e U no outro testam a varanda. Repetir 6 com o carro junto ao encosto. Conferir T16 com espaço livre, além de altura e posição.

- 2026-12-26 · P5-03 · D51 no [registro](docs/REGISTRO.md). CityMetrics mede 4, P, L e E no Studio. Em T19, verificar na Saída se houve quadros sem piso e conferir o resultado de cada rota na tela.

- 2026-12-26 · P5-03 · D50 no [registro](docs/REGISTRO.md). Em T19, a reta inicial de L chega à velocidade máxima. Para bloquear o passeio em F7, usar 4, T e E em um cliente e 4 e L no outro. A frenagem automática vale só para P e L.

- 2026-12-26 · P5-02 · D49 no [registro](docs/REGISTRO.md). T18 força falha de montagem e verifica a devolução da vaga. Em F7 usar J a pé nos dois clientes, fechar só o primeiro e retirar com 4 no segundo.

- 2026-12-26 · P5-02 e P5-03 · D48 no [registro](docs/REGISTRO.md). A Arena padrão abre a [cidade de nove quadras](docs/CIDADE.md). Em F5, G seleciona, 4 dirige, P e L demonstram os caminhos até o cinema. E desce e G guarda o carro. Preservar a reserva física em R. Repetir T16, T18 e T19.

- 2026-12-26 · P5-02 · D47 no [registro](docs/REGISTRO.md). Parking reserva por identidade de pedido. Revalidar o espaço antes de colocar o carro sem suspender a execução do servidor. Ver T18.

- 2026-12-26 · P4-05 · D45 no [registro](docs/REGISTRO.md). Separar a remoção da solda e o reposicionamento do piloto no café. Repetir T16 com 6 e Levantar na fila. Conferir a altura no Studio.

- 2026-12-26 · P5-06 · D44 no [registro](docs/REGISTRO.md). Calçadas e praça abertas. U no Studio mede T19. Preservar os grupos CaisPilot e CaisCar, o piso contínuo e o limite externo compartilhado. Repetir em F7 com um piloto parado na chegada.

- 2026-12-26 · P5-01 · D43 no [registro](docs/REGISTRO.md). Ler a [proposta de cidade](docs/CIDADE.md) antes de alterar garagem, circulação ou fila. T18 a T21 cobrem a expansão. D44 antecipa o trecho de circulação de T19.

- 2026-12-26 · P4-05 · D42 no [registro](docs/REGISTRO.md). 6 leva à mesa e também levanta. Ao alterar o café, conferir a saída nas quatro orientações em T16.

- 2026-12-26 · P4-05 e P4-06 · D41 no [registro](docs/REGISTRO.md). Arena padrão começa no [Cais 07](docs/LOBBY.md). F5 e 1 antes dos ensaios solo. Em F7 usar 2 nos dois clientes ou 3 e convite. Rever T16 e T17 ao mudar os fluxos. Arena-T06 e Raycer continuam isolados.

- 2026-12-26 · P4-05 e P4-06 · D40 no [registro](docs/REGISTRO.md). Lineup decide a próxima partida pronta. Harbor mantém as dimensões dos dois espaços.

- 2026-12-26 · P4-05 e P4-06 · D39 no [registro](docs/REGISTRO.md). Consultar [Cais 07](docs/LOBBY.md) e T16–T17 antes de mudar a entrada na arena.

- 2026-12-26 · P4-02 · D38 no [registro](docs/REGISTRO.md). O diagnóstico F7 verifica também T08 e T15 com dois ouvintes. Distinguir o sinal medido em PlaybackLoudness da escuta no PC.

- 2026-12-26 · P4-02 · D37 no [registro](docs/REGISTRO.md). SkidMarks usa o apoio dos pneus em Yard. G no treino M exige poeira. Shift+E no pátio permite conferir o aviso e a transição para espectador.

- 2026-12-26 · P4-01 · D36 no [registro](docs/REGISTRO.md). Shift+Q testa pressão na ilha e V no muro. O diagnóstico T06 também verifica as caixas e os itens de T07 nos dois clientes. Seguir o [roteiro](docs/TESTES.md) sem conectar o Rojo ao diagnóstico.

- 2026-12-26 · P4-01 · D35 no [registro](docs/REGISTRO.md). O chassi é transparente. Manter a faixa da blindagem em SupplyEffects e repetir T07 em alterações visuais.

- 2026-12-26 · P4-01 · D34 no [registro](docs/REGISTRO.md). SupplyRound controla coletas e timers. Usar T e Shift no pátio para T07 e consultar [testes](docs/TESTES.md). O treino M mantém T01.

- 2026-12-26 · P4-01 · D33 no [registro](docs/REGISTRO.md). B e Shift+B testam caixa e ilha no pátio. Conferir Obstacles, Roadblocks, Pressure e Rollover se mudar o traçado.

- 2026-12-26 · P4-01 · D32 no [registro](docs/REGISTRO.md). Yard define altura e limites. G atravessa o pátio, Shift+G testa o teto no alto. Repetir T02, T12 e T13 ao mudar o piso.

- 2026-12-26 · P0-01 e P0-02 · Arquivo web e planejamento inicial. [Registro](docs/REGISTRO.md).
- 2026-12-26 · P0-04 · Execute .\roblox\build.ps1 para testes e geração. Em clone novo, primeiro .\roblox\setup.ps1. [Ambiente](docs/PC.md).
- 2026-12-26 · P1-01 e P1-02 · T inicia medição no Studio, R restaura a largada. Validar T02 antes do combate.
- 2026-12-26 · P1-02 · C compara câmeras e U testa curva no Studio solo. Consultar D08 e D09 antes de mudar a propriedade de rede ou o chassi.
- 2026-12-26 · P1-03 · D10 mantém Arena.rbxlx como padrão aprovado. Arena-Raycer.rbxlx é uma alternativa para comparação no Studio solo. Não substituir o padrão sem registrar a escolha.
- 2026-12-26 · P1-02 · D11 e D12 no registro. Arcade com máxima de 96 studs/s e freio de mão progressivo. G demonstra a derrapagem no Studio solo.
- 2026-12-26 · P2-01 · Combat.luau contém as regras de vida e dano. Manter uma janela do Studio para o teste atual, fechar sessões de teste anteriores ao trocar de versão e preservar edições.
- 2026-12-26 · P2-02 e P2-03 · Treino solo validado. B executa investida, R reposiciona e N renova o treino. Repetir T04 em P3 com bots.
- 2026-12-26 · P3-01 · Arena solo com dois bots por padrão. W ou Enter inicia, N reinicia e M alterna o treino fixo. Ver D15 e os testes pendentes em [Registro](docs/REGISTRO.md).
- 2026-12-26 · D16 · Seguir P3.1 e P3.2 antes de P3-02. Conferir [plano](PLANO.md) e T10–T15 no [roteiro](docs/TESTES.md).
- 2026-12-26 · P3.1-01 · D17 no registro. Impact.luau e Simulate.luau controlam o recuo e giro na arena. Usar o modo com bots para T10.
- 2026-12-26 · P3.1-01 · D18 no registro. FadeWalls.luau mantém o carro visível após recuo contra a barreira.
- 2026-12-26 · P3.1-02 · D19 em docs/REGISTRO.md. Ensaios antes da largada no Studio solo com H, P, J/K/L e N para sair. Consultar docs/PC.md.
- 2026-12-26 · P3.1-03 · D21. V mede pressão na largada. Ao alterar paredes, conferir limites de Pressure.luau e repetir T12.
- 2026-12-26 · P3.1-04 · D22. F e Shift+F na largada testam capotamento e R desvira. Rever Rollover.luau ao trocar o piso plano por rampas.
- 2026-12-26 · P3.1-05 · D24 no [registro](docs/REGISTRO.md). X e Z com ou sem Shift medem frente e traseira. Ver [impactos](docs/IMPACTOS.md) antes de mudar Combat, Impact ou a reação dos bots.
- 2026-12-26 · P3.1-06 · D25 e D26 no [registro](docs/REGISTRO.md). Rollover controla a virada e a recuperação. BodyMotion anima a carroceria. K e Shift+K medem o levantamento das rodas no cliente.
- 2026-12-26 · P3.1-02 · D27 no [registro](docs/REGISTRO.md) atualiza D08 para contatos próximos. Comparar P e Shift+H e repetir Q antes de mudar Push.near ou Driver.updateOwner.
- 2026-12-26 · P3.2-01 · D28 no [registro](docs/REGISTRO.md). E executa T14. Preservar o chassi ao alterar PanelDamage, Vehicle ou PanelView. A aparência de Vehicle.panels também é usada no Raycer.
- 2026-12-26 · P3.2-02 · D29 no [registro](docs/REGISTRO.md). Y mede T15. Vehicle.health envia a eliminação uma vez. CrashView controla efeitos temporários locais.
- 2026-12-26 · P3-02 · D30 no [registro](docs/REGISTRO.md). W ou Enter abre a contagem. A e D trocam de rival ao assistir. Shift+Y, Shift+E e Shift+V ensaiam T05. Preservar o relógio do servidor e o SessionId ao editar Driver, Battle e Startup.
- 2026-12-26 · P3-03 · D31 no [registro](docs/REGISTRO.md). ArenaRoom gerencia a pista única e Duel reaproveita Battle.contacts. F7 abre os clientes temporários. Encerrar a sessão inteira e voltar a Teste. Arena-T06.rbxlx é exclusivo do [ensaio de rede](docs/TESTES.md) e fica fora da sincronização padrão.
- 2026-12-26 · P0-05 · D23 no [registro](docs/REGISTRO.md). Usar Abrir Arena.cmd e Rojo local. Com o plugin conectado, parar só o teste com Shift+F5 e usar F5 após sincronizar. Conferir [guia do PC](docs/PC.md).
