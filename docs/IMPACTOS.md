# Como a Arena decide o resultado de uma batida

Pesquisa e calibração de 26/12/2026 para o chassi arcade da Arena. Os números em studs/s são parâmetros do piloto. Os estudos orientam o tipo de reação e a ordem de grandeza do tempo. As medições do jogo estão no [registro](REGISTRO.md), com procedimentos em [testes](TESTES.md).

## Por que os carros pareciam se repelir

O impulso devolvia até 18 studs/s a cada carro, mesmo quando chegavam de frente com a mesma massa e velocidade. Os bots ainda começavam uma manobra em ré no mesmo instante. Eram duas causas independentes.

Em veículos reais, uma parte da energia da colisão vai para deformação. Outra parte pode reaparecer como movimento de separação. [Howard, Bomar e Bare, SAE 931842](https://saemobilus.sae.org/papers/vehicle-restitution-response-low-velocity-collisions-931842) citam restituição na ordem de 0,1 para colisões médias e fortes e encontraram 0,2 a 0,4 nos ensaios de baixa velocidade do estudo. [Monson e Germane, SAE 1999-01-0097](https://saemobilus.sae.org/papers/determination-mechanisms-motor-vehicle-structural-restitution-crash-test-data-1999-01-0097) relacionam velocidade, deformação e restituição nos dados de testes da NHTSA. Esses trabalhos têm condições diferentes. Nenhum fornece uma constante universal para a Arena.

### O que entra no cálculo

1. [Contact](../roblox/src/server/Contact.luau) encontra o eixo de contato a partir das caixas orientadas dos dois chassis. Projeta a velocidade relativa sobre ele. Num raspão importa a parcela que aproxima as superfícies. Uma amostra de até 120 ms ajuda quando a replicação já mostra a desaceleração.
2. [Battle](../roblox/src/server/Battle.luau) calcula a velocidade comum nesse eixo pela média ponderada pelas massas. Com massas iguais e velocidades +75 e −75 o alvo é zero. A +75 e 0 é +37,5 antes de freio, atrito ou contato com a parede. A componente paralela ao contato fica livre.
3. [Impact](../roblox/src/shared/Impact.luau) acrescenta separação apenas fora do centro. Para aproximação v e excentricidade d entre 0 e 1, o acréscimo relativo vale `0,1 × d × v / (1 + (v / 40)²)`, no máximo 2 studs/s entre os dois. Cada carro recebe a fração correspondente à massa do outro. O braço de cada contato governa o giro. O controle recupera a aderência aos poucos.
4. Se o motor já resolveu a aproximação, aplicar apenas o impulso que falta evita somar uma segunda resposta. O limite de segurança é 95 studs/s por correção. O modelo respeita a velocidade de saída já obtida, inclusive por colisões com terceiros. Ver [impulsos em assemblies no Roblox](https://create.roblox.com/docs/physics/assemblies). O uso de contatos inelásticos para evitar oscilação também aparece na [documentação do Box2D](https://box2d.org/documentation/md_simulation.html), como referência de projeto.
5. [BotBrain](../roblox/src/shared/BotBrain.luau) espera 0,36 s no azul e 0,55 s no vermelho antes da manobra de saída numa frontal. A investida direta contra a porta ainda permite empurrar.

## Armadura do veículo

O servidor escolhe o perfil em [Combat.car](../roblox/src/shared/Combat.luau). Cada lado do contato tem seu próprio cálculo. Um carro pode acertar com a frente e receber pela lateral de outro rival no mesmo passo. A projeção da direção frontal sobre a normal voltada para o adversário identifica a zona.

| Região | Projeção | Resistência | Dano a 40 | Dano a partir de 80 |
|---|---|---:|---:|---:|
| Traseira | menor que −0,7 | 5 | 3 | 6 |
| Frente | maior que 0,7 | 3 | 5 | 10 |
| Laterais | de −0,7 a 0,7 inclusive | 1 | 15 | 30 |

Com menos de 10 studs/s de aproximação o custo é zero. Nos demais casos o dano é `arredondar(15 × mínimo(v / 40, 2) / resistência)`, limitado à vida restante. O arredondamento pode empatar danos muito pequenos. O perfil foi escolhido para premiar a manobra de proteger as portas e manter os valores de frente e lateral do piloto. É uma regra de jogo. A resistência não muda a massa, o deslocamento nem a chance de tombar. A queda no teto e a pressão contínua na parede são cobranças próprias.

### Como plugar um upgrade depois

Hoje jogador, bots e alvo usam `combat.car()`. Para um veículo melhorado, a garagem no servidor poderá passar `combat.car({front = 4, rear = 6, side = 2})` na criação e em cada reinício em Battle ou Training. O construtor valida `1 ≤ side < front < rear`, exige números finitos e congela uma cópia. Os dois lados compartilham a mesma resistência. O cliente recebe o resultado no painel. Não existe comando remoto de compra ou edição. Salvar perfis e equipar peças faz parte da progressão futura. A blindagem temporária de P4 é outro recurso.

## Arrasto durante a partida

No Studio solo, o jogador simula a direção em pista livre. Separar a simulação dos carros durante uma disputa fez o azul perder quase todo o deslocamento de P no ensaio Shift+H. A [documentação do Roblox sobre propriedade de rede](https://create.roblox.com/docs/physics/network-ownership) descreve a resposta mais rápida do controle local e a possibilidade de instabilidade com a física no servidor.

[Push.near](../roblox/src/shared/Push.luau) antecipa o contato entre os carros da arena por uma janela de 130 ms mais uma folga de 0,8 stud, limitada a 14 studs. Acelerar diretamente contra um rival a até 2 studs inclui a saída do repouso. [Driver](../roblox/src/server/Driver.server.luau) coloca os dois no servidor durante o contato, mantendo a entrada do jogador. Após 180 ms fora da condição, a direção volta ao cliente. Essa janela é de estabilidade. Ao parar de empurrar, a força e a contagem de pressão são interrompidas separadamente. Fora do Studio solo, a física continua no servidor.

## Como dar peso ao impacto

O estudo [Homogenization of Vehicle Fleet Frontal Crash Pulses](https://pmc.ncbi.nlm.nih.gov/articles/PMC3503406/) encontrou durações médias de 91,3 a 105,7 ms para três classes de automóveis em testes frontais a 56 km/h contra barreira rígida. O pulso medido é a desaceleração do veículo. Uma batida entre carros móveis e o balanço posterior da suspensão são fenômenos diferentes. Aproveitamos a escala de tempo para iniciar a reação visual rapidamente.

Em [BodyMotion](../roblox/src/client/BodyMotion.luau), a carroceria abaixa e inclina na direção atingida. O primeiro pico chega perto de 76 ms, seguido por uma oscilação menor. Em 0,85 s o deslocamento visual volta a zero. [Vehicle](../roblox/src/server/Vehicle.luau) separa rodas e carroceria em duas articulações sem massa. O servidor envia o evento BodyPulse quando confirma uma batida ou queda. Cada cliente anima as articulações na etapa PreSimulation, conforme a documentação de [Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D). Os volumes de colisão ficam no chassi.

## O que amassa

O servidor projeta o centro da faixa de contato no carro atingido. A frente tem três setores FL, FC e FR. A traseira usa BL, BC e BR. As portas esquerdas usam LF e LB e as direitas RF e RB. As letras referem-se ao ponto de vista do motorista. [PanelDamage](../roblox/src/shared/PanelDamage.luau) acumula em cada região o dano da pancada após a armadura, limitado a 12 por impacto. Pressão na parede e queda de teto descontam vida separadamente.

| Desgaste local | Estado | Efeito |
|---|---|---|
| 0–1 | Intacto | Forma e pintura originais |
| 2–11 | Marcado | Escurecimento e vinco leve |
| 12–25 | Amassado | Painel recua e a luz atingida apaga |
| 26 | Quebrado | Dobra mais profunda e desprendimento do acabamento |

O estágio replicado em cada articulação dirige [PanelView](../roblox/src/client/PanelView.luau). O acabamento solto é uma cópia visual local com gravidade, quique, duração de até 1,65 s e limite de 12 pedaços simultâneos. As peças não colidem nem participam de consultas de física. O chassi, o teto físico, a massa e a direção permanecem iguais. O piloto usa painéis rígidos articulados. Vidros quebráveis e deformação livre ficam para outra etapa.

## Quando duas rodas levantam e quando o carro vira

A [NHTSA, relatório sobre resistência ao capotamento, p. 48](https://www.nhtsa.gov/sites/nhtsa.gov/files/fmvss/RolloverResistance.pdf#page=48) descreve como uma guia ou o solo macio pode frear a deriva lateral com mais força que a aderência normal dos pneus. O [estudo SAE 2000-01-1649](https://saemobilus.sae.org/papers/friction-induced-rollover-lift-off-launch-2000-01-1649) distingue perda de controle, levantamento, transição e rolagem até o repouso. O tempo até perder o apoio depende da superfície e pode exceder várias vezes o contato da batida.

Na pista plana, o capotamento por pancada é uma assistência de jogo. [Rollover](../roblox/src/server/Rollover.luau) aproxima a mudança de velocidade lateral a partir da aproximação normal e da participação da massa do atacante. A direção da frente do atacante e o alinhamento lateral da vítima ponderam o resultado. A distância relativa da quina ao centro reduz o valor pelo fator `1 − 0,58 × desvio²`. Com freio de mão acionado o fator adicional é 0,74, uma aproximação de menor aderência. A conta exige o alvo perto do chão e em pé. O valor de dano fica fora desse cálculo.

| Situação com massas iguais | Resposta esperada |
|---|---|
| Frontal alinhada, mesmo em alta | Desaceleração e balanço longitudinal |
| Porta a 35 studs/s | Deslocamento e balanço curto |
| Porta a 75 studs/s | Inclinação temporária das rodas, sem tomar a direção do jogador |
| Quina a 96 studs/s, desvio de 0,7 | Mais giro horizontal, sem capotamento induzido |
| Porta central perpendicular a 96 studs/s | Giro assistido, queda de teto e recuperação |

Acima de 26 de severidade começa a inclinação visual, até 21°. A partir de 43, equivalente a 86 studs/s apenas no caso ideal com massas iguais, o servidor controla o carro inteiro. O giro dura de 0,82 a 1,08 s. A altura é estimada pelas projeções do chassi e do teto no piso. A câmera preserva o horizonte e acompanha uma parte da elevação. Uma queda custa até 6 pontos, uma única vez.

R pode ser solicitado durante o giro. A recuperação espera o pouso e mais 0,26 s de acomodação. Sozinho, o carro inicia a volta cerca de 3,5 s após o início do giro. O retorno usa uma curva suave de 0,94 s com velocidades limitadas. Se um obstáculo impedir o retorno por dois intervalos, há uma correção direta de emergência dentro da pista. Rever essa exceção, a altura do piso e a projeção dos volumes ao introduzir rampas ou outro chassi.
