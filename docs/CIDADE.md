# Cais 07 · cidade de nove quadras

**Versão de teste de D48.** A [Arena padrão](PC.md#cais-07) já abre neste bairro. D43 registrou a proposta, D44 abriu a praça e D47 introduziu a reserva de vagas. O piloto tem 720 × 672 studs. Inclui as nove quadras abaixo, duas rotas de demonstração, minimapa, estacionamento e dois carros de empréstimo por sessão. As hipóteses de uso e negócio continuam em avaliação.

## O que uma pessoa faria ali

Você chega a pé na praça. Com o mapa aberto, marque o destino para acompanhar a direção e a distância à entrada. Para chegar a pé sem a caminhada, clique em **Ir à entrada**. A visita é opcional e mantém o carro estacionado. Escolha o carro na garagem ou por G e use 4 para dirigir. O aviso indica a vaga. Cruze o centro ou siga pela orla. Desça com E para visitar o café e volte com 4. Quem quer competir pode usar a partida rápida já na chegada.

### Planta inicial, sem escala

| Oeste | Centro | Leste |
|---|---|---|
| Garagem pessoal e oficina | Galpão de treino solo | Arena de duelos públicos |
| Estacionamento A e B | Praça de chegada a pé | Clube de partidas por convite |
| Café com varanda | Mirante e encontro de carros | Cine 07 com tela voltada à orla |

A proposta começa com nove quadras, ruas de mão dupla, cruzamentos e pelo menos dois caminhos até um mesmo destino. O estacionamento tem saídas independentes para o centro e a orla. A avenida costeira pode se prolongar até um bairro industrial quando houver movimento para sustentá-lo. Preservar o estilo portuário do cais, com guindastes, oficina e letreiros reconhecíveis de longe. O Pátio 07 fica separado da circulação urbana.

O centro concentra as pessoas mesmo com poucos jogadores conectados. Ruas, calçadas, becos e praça formam uma superfície contínua, aberta ao carro e a quem anda a pé. É possível atravessar o centro em diagonal, inclusive fora das faixas pintadas. As calçadas aparecem pela paginação do piso, sem cercas invisíveis. As fachadas e os interiores fechados barram veículos. Manter livres as passagens entre os objetos sólidos da rua. O piloto já usa [grupos de colisão](https://create.roblox.com/docs/workspace/collisions) para evitar que o carro empurre um pedestre. Em trechos sociais, facilitar passar por outro carro parado. Na arena, manter as colisões e armaduras atuais.

## Garagem pessoal e retirada segura

**Coleção.** Para a primeira sessão, Brasa GT e Maré SUV compartilham física e desempenho. Mudam a carroceria e a pintura. Cada jogador tem uma seleção no servidor e no máximo um veículo ativo, inclusive quando desce. A primeira retirada já coloca o piloto no carro. Para trocar, saia, guarde com G, alterne com G e retire novamente. Ao começar uma partida, o servidor guarda o carro urbano e mantém a escolha. Uma coleção salva entre sessões exige uma etapa separada com [DataStoreService](https://create.roblox.com/docs/cloud-services/data-stores).

São **24 vagas numeradas** em duas fileiras de 12. A capacidade precisa ser medida com mais participantes. Diante do cinema há outras dez vagas para estacionar manualmente.

1. O servidor valida o jogador, o modelo e o estado. Repetir o atalho de retirada quando o carro já está na rua volta ao mesmo veículo. O mapa indica sua posição. Para este teste é possível guardá-lo a pé de qualquer lugar.
2. [Parking](../roblox/src/server/Parking.luau) no servidor escolhe e reserva uma vaga compatível, sem ceder a execução entre conferir a reserva e registrá-la. Cada reserva tem dono, identificador e prazo. A conclusão de uma operação antiga não pode liberar uma reserva nova.
3. Validar a área real da vaga com [GetPartBoundsInBox](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#GetPartBoundsInBox), orientada como a vaga e com folga para manobra. Incluir pedestres, veículos estacionados manualmente, peças salientes, carros cruzando a faixa e obstáculos. Os volumes usados na consulta precisam ser detectáveis mesmo quando carro e pedestre não colidem. Ignorar apenas o piso e enfeites permitidos.
4. O chassi já existe fora da área jogável. O servidor revalida a reserva, o dono e o espaço e coloca o carro na mesma execução. Sem vaga, mantém a situação anterior e avisa o jogador. Uma ocupação tardia cancela o pedido.
5. Ao sair do carro, verificar o espaço da porta e o piso. Se um lado estiver bloqueado, buscar o outro ou pedir para manobrar. O carro estacionado permanece localizável. Ao entrar numa partida, guardar o carro urbano e preservar a seleção para a volta. Desconexões, falhas e devoluções limpam a reserva correspondente. Reposicionar com R também exige destino livre.

## Partidas e vida social

Os três prédios usam os mesmos serviços dos atalhos 1, 2 e 3. Em D53, a fila pública e a sala por convite funcionam a pé e ao volante. O painel mostra a posição na fila e permite cancelar ou responder sem parar. O convite dura 30 s. Quando a pista fica livre, os dois têm mais 20 s para confirmar a largada. Se um deles recusar ou perder o prazo, quem confirmou preserva o lugar na fila pública. Ao iniciar, a arena reutiliza o chassi, com a configuração de combate. O modelo urbano escolhido fica disponível na volta.

**Cinema.** O telão do Cine 07 mostra modo, relógio, vida por cor e contagens separadas de pilotos e espectadores. Na bilheteria, E abre a câmera de uma partida ao vivo. Entre rodadas, o painel informa o último resultado, a procura de rival ou a confirmação da dupla. Os prédios Solo, Duelo e Clube indicam a situação do pátio, a fila e o total de pilotos livres, respectivamente. A evolução é reconstruir uma colisão com posições gravadas no próprio jogo.

**Café.** A varanda tem seis mesas. O atalho 6 aproxima o piloto da varanda se estiver longe e o faz caminhar até uma cadeira. Outra pressão levanta. Encontros em comboio e fotos no mirante são ideias futuras.

## Viabilidade e mudanças no projeto

| Hoje | Mudança necessária |
|---|---|
| [Harbor](../roblox/src/shared/Harbor.luau) alimenta [Promenade](../roblox/src/server/Promenade.luau) e [CityMap](../roblox/src/client/CityMap.luau). As calçadas são niveladas. | Ao abrir interiores só para pedestres, limitar o bloqueio de veículos ao vão. |
| [MotorPool](../roblox/src/server/MotorPool.luau) cuida dos dois modelos, da ocupação física e das portas do carro na rua. | Medir uso simultâneo e projetar uma coleção persistente. |
| [Club](../roblox/src/server/Club.luau) separa locomoção e fila. [Lineup](../roblox/src/server/Lineup.luau) reserva a próxima dupla e confere os dois aceites antes da entrada em [ArenaRoom](../roblox/src/server/ArenaRoom.luau). | Medir tempo de espera por rival e por pista antes de ampliar a capacidade. |
| [Startup](../roblox/src/client/Startup.client.luau) aguarda o carro do jogador na cena. | Antes de ampliar a distância, testar [carregamento por proximidade](https://create.roblox.com/docs/workspace/streaming) em deslocamento rápido e ao assistir a uma partida distante. Separar os dados da interface das peças que podem sair da memória do cliente. |

## Público e negócio

A hipótese é que colecionadores gostem de exibir o que ganharam e que amigos tenham razões para ficar juntos entre rodadas. Quem entra pela destruição pode ir embora se precisar percorrer a cidade antes do primeiro impacto. Os [princípios de design do Roblox](https://create.roblox.com/docs/production/game-design/design-for-roblox) orientam facilitar tanto o acesso à diversão quanto a interação social. [Driving Empire](https://www.roblox.com/games/3351674303/Driving-Empire) é uma referência pública de combinação entre direção livre, personalização e encontros. Isso não demonstra procura por este jogo.

Nosso diferencial proposto é trazer as histórias do combate para a rua. Um para-choque comemorativo, uma pintura conquistada após a primeira vitória e o destaque no cinema ligam a arena à vida social. Primeiro observar se os pilotos exibem itens gratuitos. Se houver interesse, experimentar pinturas, rodas e decoração de garagem opcionais. Preservar gratuitamente a retirada segura, a fila, o acesso a amigos e a competitividade. Não projetar receita antes de medir interesse e retorno.

O primeiro teste compara a chegada atual com o bairro. Medir separadamente quem procura batalha rápida e quem quer explorar. Uma sessão longa esperando uma vaga é uma falha. Uma volta espontânea ao café com um amigo é sinal mais útil. Os [eventos de funil](https://create.roblox.com/docs/production/analytics/funnel-events) podem apoiar essa análise depois. O [roteiro](TESTES.md) descreve T18 a T21 e o [quadro](QUADRO.md) concentra as dependências.
