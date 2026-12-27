# Car Destruction Arena — plano de desenvolvimento

**Nome provisório · Roblox · PC primeiro · partidas de 3 minutos como hipótese inicial**

A ideia é vencer pelo jeito de dirigir. Um carro leve o suficiente para fazer uma curva fechada precisa ter peso quando acerta uma porta. Quem protege a lateral e escolhe bem o momento de acelerar deve levar vantagem sobre quem só mantém o acelerador pressionado.

## Como seria uma partida

O ponto de encontro é o [Cais 07](docs/LOBBY.md). Você começa a pé, pode conversar no café, pegar um carro para circular pelas calçadas, praça e ruas ou entrar no Pátio 07. O piloto compartilha uma arena de combate por servidor e mantém uma fila para quem quiser disputar um duelo.

Você escolhe a cor do carro e entra em uma arena de sucata. Na contagem regressiva, enxerga duas rotas. Pelo centro, uma rampa dá acesso ao nitro. Por fora, uma curva larga permite ganhar velocidade para atingir de lado quem disputou o centro. Você acerta um rival, vê o para-choque se soltar e perde parte da própria blindagem. Quando começa a sair fumaça do capô, precisa decidir se busca proteção ou tenta terminar a luta.

Vence o último carro com vida. Se for eliminado, você acompanha os sobreviventes e pode jogar a rodada seguinte sem reabrir a experiência.

## Evolução proposta para o cais

Na [proposta de cidade](docs/CIDADE.md), cada pessoa pode colecionar veículos, chamar um deles em uma vaga livre, dirigir pelas ruas e descer perto dos destinos. Café, cinema e edifícios de partida compartilham um bairro. Os atalhos preservam a entrada rápida no combate. P5 descreve a hipótese e os testes previstos. O piloto de nove quadras oferece dois modelos por sessão, 24 vagas, retirada e saída na rua. A confirmação de dupla ao volante e a coleção permanente são etapas posteriores.

## O que entra no piloto

| Sistema | Comportamento proposto | Entrega |
|---|---|---|
| Direção arcade | W acelera, S freia e depois engata ré, A/D esterçam, espaço aciona freio de mão. Câmera traseira com órbita no botão direito e recentralização. Recuperar carro capotado quando imobilizado. | P1 |
| Arena | Pista plana com marcações de distância, depois pátio cercado, duas rotas, rampa baixa, barreiras e obstáculos quebráveis. Posições iniciais separadas e voltadas para a arena. | P1–P4 |
| Combate | Vida, dano por direção e velocidade, colisão entre quaisquer carros, destruição e atribuição de abate. | P2 |
| Oponentes | Um jogador contra dois bots ou dois jogadores locais em clientes separados. Bots procuram flancos, erram ocasionalmente e dão ré se ficarem presos. | P3 |
| Rodada | Último sobrevivente, cronômetro, placar, modo espectador e revanche. | P3 |
| Física de combate | Deslocamento, giro, arrasto, disputa, prensagem e capotamento recuperável. | P3.1 |
| Destruição localizada | Amassados por região, peças e sinais visuais e sonoros de impacto. | P3.2 |
| Acabamento | Poeira ao derrapar, ajuste dos efeitos em dois clientes e aviso de vida baixa. | P4 |
| Recursos | Shift usa nitro com carga limitada. Um coletável recupera carga e outro concede blindagem temporária. Indicadores de carga e duração. | P4 |
| Garagem e progresso | Três cores, prévia do carro, estatísticas da sessão e conquista Primeiro Abate. | P4 |
| Lobby | Praça social, oficina com acesso ao carro, volta livre, fila pública e duelo por convite. | P4 |

**Critério de saída do piloto** — jogar uma partida completa sozinho e outra com dois clientes, reconhecer o motivo do dano, ver o mesmo resultado em todas as telas e iniciar a próxima partida sem resíduos. Os testes de estabilidade e a avaliação de dirigibilidade estão em [Testes](docs/TESTES.md).

## Regras para o primeiro balanceamento

Valores iniciais para experimentar. Registrar cada ajuste com o cenário de teste e a sensação ao volante.

