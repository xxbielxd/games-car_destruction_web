# Quadro de desenvolvimento

**Última atualização em 27/12/2026.** Prioridade para o matchmaking de P4-06 e a integração de P5-04. A volta manual de P4-05 e P5-03 continua no roteiro. P4-02 aguarda avaliação de áudio no PC.

Cada caixa marcada exige evidência no [registro](REGISTRO.md). Para trabalho parcial, acrescentar “em andamento” ou “bloqueado” na linha com o passo restante. Os IDs T00–T21 remetem aos [roteiros de teste](TESTES.md). Dentro de cada fase, seguir a ordem indicada, salvo dependência explícita.

## P0 · Preparar o ambiente

- [x] P0-01 · Preservar os 56 arquivos versionados do protótipo sob `legacy/` com identidade de conteúdo verificada.
- [x] P0-02 · Documentar jogo, ambiente, testes, decisões, preferências, commits e retomada.
- [x] P0-03 · Conferir instalação e login no Studio, validar o ambiente diretamente na pista e registrar versões de ferramentas. T00, primeira parte.
- [x] P0-04 · Criar `roblox/`, mapeamento Rojo, pasta de build ignorada e executor de testes. Documentar comandos reais, comprovar falha e sucesso do executor e abrir Arena.rbxlx duas vezes. T00 completo.
- [x] P0-05 · Abrir Arena pelo atalho e sincronizar scripts via Rojo local. T00 com dois testes na mesma janela.

## P1 · Primeira entrega dirigível após P0-04

- [x] P1-01 · Construir piso marcado, limites, cones, chassi e ponto de partida. Medir repouso e avanço real no servidor. T01.
- [ ] P1-02 · Ligar WASD, freio, ré, espaço, câmera e recuperação. Testar entrada, foco e reinício. T01 e T02. Resta perda de foco no Studio. Recuperação validada em T13.
- [x] P1-03 · Entregar arquivo local e colher avaliação da volta no PC. Registrar valores de direção e corrigir falhas de controle antes do combate. T02.

## P2 · Primeiro impacto após P1

- [x] P2-01 · Implementar vida e cálculo puro de dano com limites e ângulos. T03.
- [x] P2-02 · Colocar alvo na pista, validar contatos no servidor e exibir vida e impacto. T03 e T04.
- [x] P2-03 · Resolver eliminações simultâneas e crédito único. Verificar contato prolongado e reinício. T04 no alvo fixo, empate e crédito cobertos em Luau. Repetir com bots em P3-01.

## P3 · Partida completa após P2

- [x] P3-01 · Criar dois bots usando os comandos do jogador e rotina de recuperação. T04 e T05.

### P3.1 · Física de combate após P3-01

- [x] P3.1-01 · Deslocamento, giro pelo ponto atingido e recuperação de aderência. T10 com porta, quinas, frente e traseira em duas velocidades.
- [x] P3.1-02 · Empurrar, arrastar, disputar espaço e escapar. T11 com os eixos de W e S no cliente, servidor, disputa Q e bots ativos. Empurrão repetido com dois clientes em T06.
- [x] P3.1-03 · Detectar prensagem e limitar dano por pressão na parede. T12.
- [x] P3.1-04 · Levantar rodas, capotar, estabilizar câmera e recuperar jogador e bots. T02 e T13.
- [x] P3.1-05 · Corrigir repulsão frontal e aplicar resistência por zona e veículo. T03 e T10.
- [x] P3.1-06 · Suspensão, capotamento por severidade e retorno gradual. T10 e T13 no Studio solo com medição da inclinação das rodas, retorno manual e automático.

### P3.2 · Destruição após P3.1

- [x] P3.2-01 · Acumular amassados em dez zonas e soltar peças sem alterar o chassi. T14 em E, reinício com N.
- [x] P3.2-02 · Som, tremor, faíscas, fumaça e destruição única com limpeza. T15 e efeitos de T08 no Studio solo. Conferir mixagem no PC e dois clientes em P4-02.

