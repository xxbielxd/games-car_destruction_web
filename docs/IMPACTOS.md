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
