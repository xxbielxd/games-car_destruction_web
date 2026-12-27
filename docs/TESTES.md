# Validação do piloto

Execute .\roblox\build.ps1 para a suíte Luau e a geração do lugar. Na Arena padrão, todo roteiro solo do Pátio começa com F5 e **1 · Solo** no cais. Para T01, entre no treino com M e depois use T. O primeiro número no painel representa deriva e o segundo representa avanço. R volta à largada. O resultado real de cada execução fica no [registro](REGISTRO.md), ligado à tarefa do [quadro](QUADRO.md). O [guia do PC](PC.md) explica como iniciar e parar cada modo.

## Camadas

1. **Luau isolado** — executar funções puras de dano, vida, temporizadores e resultado com relógio e entradas controlados. O executor Luau 0.751 roda os arquivos *.test.luau em roblox/tests.
2. **Integração no Studio** — usar lugar de teste, servidor real e telemetria de posição, velocidade, vida e rodada. Verificar criação e remoção de objetos, autoridade e replicação. Dublês de física são insuficientes para esta camada.
3. **Jogar no PC** — observar controle, câmera, compreensão dos impactos e vontade de repetir a rodada. Registrar separadamente o que foi medido e a opinião de quem jogou.

## Casos reproduzíveis

| ID | Procedimento | Resultado esperado |
|---|---|---|
| T00 | Abrir o lugar gerado, F5, 1, M, parar e repetir. Baseplate é opcional. | Uma pista, um carro, painel visível e resposta ao teste T nas duas execuções. |
| T01 | Em piso plano, aguardar 2 s sem entrada. Anotar posição no servidor, acelerar por 3 s e medir deslocamento horizontal. Repetir após reinício. | Deriva inicial menor que 1 stud e avanço superior a 10 studs nas duas tentativas. Rodas animadas sem deslocamento reprovam. |
| T02 | Frear, dar ré, fazer um oito entre cones, usar espaço, orbitar e soltar a câmera, perder foco com W pressionado e recuperar um capotamento. | Direção previsível, freio reduz velocidade, câmera retorna, entrada solta ao perder foco, carro volta ao chão sem ganhar vida. |
| T03 | Simular aproximação de 9, 10, 40 e 100 studs/s e afastamento. Comparar traseira, frente e lateral. Repetir colisão perpendicular na pista. | Danos 0/0/0, 1/1/4, 3/5/15, 6/10/30 e 0/0/0. Validar perfil individual sem interferência e rejeitar perfis inválidos. Na pista, cálculo confere com a velocidade registrada. |
| T04 | Encostar por 2 s, separar e bater novamente antes e depois do intervalo. Testar dois bots e destruição simultânea. | Uma cobrança por impacto válido e por vítima. Vida mínima zero, uma eliminação e um efeito por carro. Empate se os últimos caírem juntos. |
| T05 | Jogar sozinho contra dois bots, bloquear um deles em canto, vencer, perder e esperar o tempo acabar. | Bots avançam e saem do canto. Vitória, espectador, desempate e reinício funcionam. Não sobra carro da rodada anterior. |
| T06 | Abrir dois clientes. Colidir, sair durante a rodada, entrar tarde e enviar ação inválida em teste controlado. | Ambos veem os mesmos valores e resultado. Entrada tardia pode escolher assistir. Saída atualiza sobreviventes. Ação inválida não altera o estado. |
| T07 | Disputar o mesmo item, renovar blindagem, aguardar 10 s, usar nitro duas vezes com uma carga e reiniciar. | Um vencedor por coleta, bônus limitado a 20, expiração correta, um impulso e limpeza de efeitos e temporizadores. |
| T08 | Escolher cor, cair até 30% de vida, destruir dois rivais, voltar à garagem. | Cor preservada na sessão, aviso legível, som e fumaça coerentes, peças removidas e Primeiro Abate concedido uma vez. |
| T09 | Completar cinco rodadas seguidas, incluindo solo e dois clientes. Comparar contagem de carros, conexões monitoradas e efeitos após limpeza. | Sem erros novos no Output, duplicações ou crescimento acumulado. Anotar FPS, máquina e modo, sem extrapolar para 20 jogadores. |
| T16 | F5 no cais. Caminhar, sentar, levantar, entrar no carro, virar, frear, descer, voltar ao carro e guardar. Jogar solo e voltar. | Câmera e teclas acompanham o modo. Sem atropelar pedestres, efeitos de combate na praça ou avatares presos. |
| T17 | F7 com dois clientes. Aguardar na fila, cancelar, recusar e aceitar convite, sair da partida e disputar uma pública. | A seleção é voluntária. Só a dupla escolhida entra. A arena e os avatares são liberados no fim. |

## Evidência e falhas