### Retomar a rodada após P3.2

- [x] P3-02 · Implementar fases da rodada, empate, espectador, placar e revanche. T05 solo, com cenários de vitória, eliminação e empate em 180 s. Repetir ao volante em P4-04.
- [x] P3-03 · Testar dois clientes, autoridade do servidor, saída e entrada tardia. T06 local em F7.

## P4 · Fechamento do piloto após P3

- [x] P4-01 · Pátio 07, rampas, caixas, ilhas, pressão, nitro e blindagem. T02, T12 e T13 em solo, T07 em solo e nas rotas do duelo local T06. Ver D32 a D36.
- [ ] P4-02 · Em andamento. Poeira, vida crítica e efeitos de impacto validados em solo e em dois clientes. T04, parte de efeitos de T08 e T15. Falta avaliar a mixagem no PC com G e B no treino plano e Y no pátio conforme T15. Ver D37 e D38.
- [ ] P4-05 · Em andamento. Em T16, caminhada, assento, animações de entrada e saída, reta e retorno do solo conferidos. Botão e tecla 6 mantêm a fila. Em D52, saída com e sem carro atrás da cadeira. D51 confirmou toques de A e D. Falta a curva contínua ao volante em direção livre.
- [ ] P4-06 · Em andamento. T17 passou em D53. Em T06, D54 confirmou vitória azul e retorno ao desconectar o laranja. Falta repetir a batida e chegada tardia pela Arena padrão com a confirmação.
- [ ] P4-03 · Completar garagem com cores, estatísticas e Primeiro Abate. T08.
- [ ] P4-04 · Executar T00 a T09 e T10 a T17, registrar cinco partidas e avaliação no PC. Fechar apenas com os critérios do [plano](../PLANO.md) atendidos.

## P5 · Cidade e garagem

- [x] P5-01 · Estudar circulação urbana, coleção, vagas seguras, locais sociais, partidas e interesse do público. Ver [cidade](CIDADE.md) e D43.
- [x] P5-02 · Coleção por sessão, 24 vagas e T18 em D47 a D49. Validados obstrução, falha de montagem, lotação com R, dois pedidos na mesma atualização e reuso da A12 após desconexão em F7.
- [x] P5-06 · Abrir o centro do cais, calçadas e becos a pé e de carro. T19 no cais inicial em F5 e F7, D44. Para reconhecer a cidade de D48, ver [Cais 07 no PC](PC.md#cais-07).
- [ ] P5-03 · Em andamento. Nove quadras e café em D48, via ocupada em F7 em D50, desempenho, piso e câmera em D51, varanda com dois jogadores em D52. Em T19 falta completar uma volta manual com A/D. Repetir a medição de memória em sessões longas com T09.
- [ ] P5-04 · Em andamento. D53 e D54 cobrem fila em movimento, respostas, prazo, disputa pelo prédio, retorno, Clube e espectador no cinema. Em T20, corrigir visibilidade do telão e distinguir espectadores de pilotos. Conferir vagas e garagem pelo mapa. Acompanhar T06 em P4-06.
- [ ] P5-05 · Após P5-04, comparar o bairro com o cais atual antes de ampliar a cidade ou testar receita. T21.

## Depois do piloto · propostas sem data

- [ ] E-01 · Medir capacidade em grupos crescentes até a meta de 12–20, registrar limites e avaliar dispositivos móveis.
- [ ] E-02 · Prototipar derby por pontos, equipes, sumô e ondas, um por vez.
- [ ] E-03 · Avaliar deformação livre e danos mecânicos, novas arenas, clima, trilha, controle de volume e gamepad.
- [ ] E-04 · Definir persistência, veículos, progressão e ranking com recuperação em falhas.
- [ ] E-05 · Avaliar cosméticos e passe sem vantagens competitivas após validar a diversão.
- [ ] E-06 · Avaliar convites pelo aplicativo Roblox em experiência publicada autorizada e planejar fila entre servidores. Ver [Cais 07](LOBBY.md).