- Cada carro começa com **200 de vida**. A 40 studs/s de aproximação perde 3 pela traseira, 5 pela frente ou 15 pela lateral. O perfil individual começa igual para todos. Ver [pesquisa e armadura](docs/IMPACTOS.md).
- O servidor calcula a velocidade de aproximação na direção do impacto antes da resposta física. Abaixo de 10 studs/s não há dano. A partir daí, multiplicar o dano de referência pela velocidade dividida por 40, limitar o multiplicador a 2 e arredondar para o inteiro mais próximo. Projetar a frente de cada carro na normal de contato voltada para o outro. Acima de 0,7 é frente, abaixo de −0,7 é traseira e o restante é lateral.
- Contato contínuo conta uma vez por par. Para repetir, exigir separação e intervalo mínimo de 0,5 s desde o último impacto. Rodas e carroceria não podem multiplicar o evento. Paredes começam sem dano. Resolver danos simultâneos antes de declarar vitória.
- Blindagem absorve até 20 pontos por 10 s. Nova coleta renova a proteção sem empilhar. Nitro dá um impulso de 2 s por carga, no máximo uma carga. O servidor decide quem pegou o item e quando ele reaparece.
- No Pátio 07 os pilotos começam sem itens. Nitro central azul, reposição em 12 s, limite temporário de 132 studs/s. Frear, engatar ré ou capotar cancela o impulso. Escudos verdes a leste e oeste, reposição individual em 15 s. Primeiro aplicar a resistência da região, depois a blindagem e só então descontar vida. Blindagem também absorve prensagem e queda. O dano físico que chega à carroceria acompanha a vida perdida.
- A zona de coleta tem raio de 7 studs. Ganha quem entrar primeiro. Se entrarem no mesmo passo, vale a menor distância ao centro e, em igualdade exata, prioridade rotativa. Ficar parado no ponto não repete a coleta. Bots seguem as mesmas regras.
- A 30% de vida, o painel mostra um aviso e aparece fumaça. Ao zerar, desativar os controles, remover a colisão da carcaça e creditar o abate uma única vez ao adversário responsável pelo golpe final. Peças descartadas são efeitos locais temporários.
- Fluxo da rodada — cais → escolha da partida → contagem de 3 s → disputa → resultado por 8 s → cais. Sem renascimento na disputa. Quem chega durante o combate pode ficar na praça ou assistir. Se o tempo acabar, vence quem tiver mais vida, depois mais abates. Igualdade completa ou destruição simultânea dos últimos carros resulta em empate. Se todos saírem, encerrar e limpar a arena.
- No solo, o piloto vai do cais à linha de largada com dois bots. W ou Enter inicia a contagem. O limite da disputa é 180 s. Após a eliminação, A e D alternam os rivais. N cancela o teste inteiro e volta à espera. O placar informa o critério da vitória, a vida restante e os abates de cada piloto.
- No duelo local, o laranja e o azul substituem a formação solo. A fila pública ou o aceite de convite forma a dupla. Os pilotos podem dirigir enquanto aguardam e têm 20 s para confirmar quando o Pátio fica livre. Só após os dois aceites o servidor guarda os carros urbanos. Uma saída após iniciar a contagem concede a vitória ao outro piloto. O resultado fica visível por oito segundos e a arena recebe o próximo grupo pronto. R só desvira, sem teletransporte livre. A entrada tardia permite ver a disputa sem mudar quem já estava jogando.

## Como vamos construir

O repositório será a fonte dos scripts e da arena inicial, reproduzível com Rojo. Os caminhos abaixo são planejados. O [registro](docs/REGISTRO.md) distingue o que já existe.

| Local previsto | Responsabilidade | Onde observar no Studio |
|---|---|---|
| `roblox/default.project.json` | Mapeamento do projeto e serviços | Explorer |
| `roblox/src/shared/` | Configuração, funções puras de dano e regras de rodada | ReplicatedStorage |
| `roblox/src/server/` | Criação da arena e carros, física, validação, bots, itens e partida | ServerScriptService |
| `roblox/src/client/` | Entrada, câmera, HUD, garagem, som e efeitos | StarterPlayerScripts |
| `roblox/tests/` | Testes Luau e cenários de integração separados da distribuição | Executor local e lugar de teste |
| `roblox/build/` | Lugares gerados, ignorados pelo Git | Arquivo aberto no Studio |