Em cada execução registrar data, ID, revisão ou arquivos testados, modo, passos, esperado, observado, resultado e link da captura ou trecho do Output quando útil. Usar **passou**, **falhou**, **bloqueado** ou **não executado**. Em falha, criar item no quadro, registrar reprodução mínima, escrever o teste de regressão, corrigir e repetir o cenário e a suíte. Em mudanças apenas de documentação, validar links, IDs, diff e preservação do arquivo web.

Para avaliar a direção, responder depois da volta de teste se foi possível mirar em uma lateral, corrigir uma curva sem perder o carro e entender por que perdeu vida. Registrar o problema mais incômodo antes de escolher o próximo ajuste.

### T07 · Nitro e blindagem

O rastro deve aparecer em azul, a faixa verde deve contornar também o para-choque traseiro e o painel deve mostrar somente a perda da blindagem quando ela absorver todo o dano. Não deve haver texto de dano negativo zero. O contador do item fica oculto de perto. Reiniciar ainda com proteção e conferir o sumiço da faixa.

1. No Studio solo, antes de sair, T posiciona dois carros no raio da plataforma e inicia a contagem. O laranja está mais perto. Ao ver PRESSIONE SHIFT, toque Shift. O ensaio tenta gastar a mesma carga de novo, lê a velocidade e confere o fim do impulso em dois segundos. Verifique o rastro azul.
2. O carro é reposicionado no ponto oeste. O azul atinge a traseira. O medidor verde deve perder pontos sem baixar a vida de 200. O ponto leste renova até 20 por mais 10 s. Ver T07 OK com velocidade acima de 100, dano absorvido e tempo. Aguardar os contadores. N deve limpar a carga, a blindagem, contadores e efeitos.
3. Repetir a coleta livre com Shift+V, W pelo centro e Shift apenas com carga. Frear cancela o impulso. Usar R, confirmar que não duplica a carga, contornar a ilha até o lado externo. Testar N durante o bônus. Os itens reaparecem após 12 s no centro e 15 s em cada lateral. Para pegar novamente é preciso sair do raio e entrar após a reposição.
4. Em F7, seguir o passo 4 de T06. Na frontal, conferir apenas uma carga e o ponto central indisponível nos dois clientes. Nas laterais, cada piloto atravessa uma caixa e freia junto ao escudo. Devem restar duas caixas. Ambos devem ver duas faixas verdes e 20 HP de proteção. Ao tentar ativar os dois nitros, só o dono da carga deixa rastros. O freio corta o impulso. Aguardar a expiração das faixas e conferir quatro caixas e zero cargas na revanche.

5. Na entrada tardia do passo 3 de T06, confirmar que o espectador não pode ativar nitro. Repetir a bateria de efeitos em P4-02.

### T02 · Pátio 07

Em F5, na largada, B deve atravessar uma caixa e mostrar T02 OK, 3/4 e Z abaixo de 37. N, aguardar um segundo e Shift+B deve parar na ilha, mostrar 4/4 e Z entre 76 e 78. Ambos preservam os 200 de vida. Passar devagar e raspar paralelamente sem quebrar. Tentar prensar contra uma ilha, soltar o acelerador e verificar que a pressão cessa. Conferir a rota dos bots em ambos os sentidos.

Em F5 na largada, G mede 121 pontos reais do piso e cruza a plataforma acelerando. Conferir OK, inclinação acima de 6°, erro de altura até 0,06 e parada após Z −60. Após N, esperar um segundo e usar Shift+G. Exigir T13 OK com 164 de vida e recuperação acima da plataforma. Repetir V para a pressão no muro norte. Em M verificar T, U e G sem a plataforma. Retornar com M.

### T02 · Comparação de direção

Na largada, pressione U em Studio solo com LOCAL no painel. A rotina acelera, vira à direita por meio segundo e freia. Aprova deslocamento local à direita acima de 3 studs, avanço acima de 20 e velocidade final abaixo de 1 stud/s. Repita manualmente com A/D a 40 e a 80 studs/s, alternando C. Observe correções pequenas e retorno após soltar a tecla. O ensaio U não cobre latência de teclado nem substitui a avaliação manual. O teste handling.test.luau verifica giro, aderência, retorno, amortecimento na passagem por 180 graus e consistência entre taxas de atualização.

### T02 · Variante Raycer

A suíte raycer.test.luau verifica se o ajuste usa chaves válidas, se os limites em linha reta coincidem com os do piloto e se o ângulo cai em alta. Executar T e U separadamente a partir da largada, conferir parada e pressionar R. Registrar o deslocamento lateral, o avanço e a sensação de controle na mesma câmera em cada versão. O Raycer é experimental e exclusivo para Studio solo.

### T02 · Derrapagem no arcade

