# Preferências de projeto e padrões de trabalho

Este guia pode ser levado para outro repositório. As preferências abaixo foram expressas pelo responsável pelo projeto. As convenções operacionais são a forma adotada aqui para aplicá-las. Se uma preferência mudar, datar a alteração e registrar o motivo.

## Preferências que devem acompanhar o projeto

- **Continuidade entre conversas.** Outra pessoa ou agente deve conseguir retomar a tarefa lendo o repositório, sem depender do histórico do chat. Manter AGENTS.md vivo.
- **Planejamento antes da implementação.** Explicar em Markdown a ideia do produto, como se usa, o que entra no piloto e como evolui. Manter tarefas pequenas com caixas de seleção, ordem, dependências e próximo passo.
- **Decisões rastreáveis.** Registrar o que mudou, por quê, onde foi feito e como localizar a implementação. Distinguir propostas, decisões adotadas e resultados observados.
- **Teste a cada mudança.** Sempre verificar se os testes continuam passando, criar testes para funcionalidades novas e ajustar os existentes quando necessário. No jogo, incluir validação prática no PC.
- **Acompanhamento local.** Informar o que instalar, o que abrir, como executar, o que deve aparecer e como repetir o teste durante o desenvolvimento.
- **Commits organizados a cada alteração.** Separar mudanças independentes em commits próprios. Manter implementação, seus testes e documentação correspondente juntos quando descrevem a mesma mudança.
- **Preservação do histórico.** Neste projeto, a versão web em `legacy/` fica congelada para consulta.

## Convenções adotadas aqui

“Hardness” é o nome usado neste repositório para a rotina de continuidade descrita abaixo. Não há dependência de um produto externo com esse nome.

| Momento | Ação | Evidência |
|---|---|---|
| Retomar | Ler o guia, a tarefa ativa, a última sessão e o estado do Git. | Próximo ID identificado, alterações locais preservadas. |
| Planejar | Descrever o que será possível fazer e como comprovar. | Item com dependência, critério de aceite e teste. |
| Implementar | Fazer uma mudança verificável por vez. | Código, testes e mapa de arquivos atualizados. |
| Verificar | Rodar regressão, cenário relevante e revisão do diff. | Comando ou passos, resultado real, falhas e limitações. |
| Encerrar | Atualizar quadro, registro e guia quando relevante. Criar commit, fazer push e conferir o remoto. | Próxima ação explícita, histórico pesquisável e pendências visíveis. |

### Git

1. Conferir `git status --short --branch`, `git diff` e `git diff --cached`. Se houver mudanças de outra origem, preservá-las e isolar os arquivos ou trechos da tarefa.
2. Usar `git add -- caminho` ou `git add -p`, conferir `git diff --cached --check` e revisar o conteúdo. Evitar adicionar artefatos gerados, dados pessoais, credenciais ou alterações alheias.
3. Usar mensagens em português no formato `tipo(área): ação específica`. Exemplo futuro — `feat(veiculo): implementa frenagem e ré [P1-02]`. Usar `fix` para correções, `test` para cobertura independente, `docs` para documentação e `chore` para manutenção.
4. Conferir `git log -1 --oneline` e `git status --short`. Informar os hashes curtos e qualquer pendência na entrega. Um ID no assunto permite localizar o próprio commit sem editar o registro só para adicionar o hash. Exemplo — `git log --oneline --fixed-strings --grep="P1-02"`.
5. Preferência de 26/12/2026 — sempre executar `git push` após cada commit para continuar em outro PC. Confirmar o hash com `git ls-remote origin refs/heads/main` na main ou a referência da branch em uso. Ao trocar de máquina, conferir o estado e usar `git pull --ff-only` com a árvore limpa. Em divergência, preservar o histórico e informar o bloqueio se não for possível sincronizar com segurança. Nunca forçar push. Publicar no Roblox continua sendo uma ação separada.

### Modelos para reutilização

**Tarefa** — ID, resultado esperado, dependências, local de implementação, teste, critério de conclusão e bloqueio, se existir.

**Decisão** — ID, data, estado, contexto, escolha, motivo, consequência, caminhos afetados e condição para revisar. Ao substituir uma decisão, referenciar a anterior.

**Sessão** — data, IDs, objetivo, mudanças por caminho, testes executados e resultados, pendências, próximo passo reproduzível e referência Git.

**Entrega ao usuário** — o que já está disponível, onde abrir, como validar, o que ainda não foi testado e commits realizados.

Roblox, Rojo, regras de dano, nomes das pastas e metas de desempenho são escolhas deste projeto. Reavaliá-las ao usar o guia em outro contexto.
- Preferência de 26/12/2026 · Encerrar sessões e janelas de teste do próprio projeto que perderam a utilidade. Manter apenas a versão em avaliação aberta, preservando edições e outras aplicações.
- Preferência de 26/12/2026 · Durante o desenvolvimento da Arena, manter o Studio aberto e sincronizar o código via Rojo. Documentar uma forma de o jogador abrir e testar sozinho.
