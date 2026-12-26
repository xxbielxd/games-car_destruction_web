# Car Destruction Arena — plano de desenvolvimento

**Nome provisório · Roblox · PC primeiro · partidas de 3 minutos como hipótese inicial**

A ideia é vencer pelo jeito de dirigir. Um carro leve o suficiente para fazer uma curva fechada precisa ter peso quando acerta uma porta. Quem protege a lateral e escolhe bem o momento de acelerar deve levar vantagem sobre quem só mantém o acelerador pressionado.

## Como seria uma partida

Você escolhe a cor do carro e entra em uma arena de sucata. Na contagem regressiva, enxerga duas rotas. Pelo centro, uma rampa dá acesso ao nitro. Por fora, uma curva larga permite ganhar velocidade para atingir de lado quem disputou o centro. Você acerta um rival, vê o para-choque se soltar e perde parte da própria blindagem. Quando começa a sair fumaça do capô, precisa decidir se busca proteção ou tenta terminar a luta.

Vence o último carro com vida. Se for eliminado, você acompanha os sobreviventes e pode jogar a rodada seguinte sem reabrir a experiência.

## O que entra no piloto

| Sistema | Comportamento proposto | Entrega |
|---|---|---|
| Direção arcade | W acelera, S freia e depois engata ré, A/D esterçam, espaço aciona freio de mão. Câmera traseira com órbita no botão direito e recentralização. Recuperar carro capotado quando imobilizado. | P1 |
| Arena | Pista plana com marcações de distância, depois pátio cercado, duas rotas, rampa baixa, barreiras e obstáculos quebráveis. Posições iniciais separadas e voltadas para a arena. | P1–P4 |
| Combate | Vida, dano por direção e velocidade, colisão entre quaisquer carros, destruição e atribuição de abate. | P2 |
| Oponentes | Um jogador contra dois bots ou dois jogadores locais em clientes separados. Bots procuram flancos, erram ocasionalmente e dão ré se ficarem presos. | P3 |
| Rodada | Último sobrevivente, cronômetro, placar, modo espectador e revanche. | P3 |
| Impacto visual e sonoro | Poeira ao derrapar, batida proporcional ao impacto, fumaça, peças soltas, explosão única e aviso de vida baixa. | P4 |
| Recursos | Shift usa nitro com carga limitada. Um coletável recupera carga e outro concede blindagem temporária. Indicadores de carga e duração. | P4 |
| Garagem e progresso | Três cores, prévia do carro, estatísticas da sessão e conquista Primeiro Abate. | P4 |

**Critério de saída do piloto** — jogar uma partida completa sozinho e outra com dois clientes, reconhecer o motivo do dano, ver o mesmo resultado em todas as telas e iniciar a próxima partida sem resíduos. Os testes de estabilidade e a avaliação de dirigibilidade estão em [Testes](docs/TESTES.md).

## Regras para o primeiro balanceamento

Valores iniciais para experimentar. Registrar cada ajuste com o cenário de teste e a sensação ao volante.

- Cada carro começa com **200 de vida**. A frente é reforçada. Em uma colisão perpendicular de referência, o atacante perde 5 de vida pela frente e o alvo perde 15 pela lateral. A traseira começa com o mesmo risco da lateral. Esses valores vêm do protótipo.
- O servidor calcula a velocidade de aproximação na direção do impacto antes da resposta física. Abaixo de 10 studs/s não há dano. A partir daí, multiplicar o dano de referência pela velocidade dividida por 40, limitar o multiplicador a 2 e arredondar para o inteiro mais próximo. Usar o ângulo de cada carro separadamente. Frente quando o produto escalar entre direção frontal e direção normalizada ao ponto de impacto for maior que 0,7.
- Contato contínuo conta uma vez por par. Para repetir, exigir separação e intervalo mínimo de 0,5 s desde o último impacto. Rodas e carroceria não podem multiplicar o evento. Paredes começam sem dano. Resolver danos simultâneos antes de declarar vitória.
- Blindagem absorve até 20 pontos por 10 s. Nova coleta renova a proteção sem empilhar. Nitro dá um impulso de 2 s por carga, no máximo uma carga. O servidor decide quem pegou o item e quando ele reaparece.
- A 30% de vida, o painel mostra um aviso e aparece fumaça. Ao zerar, desativar os controles, remover a colisão da carcaça e creditar o abate uma única vez ao adversário responsável pelo golpe final. Peças descartadas são efeitos locais temporários.
- Fluxo da rodada — garagem → contagem de 3 s → disputa → resultado por 8 s → garagem. Sem renascimento na disputa. Entrada tardia leva ao espectador. Se o tempo acabar, vence quem tiver mais vida, depois mais abates. Igualdade completa ou destruição simultânea dos últimos carros resulta em empate. Se todos saírem, encerrar e limpar a arena.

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

## Depois do piloto

A meta de **12 a 20 participantes** depende de medições com grupos crescentes. Dois clientes locais servem para verificar consistência. A capacidade precisa de testes em condições reais antes de anunciar esse limite.

| Expansão | Experimento |
|---|---|
| Modos | Derby por abates com renascimento, equipes, sumô em plataforma e sobrevivência por ondas de bots. Testar um por vez com a mesma base de carros. |
| Destruição | Painéis amassados por estágios, portas e rodas desprendíveis, obstáculos móveis e armadilhas sinalizadas. Medir custo e manter o carro controlável. |
| Progressão | Garagem persistente, novos veículos, melhorias com vantagens e custos equivalentes, níveis, ranking e conquistas. Testar falhas de salvamento antes de liberar. |
| Apresentação | Clima dinâmico, trilha adaptativa original, volume, novas arenas, controles de toque e gamepad. |
| Receita opcional | Pinturas, rodas, efeitos de nitro e destruição, garagem VIP cosmética e passe de temporada. Sem vender dano, vida ou vantagem competitiva. |

A ordem de implementação, as dependências e os itens pendentes ficam no [quadro](docs/QUADRO.md).