No treino M, o ensaio G exige também os dois emissores e as duas marcas ativos durante a derrapagem e desligados após recuperar a aderência. Conferir **DRIFT + PÓ / OK**, duas faixas junto à pista e dissipação da poeira em até 0,58 s. Usar R e conferir o desaparecimento das marcas. No pátio, comparar deslizamento no plano, subida e passagem pela crista sem apoio.

Em Test solo na largada, use G com o carro parado. O teste acelera por 1,95 s, vira com freio de mão por 0,5 s, solta a direção e o freio por 0,55 s e então freia em reta. Exigir pico lateral acima de 15 studs/s, recuperação abaixo de 5 e parada abaixo de 1. Conferir marcas e aviso na curva. Repetir manualmente a 20, 50 e 85 studs/s, dos dois lados e com e sem espaço. Conferir que a derrapagem aumenta com a velocidade e que o carro volta a responder ao soltar o freio.

### T03 e T04 · Alvo fixo no Studio

Abra Arena.rbxlx em Test solo. Pressione M, aguarde um segundo e use N e aguarde LOCAL. Pressione B sem tocar nas teclas de direção. A 96 studs/s, conferir 190 de vida no jogador, 170 no alvo e uma cobrança mesmo permanecendo encostado. Repita R e B. Esperar 180 e 140. No sétimo impacto, o alvo deve desaparecer com zero de vida, deixando o jogador com 130. N deve restaurar dois carros com 200, a largada e a mensagem inicial. Conferir também que uma aproximação lenta causa menos dano. Empate e crédito único são cobertos por combat.test.luau. Para contatos entre bots, siga o roteiro de combate abaixo.

### T04 e T05 · Combate solo

Na abertura, verificar três vidas em 200 e ausência de ataques até a largada. Pressionar Enter e observar os bots sem mover o jogador. Conferir a contagem 3, 2, 1 e VAI, o relógio em 03:00, aproximação, separação, nova investida e mensagem de dano entre AZUL e VERMELHO. Alternar M para o treino e voltar após um segundo. Confirmar remoção dos carros anteriores. Reiniciar com N durante a disputa e verificar vidas, posições, contador e espera. No teste manual, mover-se entre os cones e encurralar um adversário para avaliar sua saída em ré.

1. Segurar W na largada. Conferir repouso durante a contagem, aceleração em VAI e N durante a disputa. Repetir N durante a contagem e verificar que nenhuma largada atrasada acontece.
2. Em solo, Shift+Y dá 1 de vida a cada bot. Sem mexer o carro, observar o placar, os dois abates quando ambos acertam o jogador, os oito segundos de resultado e o retorno automático ao cais. Usar 1 e conferir três vidas de 200, zero abates e ausência de efeitos restantes.
3. Shift+E dá 1 de vida ao jogador. Conferir VIDA CRÍTICA, fumaça, eliminação, remoção visual da carroceria e a perseguição entre os dois bots. Alternar D e A. R não pode reviver o jogador. N deve restaurar a carroceria e a câmera. Repetir até um bot vencer.
4. Shift+V mantém os dois rivais imóveis. Aguardar o relógio completo para conferir empate com 200 de vida e zero abates. Em round.test.luau conferir os desempates por vida e abates, a eliminação conjunta e o retorno a 30, 60 e 120 Hz.
5. Conferir novamente Shift+H, X, F e Y fora da contagem, além de T e U no treino M. Os ensaios isolados não podem herdar o relógio nem o placar.

## Cidade · ensaios de P5

T18 a T20 cobrem a [cidade](CIDADE.md). T21 avalia o interesse pelo bairro. Conferir os fluxos em T16 e T17.

### T18 · Coleção e vagas

**Última vaga em F7.** Comece com dois pilotos a pé, fora da fila e sem carro. No primeiro cliente use J. No outro use G para selecionar o SUV e depois J em até 60 s. Repetir J no primeiro antes da confirmação cancela. O servidor ocupa temporariamente 23 vagas, executa os dois pedidos na mesma atualização e remove os volumes. Exigir uma única A12 no registro do servidor, Brasa GT no primeiro e aviso de lotação no segundo, ainda a pé. Sem mover o Brasa, feche pelo X somente o primeiro cliente. Aguarde “1 NO CAIS” e pressione 4. Exigir Maré SUV em A12, sem o Brasa. Encerre a sessão completa e volte a Teste.

**Falha de montagem.** No início, a inspeção também força um erro após a criação da carroceria do SUV. Exige chassi fora da rua, acessórios removidos, seleção anterior intacta e A12 disponível em nova tentativa. Ao ocupar também A12 com um volume de pedestre, R deve preservar o carro onde está.

