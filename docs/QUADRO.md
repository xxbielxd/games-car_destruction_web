# Quadro de desenvolvimento

**Última atualização em 26/12/2026.** Treino de impacto validado em Studio solo. Próximo passo — P3-01, criar dois bots e repetir T04 entre veículos móveis.

Cada caixa marcada exige evidência no [registro](REGISTRO.md). Para trabalho parcial, acrescentar “em andamento” ou “bloqueado” na linha com o passo restante. Os IDs T00–T09 remetem aos [roteiros de teste](TESTES.md). Dentro de cada fase, seguir a ordem indicada, salvo dependência explícita.

## P0 · Preparar o ambiente

- [x] P0-01 · Preservar os 56 arquivos versionados do protótipo sob `legacy/` com identidade de conteúdo verificada.
- [x] P0-02 · Documentar jogo, ambiente, testes, decisões, preferências, commits e retomada.
- [x] P0-03 · Conferir instalação e login no Studio, validar o ambiente diretamente na pista e registrar versões de ferramentas. T00, primeira parte.
- [x] P0-04 · Criar `roblox/`, mapeamento Rojo, pasta de build ignorada e executor de testes. Documentar comandos reais, comprovar falha e sucesso do executor e abrir Arena.rbxlx duas vezes. T00 completo.

## P1 · Primeira entrega dirigível após P0-04

- [x] P1-01 · Construir piso marcado, limites, cones, chassi e ponto de partida. Medir repouso e avanço real no servidor. T01.
- [ ] P1-02 · Ligar WASD, freio, ré, espaço, câmera e recuperação. Testar entrada, foco e reinício. T01 e T02. Restam perda de foco e recuperação de capotamento no Studio.
- [x] P1-03 · Entregar arquivo local e colher avaliação da volta no PC. Registrar valores de direção e corrigir falhas de controle antes do combate. T02.

## P2 · Primeiro impacto após P1

- [x] P2-01 · Implementar vida e cálculo puro de dano com limites e ângulos. T03.
- [x] P2-02 · Colocar alvo na pista, validar contatos no servidor e exibir vida e impacto. T03 e T04.
- [x] P2-03 · Resolver eliminações simultâneas e crédito único. Verificar contato prolongado e reinício. T04 no alvo fixo, empate e crédito cobertos em Luau. Repetir com bots em P3-01.

## P3 · Partida completa após P2

- [ ] P3-01 · Criar dois bots usando os comandos do jogador e rotina de recuperação. T04 e T05.
- [ ] P3-02 · Implementar fases da rodada, empate, espectador, placar e revanche. T05.
- [ ] P3-03 · Testar dois clientes, autoridade do servidor, saída e entrada tardia. T06.

## P4 · Fechamento do piloto após P3

- [ ] P4-01 · Montar pátio, rampa, obstáculos, nitro e blindagem. T02 e T07.
- [ ] P4-02 · Adicionar som, poeira, fumaça, peças e explosões com limpeza. T04 e T08.
- [ ] P4-03 · Entregar garagem, cores, estatísticas e Primeiro Abate. T08.
- [ ] P4-04 · Executar T00 a T09, registrar cinco partidas e avaliação no PC. Fechar apenas com os critérios do [plano](../PLANO.md) atendidos.

## Depois do piloto · propostas sem data

- [ ] E-01 · Medir capacidade em grupos crescentes até a meta de 12–20, registrar limites e avaliar dispositivos móveis.
- [ ] E-02 · Prototipar derby por pontos, equipes, sumô e ondas, um por vez.
- [ ] E-03 · Avaliar deformação, novas arenas, clima, trilha, controle de volume e gamepad.
- [ ] E-04 · Definir persistência, veículos, progressão e ranking com recuperação em falhas.
- [ ] E-05 · Avaliar cosméticos e passe sem vantagens competitivas após validar a diversão.
