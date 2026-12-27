# Cais 07 · proposta de cidade

**D43 · estudo de produto, com circulação revisada em D44.** A versão jogável continua descrita no [guia do cais](LOBBY.md). A direção pedida é uma cidade maior, com ruas livres, coleção pessoal de carros, retirada em vaga vazia, café, cinema e prédios próprios para entrar nas partidas. O desenho abaixo é uma proposta para testar. As dimensões, a capacidade e as escolhas de negócio dependem dos primeiros jogadores.

## O que uma pessoa faria ali

Você chega a pé na praça e vê a oficina e os letreiros de partida. Na garagem, escolhe um dos seus carros. O painel indica **B06** e o carro pisca os faróis. Você anda até ele, entra pela porta e escolhe entre cruzar o centro e seguir pela orla. Para na frente do café, desce ali mesmo e consegue ver seu carro da mesa. Um amigo chega dirigindo, estaciona ao lado e os dois combinam um duelo. Quem quer só competir pode abrir a partida rápida já na chegada.

### Planta inicial, sem escala

| Oeste | Centro | Leste |
|---|---|---|
| Garagem pessoal e oficina | Galpão de treino solo | Arena de duelos públicos |
| Estacionamento A e B | Praça de chegada a pé | Clube de partidas por convite |
| Café com varanda | Mirante e encontro de carros | Cine 07 com tela voltada à orla |

A proposta começa com nove quadras, ruas de mão dupla, cruzamentos e pelo menos dois caminhos até um mesmo destino. O estacionamento tem saídas independentes para o centro e a orla. A avenida costeira pode se prolongar até um bairro industrial quando houver movimento para sustentá-lo. Preservar o estilo portuário do cais, com guindastes, oficina e letreiros reconhecíveis de longe. O Pátio 07 fica separado da circulação urbana.