Antes da chegada dos pilotos, o Studio executa MotorPool.checkLayout e marca ParkingChecked no Cais07 quando passa. A rotina usa volumes reais descartáveis para disputar a última vaga, obstruir depois do pedido, verificar saída parcial, lotação e as duas portas. A inspeção complementa os dois clientes abaixo. Em F7, 4 no primeiro cliente deve mostrar A12 quando o estacionamento começa vazio. Deixe o carro ali e use 4 no outro. Espere B12. Desça com E, use G para guardar, G para trocar e 4 de novo. A12 deve continuar ocupada pelo primeiro.

1. Em Luau, controlar relógio e ordem de chegada. Simular dois pedidos para a última vaga, repetição do mesmo pedido, tentativa de chamar carro alheio, falha ao montar o veículo, prazo vencido e resposta atrasada. Exigir no máximo uma reserva válida por vaga, um veículo urbano por dono e nenhuma remoção da reserva seguinte.
2. No Studio com F7 e dois clientes, deixar uma única vaga disponível e confirmar quase ao mesmo tempo. Só um recebe a vaga. Repetir com um pedestre, um veículo atravessado sobre a faixa e outro entrando entre a reserva e a colocação. Nenhum carro pode surgir sobre um ocupante. Repetir com R e na troca de modelo.
3. Com o estacionamento cheio, manter o veículo existente e exibir o aviso. Sair parcialmente da vaga e depois por inteiro. Só no segundo caso ela volta a ficar disponível. Verificar no servidor e nos dois clientes a limpeza após desconexão e falha de criação.

### T19 · Cidade e segurança dos pedestres

**Varanda ocupada.** Em F7 com dois clientes, usar 6 na chegada do primeiro e aguardar LEVANTAR. No outro, usar 4 e então U. A aproximação começa a 60 studs do assento e deve terminar em T19 OK, VARANDA com 51,5 a 54 studs e Δ inferior a 0,5. Exigir o mesmo piloto, assento e vida. Manter o carro encostado, pressionar 6 no primeiro e verificar T16 OK, com o piloto ao lado, sem atravessar o capô. Repetir com o carro fora do caminho. O atalho U continua cobrindo a travessia original quando o outro piloto fica na praça.

**Leitura no cliente.** Em F5, abrir Janela → Saída e procurar T19. Usar 4, aguardar a porta fechar, iniciar L e alternar C duas vezes durante a viagem. Aguardar ORLA OK. Repetir com P até PRAÇA OK, depois E. Conferir os registros de embarque, das duas viagens e de desembarque. Cada viagem deve indicar zero quadros sem piso. A reta livre de L deve chegar perto de 96 studs/s. Uma rota interrompida também gera uma leitura, por isso conferir o destino no painel.

Registrar duração, FPS médio, tempo abaixo do qual ficaram 95% dos quadros (p95), pior quadro e quantidade de mudanças de câmera com C. O teste procura o asfalto contínuo a até dois studs sob o centro do chassi a cada quadro. Não mede o apoio individual dos pneus.

Comparar repetições no mesmo modo com o jogo em primeiro plano. A memória total inclui o Studio. Os campos Luau e instâncias mostram a memória da máquina virtual do cliente e a contagem geral de instâncias no começo e no fim. Observar os três números também após deixar o carro parado. Uma diferença isolada não basta para concluir que há vazamento.

**Avenida ocupada.** Em F7, usar 4, T e esperar T16 OK no primeiro cliente. Descer com E e ficar junto ao carro. No segundo usar 4 e L. Exigir espaço entre os carros, pedestre em pé e mensagem AGUARDANDO VIA. Se o primeiro guardar o carro com G antes de três segundos de bloqueio, o passeio deve prosseguir. Com bloqueio prolongado, exigir VIA OCUPADA e controle manual. Guardar o carro do primeiro e repetir L até ORLA OK. A suíte tour.test simula também aproximações a diferentes velocidades e separações a 30, 60 e 120 Hz.

**Travessia.** Em F5, pressionar U a pé na chegada e conferir se o piloto chega ao asfalto sem reaparecer na praça. Pressionar 4, esperar a transição e usar U sem acelerar. O servidor conduz três trajetos e só posiciona o carro no começo de cada trecho. Esperado T19 OK com 211 a 242 studs na praça, 165 a 195 na avenida leste e 38 a 41 na aproximação da parede fechada do café. O desvio lateral máximo é 1,5 stud. Dirigir ou frear interrompe a demonstração. Repetir T para testar a reta anterior.

Em F7 com dois clientes na Arena padrão, deixar um piloto parado no ponto inicial. No outro usar 4 e U. O servidor exige passagem do chassi pela posição do piloto, deslocamento máximo inferior a 0,5 stud e nenhuma perda de vida durante a travessia. Conferir PÉ no resultado e confirmar que o outro jogador pode caminhar depois.