Começar com chassi simples, rodas visuais e forças controladas. Medir aceleração, frenagem, estabilidade e atraso antes de decidir sobre suspensão independente. Usar o mesmo contrato de direção para bots e pessoas. Começar com física sob controle do servidor para ter uma referência de consistência. Se a resposta for lenta, comparar alternativas de propriedade de rede e registrar a escolha.

O cliente envia intenção de direção e ações. O servidor valida motorista, limites, frequência e fase da partida. Vida, abates, itens e vitória são calculados pelo servidor. Cada rodada recebe um identificador para descartar eventos atrasados. O cliente exibe o estado confirmado. Manter diagnóstico de velocidade, contato, dano e ID da rodada apenas em desenvolvimento.

## Combate antes de placar e multiplayer

Depois dos dois bots, validar P3.1 e P3.2 em solo antes de retomar P3-02 e P3-03. A direção arcade aprovada continua sendo a referência fora das colisões. A meta é conseguir tirar um rival da trajetória pela escolha do ponto de ataque e ainda ter como escapar quando se é atingido.

### P3.1 · Física de combate

1. **Batida.** Comparar velocidade de aproximação, direção e região atingida. Uma frontal reduz o avanço de ambos, uma traseira impulsiona para a frente, uma lateral desloca e uma pancada na quina provoca giro. Raspões devem permitir continuar a manobra. Recuperar aderência progressivamente.
2. **Arrasto.** Manter o acelerador contra a porta do rival deve empurrá-lo. Lado a lado, disputar espaço sem colar os veículos. Peso, tração, potência, freio de mão e rodas apoiadas determinam quem cede. Dar ré, virar ou soltar o acelerador permite romper o contato. Ensinar os bots a sustentar uma investida e escapar de bloqueios.
3. **Prensagem.** Separar o dano único da pancada de eventual dano periódico limitado pelo servidor. Exigir esforço sustentado contra uma barreira, avisar a vítima e interromper ao aliviar a pressão. Encostar parado não causa dano.
4. **Capotamento.** Escalonar balanço, duas rodas no ar e tombamento conforme a [severidade do impacto](docs/IMPACTOS.md). Usar retorno gradual com R ou automático, horizonte estável e dano único de aterrissagem. Validar também nos bots. Rever subida sobre outro carro, obstáculos e apoio ao criar rampas.

### P3.2 · Destruição visual e som

Usar dez regiões independentes na carroceria visual, três na frente, duas de cada lado e três atrás. Progredir de intacta para marcada, amassada e quebrada por dano local. Começar por painéis e para-choques, depois capô, portas, faróis e vidros. Manter o chassi físico previsível. O servidor confirma região e estágio, o cliente apresenta as mudanças. Reservar deformação livre da malha e penalidades mecânicas para experimentos posteriores.

Combinar som de metal, pneus arrastando, faíscas, fragmentos, fumaça e um tremor curto proporcional à batida. Manter a pista legível. Uma eliminação gera uma única destruição final. Limitar detritos e remover efeitos ao reiniciar. Medir desempenho antes de ampliar o número de carros.

## Depois do piloto

A meta de **12 a 20 participantes** depende de medições com grupos crescentes. Dois clientes locais servem para verificar consistência. A capacidade precisa de testes em condições reais antes de anunciar esse limite.

| Expansão | Experimento |
|---|---|
| Modos | Derby por abates com renascimento, equipes, sumô em plataforma e sobrevivência por ondas de bots. Testar um por vez com a mesma base de carros. |
| Destruição | Avaliar EditableMesh, dano mecânico progressivo em motor, rodas, pneus, suspensão, direção e radiador, obstáculos móveis e armadilhas sinalizadas. Medir custo e manter o carro controlável. |
| Progressão | Garagem persistente, novos veículos, melhorias com vantagens e custos equivalentes, níveis, ranking e conquistas. Testar falhas de salvamento antes de liberar. |
| Apresentação | Clima dinâmico, trilha adaptativa original, volume, novas arenas, controles de toque e gamepad. |
| Receita opcional | Pinturas, rodas, efeitos de nitro e destruição, garagem VIP cosmética e passe de temporada. Sem vender dano, vida ou vantagem competitiva. |

A ordem de implementação, as dependências e os itens pendentes ficam no [quadro](docs/QUADRO.md).
