# Cais 07 · encontro de pilotos

A primeira cena deve mostrar o avatar, o letreiro do clube, a oficina e o caminho até a partida. Um amigo pode ficar sentado no café conversando, outro fazer uma volta de teste e um terceiro procurar adversário. Assistir e jogar são escolhas. O ponto de encontro continua disponível durante o combate.

A [proposta de cidade](CIDADE.md) descreve como ampliar o bairro, retirar veículos pessoais no estacionamento e levar os modos de partida a edifícios distintos. Os comandos e dimensões desta página descrevem o piloto atual.

## Referências e escolhas

- [Onboarding](https://create.roblox.com/docs/production/game-design/onboarding) orienta chegar rapidamente à parte divertida. No cais, os mesmos destinos aparecem no cenário e nos atalhos. A volta de teste não é um tutorial obrigatório.
- [ProximityPrompt](https://create.roblox.com/docs/ui/proximity-prompts) associa ações à oficina e aos pontos de partida. [Seat](https://create.roblox.com/docs/reference/engine/classes/Seat) dá lugares para sentar no café. O [chat nativo](https://create.roblox.com/docs/chat/in-experience-text-chat) respeita a filtragem e as permissões de cada conta. Não criar um canal próprio para contornar as restrições de conversa.
- A [fronteira cliente-servidor](https://create.roblox.com/docs/scripting/security/client-server-boundary) vale também para comandos da interface. O servidor tem a lista dos presentes, confere o modo do piloto, a distância em ações físicas e o destinatário de cada convite. Nunca receber do cliente a posição de largada, o adversário vencedor ou a lista de pilotos.
- [Convites do Roblox](https://create.roblox.com/docs/production/promotion/invite-prompts) usam [SocialService](https://create.roblox.com/docs/reference/engine/classes/SocialService). Verificar a disponibilidade antes de exibir o seletor. [LaunchData](https://create.roblox.com/docs/reference/engine/classes/ExperienceInviteOptions) pode dar contexto na chegada. O convite para a experiência não dá acesso automático à partida privada. Quem criou a sala escolhe o rival e o convidado precisa aceitar.
- O [matchmaking da plataforma](https://create.roblox.com/docs/matchmaking) seleciona servidores. Nosso piloto faz duelos dentro do mesmo servidor. Escalar para outros servidores exige coordenar reservas, expirar a espera, impedir partidas duplicadas e recuperar falhas de viagem. A opção estudada combina [MemoryStoreQueue](https://create.roblox.com/docs/cloud-services/memory-stores/queue) e [TeleportService](https://create.roblox.com/docs/projects/teleport). O teste completo de teleporte exige um lugar publicado. Esta etapa local não publica nada.

## Fluxo do piloto

1. Andar, conversar e sentar com o piloto do jogo. O macacão e o capacete usam peças locais. O [Humanoid](https://create.roblox.com/docs/reference/engine/classes/Humanoid) controla o personagem R6 e [Motor6D](https://create.roblox.com/docs/reference/engine/classes/Motor6D) articula os membros e a porta do carro. Isso evita depender de malhas ou animações remotas para enxergar o piloto no Studio. Quem anda a pé e quem dirige compartilham ruas, calçadas e praça. As duas passagens entre as fachadas têm 13 studs de largura. O carro de passeio atravessa a posição de um pedestre sem empurrá-lo. A oficina atende a volta livre com entrada e saída animadas. A física de direção é a do Pátio 07.
2. Escolher treino contra bots, fila pública 1×1, sala por convite ou assistir à disputa em andamento. Quem ainda procura um rival pode circular pela praça. A fila pode ser cancelada.
3. Uma única pista de combate por servidor. O primeiro par público que ficar completo ocupa uma vaga na ordem das partidas prontas. Um piloto sozinho na fila pública não bloqueia um treino ou uma dupla privada. Convites duram 30 s e não tiram o convidado da praça. A saída ou o cancelamento desfaz a reserva.
4. A contagem do duelo inicia com os dois pilotos. Em solo, a largada preserva W, Enter e os ensaios do Studio. Depois do placar, devolver os avatares ao cais e liberar o Pátio para o próximo grupo.

## Onde experimentar

A praça mede 194 × 136 studs. O cais inteiro tem 336 × 276 studs entre as barreiras externas. Pode-se cruzar a praça por qualquer lado, inclusive pelas calçadas de 10 studs. Paredes e objetos sólidos permanecem físicos. Há 24 assentos em seis mesas e três boxes. O carro em exibição fica na oficina enquanto o veículo de teste usa a faixa correspondente. A devolução abre a porta no mesmo box e recupera a câmera a pé. A cor do box é temporária. As equipes do duelo continuam laranja e azul. Veja os [comandos no PC](PC.md).

O [quadro](QUADRO.md) acompanha o escopo. O [registro](REGISTRO.md) distingue o projeto das medições realizadas.