**Bairro ampliado.** Marcar Cine 07 no minimapa e conferir a distância. M esconde e mostra o mapa. Em 4, aguarde a porta fechar. P parte da rua da garagem via praça, L via orla. Aguardar CINE 07 e OK ao final de cada passeio. O percurso usa direção e freios do carro. Pressionar WASD ou Espaço deve cancelar. E desce no local, P no mapa marca o carro, 4 volta a ele. Testar G para guardar e trocar. Em F5, dirigir da garagem ao cinema por dois caminhos e seguir a pé do estacionamento à praça. Parar no café e descer, testar uma porta bloqueada e depois as duas, entrar de novo no mesmo carro e verificar sua localização. Em F7, tentar bloquear um cruzamento e alcançar a varanda com um carro. Esperado nenhum dano ou arremesso de pedestre. Medir tempo de quadro, memória e falhas de piso na velocidade máxima e nas mudanças de câmera. Repetir T02 e T16 nos fluxos equivalentes.

### T20 · Entrada em partida durante o passeio

**Visitas a pé.** Marcar Duelo, conferir seta e distância, recolher com M e abrir de novo. O primeiro clique só marca. Usar **Ir à entrada** e conferir o comando E. Repetir no segundo cliente com o primeiro na porta e exigir posições distintas. O servidor verifica os nove pontos principais na abertura do Studio. Verificar no volante que a visita rápida fica oculta e que a seta acompanha as curvas. Depois de E para descer, o carro deve continuar estacionado se o piloto visitar outra quadra.

**Terminais.** Usar E em Duelo com o rival dirigindo, em Amigos para escolher um piloto, em Solo para abrir o treino, no balcão do Café para sentar e na bilheteria do Cine 07 para assistir durante a partida. Conferir a liberação de assentos e o retorno. Em Vagas e nos expositores da Garagem, tocar E para retirar o veículo em local livre. Descer e entrar com E perto do próprio carro. O Studio deve encontrar uma interação imediata ao alcance de cada uma das sete entradas com atendimento. Mirante e Praça são pontos de encontro.

**Telão.** Em F7, conferir o estado do Solo, o tamanho da fila em Duelo e a disponibilidade no Clube. Com 1 piloto na partida, adicionar um cliente e visitar o Cine 07. Conferir modo, tempo, vidas e linha de público legível acima de E. Acionar a transmissão por E ou 5, mudar de carro com A/D/S e comparar o resultado com o do piloto. Ao voltar, conferir a última vitória ou empate. Com uma dupla em confirmação, exigir RESERVADO. Conferir que o telão informa duas vidas no duelo e três no solo. Em um duelo após a frontal, adicionar um terceiro cliente pelo monitor com +. Visitar o cinema e comparar as duas vidas, pilotos e espectadores. Ao acionar E e trocar para o azul, confirmar que o espectador não controla o carro. Desconectar o laranja, conferir vitória do azul, retorno e liberação da pista.

1. Em F7 com dois clientes, escolher o Maré SUV com G. Entrar com 2, usar 4 e, após fechar a porta, iniciar L. No segundo cliente usar 2. Conferir o nome do rival e 20 s de prazo. Confirmar com F no SUV e recusar com Backspace no outro. O carro deve seguir o passeio e o primeiro piloto deve permanecer em FILA #1. Descer com E e voltar com 4 mantendo a fila.
2. Repetir 2 no segundo cliente e confirmar só nesse cliente. Ao expirar o tempo, exigir o segundo na posição 1 e o primeiro livre, ainda com o carro. Reentrar com 2 ao volante. Confirmar com F nas duas janelas. Conferir uma única contagem, ausência de carros duplicados, resultado e retorno com a coleção intacta. Testar entrada pelo prédio de duelo com o rival dirigindo.
3. Criar uma sala por 3, escolher o motorista na lista e aguardar F para aceitar o convite. Confirmar separadamente a largada nos dois clientes. Testar também o fim do prazo e a recusa. Não completar uma dupla privada com um piloto aleatório. Se a arena estiver ocupada, esperar a vez sem disparar a confirmação antecipadamente. Repetir T06 e T17.

### T21 · Interesse pelo bairro

Comparar a versão de D42 com a proposta, alternando qual aparece primeiro para cada participante. Separar os testes de quem quer combate imediato e de quem explora com amigos. Primeiro deixar jogar sem orientar. Depois pedir uma partida e uma visita ao café. Medir tempo até a primeira disputa separando espera por rival, desistências, pedidos de ajuda, retiradas bem-sucedidas e reencontros espontâneos. Registrar tamanho da amostra e observações, sem armazenar conversas.

Se o grupo de combate demorar mais por causa da navegação, rever atalhos e sinalização. Se os visitantes só entrarem no café ou cinema após instrução, testar outro motivo para voltar antes de acrescentar ruas. Interesse por itens gratuitos não comprova intenção de compra.

## T16 · A pé e ao volante

