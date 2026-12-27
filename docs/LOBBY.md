# Cais 07 · encontro de pilotos

O avatar chega à praça com vista para o portal, o galpão solo e as avenidas. Um amigo pode ficar sentado no café conversando, outro fazer uma volta de teste e um terceiro procurar adversário. Assistir e jogar são escolhas. O ponto de encontro continua disponível durante o combate.

A [cidade](CIDADE.md) tem nove quadras e prédios próprios para garagem e partidas. O guia diferencia a versão jogável das próximas etapas.

## Referências e escolhas

- [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding) orienta chegar rapidamente à parte divertida. No cais, os mesmos destinos aparecem no cenário e nos atalhos. A volta de teste não é um tutorial obrigatório.
- [ProximityPrompt](https://create.roblox.com/docs/ui/proximity-prompts) associa ações à oficina e aos pontos de partida. [Seat](https://create.roblox.com/docs/reference/engine/classes/Seat) dá lugares para sentar no café. O [chat nativo](https://create.roblox.com/docs/chat/in-experience-text-chat) respeita a filtragem e as permissões de cada conta. Não criar um canal próprio para contornar as restrições de conversa.
- A [fronteira cliente-servidor](https://create.roblox.com/docs/scripting/security/client-server-boundary) vale também para comandos da interface. O servidor tem a lista dos presentes, confere o modo do piloto, a distância em ações físicas e o destinatário de cada convite. Nunca receber do cliente a posição de largada, o adversário vencedor ou a lista de pilotos.
- [Convites do Roblox](https://create.roblox.com/docs/production/promotion/invite-prompts) usam [SocialService](https://create.roblox.com/docs/reference/engine/classes/SocialService). Verificar a disponibilidade antes de exibir o seletor. [LaunchData](https://create.roblox.com/docs/reference/engine/classes/ExperienceInviteOptions) pode dar contexto na chegada. O convite para a experiência não dá acesso automático à partida privada. Quem criou a sala escolhe o rival e o convidado precisa aceitar.
- O [matchmaking da plataforma](https://create.roblox.com/docs/matchmaking) seleciona servidores. Nosso piloto faz duelos dentro do mesmo servidor. Escalar para outros servidores exige coordenar reservas, expirar a espera, impedir partidas duplicadas e recuperar falhas de viagem. A opção estudada combina [MemoryStoreQueue](https://create.roblox.com/docs/cloud-services/memory-stores/queue) e [TeleportService](https://create.roblox.com/docs/projects/teleport). O teste completo de teleporte exige um lugar publicado. Esta etapa local não publica nada.

## Fluxo do piloto

1. Andar, conversar e sentar com o piloto do jogo. O macacão e o capacete usam peças locais. O [Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid) controla o personagem R6 e [Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D) articula os membros e a porta do carro. Isso evita depender de malhas ou animações remotas para enxergar o piloto no Studio. Quem anda a pé e quem dirige compartilham ruas, calçadas e praça. As avenidas têm 48 studs de largura. O carro de passeio atravessa a posição de um pedestre sem empurrá-lo. A garagem exibe o Brasa GT e o Maré SUV. A porta abre no próprio veículo na vaga ou na rua. A física de direção é a do Pátio 07.
2. Escolher treino contra bots, fila pública 1×1, sala por convite ou assistir à disputa em andamento. Quem ainda procura um rival pode circular pela praça, ir ao café, retirar o carro e dirigir. A fila pode ser cancelada.
3. Uma única pista de combate por servidor. O primeiro par público que ficar completo ocupa uma vaga na ordem das partidas prontas. Um piloto sozinho na fila pública não bloqueia um treino ou uma dupla privada. Convites duram 30 s e não tiram o convidado da praça. A saída ou o cancelamento desfaz a reserva.
4. Quando a pista estiver disponível, os dois pilotos têm 20 s para confirmar com F. A decisão é independente do aceite do convite. Antes disso ninguém deixa a cidade. Uma recusa ou expiração mantém a ordem de quem confirmou na fila pública. A dupla privada se desfaz sem substituir o convidado. Os dois aceites iniciam a contagem assim que as animações das portas terminarem. Em solo, a largada preserva W, Enter e os ensaios do Studio. Depois do placar, devolver os avatares ao cais e liberar o Pátio para o próximo grupo.

## Onde experimentar

O Cais 07 tem 720 × 672 studs entre as barreiras externas. As nove quadras de 172 × 156 têm calçadas niveladas de 11 studs. Pode-se cruzar a praça por qualquer lado. Paredes e objetos sólidos permanecem físicos. Há 24 assentos em seis mesas, 24 vagas de retirada e dez vagas diante do cinema. As equipes do duelo continuam laranja e azul. Veja os [comandos no PC](PC.md).

O [quadro](QUADRO.md) acompanha o escopo. O [registro](REGISTRO.md) distingue o projeto das medições realizadas.