O centro concentra as pessoas mesmo com poucos jogadores conectados. Ruas, calçadas, becos e praça formam uma superfície contínua, aberta ao carro e a quem anda a pé. É possível atravessar o centro em diagonal, inclusive fora das faixas pintadas. As calçadas aparecem pela paginação do piso, sem cercas invisíveis. As fachadas e os interiores fechados barram veículos. Manter livres as passagens entre os objetos sólidos da rua. O piloto já usa [grupos de colisão](https://create.roblox.com/docs/workspace/collisions) para evitar que o carro empurre um pedestre. Em trechos sociais, facilitar passar por outro carro parado. Na arena, manter as colisões e armaduras atuais.

## Garagem pessoal e retirada segura

**Coleção** é a lista de carros do jogador com identificador, modelo e aparência de cada exemplar. **Carro ativo** é a única unidade dele presente na cidade, inclusive se ele descer para tomar café. **Vaga** é espaço físico compartilhado. Ela volta a servir a qualquer motorista quando o carro sai por inteiro. Para a primeira sessão, testar dois modelos distintos emprestados a cada piloto. As três pinturas atuais não representam três veículos diferentes. Persistência da coleção entre sessões é uma etapa separada com [DataStoreService](https://create.roblox.com/docs/cloud-services/data-stores), recuperação de falhas e testes em ambiente próprio.

Proposta de **24 vagas numeradas** em duas fileiras de 12, com margem para a meta de 12 a 20 participantes. Dimensionar pelo maior veículo aceito, incluindo abertura da porta e saída a pé. A capacidade precisa ser medida. Vagas públicas perto dos destinos permitem estacionar lá sem devolver o carro à garagem.

1. O jogador solicita um carro da coleção. O servidor valida proprietário, estado e pedido em curso. Repetir a chamada do mesmo carro mostra a localização dele. Para trocar, devolver o anterior no estacionamento e confirmar a troca. Sem retirar um carro ocupado.
2. [Parking](../roblox/src/server/Parking.luau) no servidor escolhe e reserva uma vaga compatível, sem ceder a execução entre conferir a reserva e registrá-la. Cada reserva tem dono, identificador e prazo. A conclusão de uma operação antiga não pode liberar uma reserva nova.
3. Validar a área real da vaga com [GetPartBoundsInBox](https://create.roblox.com/docs/reference/engine/classes/WorldRoot#GetPartBoundsInBox), orientada como a vaga e com folga para manobra. Incluir pedestres, veículos estacionados manualmente, peças salientes, carros cruzando a faixa e obstáculos. Os volumes usados na consulta precisam ser detectáveis mesmo quando carro e pedestre não colidem. Ignorar apenas o piso e enfeites permitidos.
4. Preparar o modelo fora da cena. Revalidar reserva, dono e espaço imediatamente antes de posicionar o carro. Fazer a conferência final e a colocação na mesma execução do servidor. Se houver bloqueio, desfazer só a própria reserva e tentar outra vaga. Com tudo ocupado, manter a situação atual e avisar o jogador. Nunca usar uma posição fixa como alternativa.
5. Ao sair do carro, verificar o espaço da porta e o piso. Se um lado estiver bloqueado, buscar o outro ou pedir para manobrar. O carro estacionado permanece localizável. Ao entrar numa partida, guardar o carro urbano e preservar a seleção para a volta. Desconexões, falhas e devoluções limpam a reserva correspondente. Reposicionar com R também exige destino livre.

## Partidas e vida social

Os três prédios usam os mesmos serviços de partida dos atalhos. Dividir a cidade em locais distintos não exige dividir os jogadores em servidores distintos. Permitir entrar na fila e continuar dirigindo. Ao encontrar um rival, oferecer **Pronto** aos dois. Se alguém recusar ou perder o prazo, preservar a prioridade de quem confirmou. Tirar o carro da rua apenas após confirmação e disponibilidade da arena. Se o Pátio estiver ocupado, exibir a espera e a opção de assistir. A disputa continua com uma arena por servidor no piloto.

**Cinema.** Começar com cartazes de rodadas, resultado e destaque da maior batida, todos gerados pelo próprio jogo. A evolução seria reconstruir no telão alguns segundos de uma colisão gravando posições e estados dos carros. Medir custo antes de manter histórico. Um estacionamento de frente para a tela permite assistir de dentro do carro.

**Café.** A varanda dá vista para as vagas e tem mesas para pequenos grupos. Dar uma opção de encontrar um amigo e marcar um ponto de encontro sem exigir chat. Uma ideia posterior é sair em comboio e reunir os carros no mirante para uma foto.

## Viabilidade e mudanças no projeto

| Hoje | Mudança necessária |
|---|---|
| [Harbor](../roblox/src/shared/Harbor.luau) usa um perímetro externo comum. [Promenade](../roblox/src/server/Promenade.luau) abre a praça e cria calçadas niveladas. | Estender o mesmo princípio a todos os lotes da cidade. Em futuras portas com entrada a pé, usar um bloqueio de veículo limitado ao vão. Reaproveitar a direção de [Simulate](../roblox/src/shared/Simulate.luau). |
| [MotorPool](../roblox/src/server/MotorPool.luau) associa três boxes a largadas fixas. A porta animada fica no carro exposto. | Separar coleção, reserva de vaga e carro urbano. Levar a animação para o veículo real parado na rua. |
| [Club](../roblox/src/server/Club.luau) admite jogadores a pé. [Lineup](../roblox/src/server/Lineup.luau) entrega a dupla pronta. | Separar modo de locomoção e estado da fila. Reservar o par até o aceite e limpar o carro na transição para [ArenaRoom](../roblox/src/server/ArenaRoom.luau). |
| [Startup](../roblox/src/client/Startup.client.luau) aguarda o carro do jogador na cena. | Antes de ampliar a distância, testar [carregamento por proximidade](https://create.roblox.com/docs/workspace/streaming) em deslocamento rápido e ao assistir a uma partida distante. Separar os dados da interface das peças que podem sair da memória do cliente. |

## Público e negócio

A hipótese é que colecionadores gostem de exibir o que ganharam e que amigos tenham razões para ficar juntos entre rodadas. Quem entra pela destruição pode ir embora se precisar percorrer a cidade antes do primeiro impacto. Os [princípios de design do Roblox](https://create.roblox.com/docs/production/game-design/design-for-roblox) orientam facilitar tanto o acesso à diversão quanto a interação social. [Driving Empire](https://www.roblox.com/games/3351674303/Driving-Empire) é uma referência pública de combinação entre direção livre, personalização e encontros. Isso não demonstra procura por este jogo.

Nosso diferencial proposto é trazer as histórias do combate para a rua. Um para-choque comemorativo, uma pintura conquistada após a primeira vitória e o destaque no cinema ligam a arena à vida social. Primeiro observar se os pilotos exibem itens gratuitos. Se houver interesse, experimentar pinturas, rodas e decoração de garagem opcionais. Preservar gratuitamente a retirada segura, a fila, o acesso a amigos e a competitividade. Não projetar receita antes de medir interesse e retorno.

O primeiro teste compara a chegada atual com o bairro. Medir separadamente quem procura batalha rápida e quem quer explorar. Uma sessão longa esperando uma vaga é uma falha. Uma volta espontânea ao café com um amigo é sinal mais útil. Os [eventos de funil](https://create.roblox.com/docs/production/analytics/funnel-events) podem apoiar essa análise depois. O [roteiro](TESTES.md) descreve T18 a T21 e o [quadro](QUADRO.md) concentra as dependências.