Com um carro bloqueando o encosto, o servidor deve procurar uma lateral livre antes de soltar o piloto e conferir o espaço de novo antes de movê-lo. Com todas as saídas ocupadas, deve avisar e preservar o assento. O teste automático verifica também o espaço livre ao redor do piloto em pé. Ver T19 para reproduzir em dupla.

Em F5, conferir piloto com capacete e membros visíveis, mapa de nove quadras e dois carros de exposição com rodas e teto alinhados. Usar 6 na praça, verificar caminhada e assento, pressionar 6 outra vez para levantar atrás da cadeira. Repetir na fila usando o botão Levantar. Em ambas as saídas aguardar um segundo sem andar. Exigir T16 OK, Y próximo de 3, pés no chão atrás do encosto e a mesma posição na fila. Conferir se o piloto anda sem retornar sozinho à cadeira e sai da fila com Backspace. Entrar por E em um dos carros da oficina e repetir pelo 4. Acompanhar a porta, a troca de câmera e a saída da vaga. Em T aguardar 65 a 86 studs e velocidade final abaixo de 1. R recoloca o carro em vaga livre. Acelerar, virar e frear, atravessar a calçada e conferir a circulação na praça. Usar E para sair. Repetir 1, Shift+Y e aguardar a volta automática a pé, sem painel de combate.

## T17 · Fila e convite

Na Arena padrão, F7 com dois clientes. Entrar com 2, caminhar, cancelar e conferir fila zero. Em 3 escolher o outro piloto. Recusar, repetir e aguardar expiração de 30 s. Refazer, aceitar com F, confirmar a largada com F nos dois clientes e verificar os dois carros, a contagem e a liberação do cais após desistência. Repetir com 2 e F em ambos. Com uma partida solo em curso, testar 5 no segundo cliente e conferir a saída do espectador. Não enviar convites reais no teste local.

## T06 · Duelo local

1. Em Arena.rbxlx, escolha Servidor e clientes com 2 jogadores e use F7. Use 2 nos dois clientes e confirme com F em cada janela. Aguarde a contagem com ambos a 200 de vida. Acelere com W. Para testar os dois pilotos no mesmo teclado, espere o relógio começar e deixe os carros parados nos pontos de largada. Use T em cada janela com intervalo inferior a 20 s. Repetir T no primeiro antes do segundo cancela o ensaio. Após os dois T, os clientes aceleram juntos. O primeiro dano corta a aceleração e aciona o freio. Confira a mesma vida nas duas telas após a batida. Na frontal central, espere 190/200 nos dois e um único dono do nitro. M e N não trocam a partida e R só desvira.
2. Feche a janela do piloto laranja durante o duelo. Confira vitória azul, vencedor no topo, indicação SAIU e retorno ao cais após 8 s. Encerre a sessão pelo botão vermelho.
3. Repita com 1 cliente. Inicie com 1 e W e use o monitor com + para adicionar 1 jogador durante a rodada. No segundo cliente escolha 5 para assistir. Compare vida, relógio e resultado. Use A/D para mudar de alvo e S para seguir o vermelho. Deixe os bots empurrarem o laranja até o muro e compare a visão de quem dirige e de quem assiste. Os contêineres e o portão devem ficar atrás da câmera. No meio da pista, a câmera deve voltar à posição original. Confira retorno ao cais e escolha 2 e F nos dois clientes para formar o duelo. Depois de uma eliminação, a carroceria deve reaparecer por inteiro tanto no estacionamento quanto no próximo duelo. Alterne a ordem de entrada para testar o ex-piloto nos dois lados.
4. Para a regressão controlada, gere e abra `roblox/build/Arena-T06.rbxlx` sem conectar o Rojo. F7 com 2 clientes. [StudioDuel](../roblox/tests/studio/StudioDuel/init.luau) atrasa o registro do segundo piloto, injeta comandos inválidos e mede contato, empurrão, itens de T07, empate e revanche. Deixe os dois clientes abertos durante a validade da blindagem e o placar de empate. Só ao ver **T06 - fechar apenas o cliente AZUL** na revanche, feche a janela que indica **VOCÊ / AZUL** em até 40 s. Confira vitória laranja por saída e depois **T06 OK**, dono do nitro e três carros na largada. Este ensaio complementa a entrada real do passo 3.
5. Encerre a sessão, feche o diagnóstico e volte ao modo Teste da Arena padrão. F5 deve abrir o cais. Use 1 para o solo. Não publicar os arquivos de teste.

## Combate e destruição · Arena padrão

Executar em solo com dois bots e repetir com dois clientes em P3-03. Registrar velocidade, posição atingida, reação, vida e recuperação. Repetir os cálculos isolados a 30, 60 e 120 Hz.

| ID | Ensaio | Aceite |
|---|---|---|
| T10 | Comparar batidas lentas e rápidas no centro da frente, traseira, porta e duas quinas opostas. Repetir T02 e T04. | Maior aproximação produz mais deslocamento até o limite. Quinas geram giros opostos. Centro desloca com pouco giro. A direção volta, sem dano repetido. |
| T11 | Acelerar contra uma porta e depois disputar lado a lado. Alternar freio, ré e esterço, inclusive contra bot. | O alvo desliza enquanto há esforço, consegue escapar e nenhum carro fica preso ao outro. |
| T12 | Encostar parado, prensar na parede por vários segundos, aliviar e retomar. | Só a pressão sustentada ativa aviso e dano adicional limitado. Soltar encerra a cobrança. |
| T13 | Comparar raspão, impacto forte, subida sobre rival e queda de teto. Testar R e aguardar recuperação automática em outra tentativa. | Raspão não lança o carro. Câmera mantém horizonte, queda cobra no máximo uma vez e recuperação preserva vida. Bot volta a perseguir. |
| T14 | Repetir golpes na mesma quina, comparar lado oposto e reiniciar com N. | Só a região atingida piora, peças soltas não bloqueiam a pista e N restaura tudo. |
| T15 | Raspar, bater forte e eliminar. Repetir cinco rodadas e observar objetos e tempo de quadro. | Efeitos proporcionais, uma explosão por eliminação, sem acúmulo de sons ou detritos. |

Em T10, iniciar com Enter sem acelerar. Quando os bots empurrarem o carro até a barreira traseira, conferir se o carro permanece visível e se a parede volta a ficar opaca ao sair.

### T10 e T11 · Medição no Studio solo

Na largada, X e Shift+X lançam dois carros iguais um contra o outro a 75 ou 35 studs/s cada. Exigir um impacto, dano idêntico, recuo máximo abaixo de 3 studs/s e avanço do azul menor que 5,5 studs em 1,4 s. Em Z e Shift+Z o azul começa parado de costas. Exigir um impacto, menos dano atrás que na frente e avanço maior que 2 studs, mais distante na corrida rápida. Conferir as zonas no painel e T10 OK. Usar N e esperar um segundo entre ensaios.

Procedimento em [PC](PC.md). Entre ensaios, usar N e aguardar um segundo. O servidor mantém os dois bots sem pilotar durante as medidas. J/K/L com e sem Shift comparam deslocamento longitudinal e rotação do alvo após 1,4 s. Centro deve girar perto de zero e as quinas em sentidos opostos. Comparar velocidades iniciais iguais e repetir o centro em velocidade menor.

P acelera por 2,5 s, dá ré até 3,65 s e freia. Aos 4,3 s, T11 OK exige mais de 1 s sob pressão, mais de 12 studs de deslocamento, um único impacto com dano e separação sem pressão residual. Repetir com H segurando W e depois S. Em combate livre conferir disputa lado a lado, freio e fuga dos bots. Este ensaio não inclui dano de prensagem.

Shift+H reproduz os mesmos eixos pelo cliente. Esperar T11 L OK. Além dos limites de P, o teste exige começar localmente em até 2 s, passar pelo servidor, receber a ré e voltar ao controle local. Em caso de falha, conferir o pico de aproximação, velocidade no contato e número de impactos. Q começa com ambos a 42 studs/s em paralelo. Conferir esforço lateral por mais de 0,15 s, deslocamento do azul acima de 1 stud, no máximo um impacto, separação sem carga e azul parado depois do freio.

### T12 · Prensagem

Na largada, V executa 1 s de repouso junto à parede, aceleração até 3,8 s e ré até 4,6 s. Aos 5,2 s esperar T12 OK, sem dano de aproximação, perda de 12 a 20 pontos apenas por pressão e vida constante após a ré. N restaura a partida.

Após N, aguardar um segundo e repetir com Shift+Q na ilha de concreto. Exigir as mesmas medidas e o fim do contato. Evitar Shift+P, que aciona a câmera livre do Studio.

### T13 · Capotamento no Studio solo

Comparar Shift+K e K com Shift+F. Em K, observar balanço e inclinação temporária do azul sem aviso de capotamento nem dano de queda. O painel lê a inclinação máxima do eixo visual em relação ao chassi. Esperar valor positivo em K e zero em Shift+K. Valor negativo indica levantamento no lado errado. Em X procurar compressão rápida seguida por acomodação, sem lançamento. Usar N e aguardar um segundo a cada troca.

1. Na largada, F sem acelerar. Observar rodas no ar, carro invertido, horizonte estável e aviso de recuperação. A vida deve passar de 200 para 170 pelo impacto e para 164 pela queda. Esperar T13 OK / AUTO 164.
2. N, aguardar um segundo e repetir F. Pressionar R enquanto estiver de teto. Confirmar T13 OK / MANUAL 164, sem retorno à largada.
3. N e Shift+F após um segundo. Azul deve voltar às rodas com 164 e o jogador permanecer com 190. O ensaio usa controle do servidor e deixa a IA parada. Usar N e Enter para voltar ao combate e avaliar perseguição após recuperação.
4. Repetir V para detectar regressões de prensagem. Em partida livre avaliar raspões, colisões de três carros, barreiras e frequência de capotamento com direção local.

O ensaio F exige passagem pela lateral nos dois sentidos, inversão de teto, giro entre 0,8 e 1,5 s e retorno entre 0,8 e 1,4 s. Consultar a saída T13 para tempos e orientação. Repetir F pedindo R durante a subida e verificar se o comando aguarda a queda. Em Luau, rollover.test.luau rejeita um retorno instantâneo mesmo quando a vida e a posição final conferem.

### T14 · Danos localizados

E dispara seis colisões reais na Arena solo. Os carros voltam à posição de ensaio entre investidas e mantêm a vida. Conferir os estágios 1, 2, 2, 2 e 3 na traseira esquerda com a direita em zero. A última investida deixa direita em 1 e esquerda em 3. O teste exige 164 no jogador, 140 no azul e massa do jogador estável. Observar a peça se desprender na quinta batida e sumir em até 1,65 s. N deve restaurar lanternas, painéis e vidas. Repetir Shift+H, Shift+F e M seguido de B para conferir arrasto, giro e dano no alvo. As dez posições, limite por golpe e influência da armadura têm cobertura em panels.test.luau.

### T08 · Vida baixa

Em F5, Shift+E deve mostrar **VIDA CRÍTICA / 1 HP** no carro laranja, sem cobrir a contagem nem o velocímetro. Após a eliminação, conferir que o aviso sumiu enquanto acompanha os bots. Recomeçar com N e verificar vida 200 e ausência de fumaça. Em Y a fumaça é do adversário e o piloto saudável não recebe o aviso. A suíte tirefx.test.luau confere o limite inclusivo de 30%, espectadores e placar.

### T08 e T15 · Efeitos no duelo

Em Arena-T06, siga o passo 4 de T06. Na primeira batida, ambos devem ver amassados centrais e faíscas. Depois da coleta e expiração dos escudos, o cenário aplica velocidade lateral aos dois carros em pista livre. Cada cliente verifica quatro marcas e quatro emissores, som do pneu local e desativação com a volta da aderência. Com o laranja em 60 e o azul em 61, conferir fumaça só no laranja e aviso só para o piloto dele.

Na última batida ambos partem com 1 de vida e fumaça. Cada cliente deve registrar duas explosões com som carregado, um pico positivo, placar sem aviso crítico e limpeza na revanche. A linha de sucesso **T08 + T15** traz os picos do laranja e do azul. A medida vem de PlaybackLoudness no Studio e não avalia a mixagem nos alto-falantes. A leitura de T08 aqui cobre os efeitos. Garagem e conquista fazem parte de P4-03.

### T15 · Efeitos no Studio solo

Para avaliar a mixagem nos alto-falantes, use F5 e 1 no modo Teste da Arena padrão e mantenha o volume habitual do PC. Entre no treino com M, espere um segundo e use G. Ouça a derrapagem e o silêncio na parada. Use R e depois B para ouvir a pancada. Volte ao pátio com M, espere um segundo e use Y para ouvir a explosão. Registrar se cada som é reconhecível, se a explosão incomoda ou se ainda há ruído após parar. N sai do ensaio e restaura os dois bots.

Pressionar Y na largada, aguardar T15 OK e usar N entre cinco repetições. Conferir fumaça no azul, vida 30, uma explosão e remoção do carro. O servidor exige um único abate, jogador com 190 e vermelho com 200. O cliente exige fumaça, um evento de eliminação, nenhum efeito de impacto pendente e sinal de áudio positivo. Anotar o tempo médio de quadro e o pico. Comparar L, Shift+K, V e G no treino para avaliar intensidade, arrasto e silêncio após parar. Testar VIDA CRÍTICA a 60 de vida ou menos em combate. Em P4-02 repetir com dois ouvintes e avaliar o som nos alto-falantes.

### T00 · Sincronização ao vivo

Executar roblox/tests/dev.test.ps1 para simular abertura, reuso e conflito com outro projeto. O build inclui esse teste. Com a Arena conectada, executar roblox/dev.ps1 -Check. Abrir o atalho de novo deve manter uma única janela da Arena e um único servidor. Em edição, alterar temporariamente o texto de largada em roblox/src/client/CombatHud.luau, pressionar F5 e 1, conferir o novo texto, parar com Shift+F5 e restaurar o original. O segundo F5 seguido de 1 deve mostrar o original sem gerar outro lugar nem fechar o editor. Conferir o diff do arquivo.
