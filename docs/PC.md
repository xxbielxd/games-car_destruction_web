# Como acompanhar o jogo no Windows

## Hoje — preparar o PC

Para jogar as entregas locais, você precisa de uma conta Roblox e do **Roblox Studio**. O aplicativo Roblox Player sozinho não abre o projeto para desenvolvimento. Na inspeção de 26/12/2026, encontrei Git e Node, mas não localizei o Studio nos caminhos usuais nem o comando `rojo` no PATH. Nenhum programa foi instalado nesta etapa.

1. Acesse a [instalação oficial do Studio](https://create.roblox.com/docs/studio/setup), clique em **Download Studio**, execute `RobloxStudio.exe` e entre na sua conta no próprio programa.
2. Abra uma experiência nova com o modelo **Baseplate**. Abra os painéis **Explorer** e **Output** pelo menu de janelas do Studio.
3. Selecione **Test** e pressione **F5**. Você deve ver seu avatar sobre a base e conseguir andar com WASD. **Shift+F5** encerra. Feche a base sem publicar. Esse teste confirma apenas que o Studio está pronto.
4. Durante o desenvolvimento, deixe o Studio aberto. Para relatar falhas, envie o ID da tarefa, as teclas usadas, o que apareceu e os erros de Output. Uma captura curta ajuda a avaliar câmera e direção.

## Quando P0-04 estiver pronto — abrir uma entrega

O arquivo previsto é `C:\git\pessoal\games-car_destruction_web\roblox\build\Arena.rbxlx`. **Ele ainda não existe.** A primeira entrega de ambiente terá uma base de teste. O carro chega em P1.

- Abra o arquivo local pelo Studio. Use **Test / F5** para jogar. **Run / F8** simula sem inserir seu avatar e não serve para validar os controles do motorista.
- Para uma nova versão gerada em disco, pare o teste e reabra o arquivo atualizado. Não salve mudanças manuais sobre a cópia gerada. Informe os ajustes desejados para que entrem no código.
- A partir de P3, escolha **Server & Clients**, selecione **2 clientes** e pressione **F7**. Aguarde o servidor e as duas janelas. Alterne o foco para controlar um carro de cada vez. Compare o placar e a vida. Encerre as sessões com **End Session**. Veja os [modos de teste oficiais](https://create.roblox.com/docs/studio/testing-modes).

## Para quem desenvolve — P0-03 e P0-04

Git e Rojo CLI serão usados na geração do lugar. Editor externo e plugin Rojo são opcionais para quem só quer jogar. O protótipo web, Docker e npm não participam deste fluxo.

1. Seguir a [instalação do Rojo](https://rojo.space/docs/v7/getting-started/installation/) para Windows, usando a versão estável da série 7 disponível nos [releases oficiais](https://github.com/rojo-rbx/rojo/releases). Extrair o executável e incluir a pasta no PATH do usuário. Reabrir o PowerShell e conferir `rojo --version`. Registrar e fixar a versão testada na implementação.
2. Após criar `roblox/default.project.json`, executar na raiz do repositório os comandos previstos abaixo. O primeiro gera uma pasta apenas se necessário. O segundo produz o arquivo para abrir sem plugin.

```powershell
New-Item -ItemType Directory -Force -Path .\roblox\build | Out-Null
rojo build .\roblox\default.project.json -o .\roblox\build\Arena.rbxlx
```

3. Para acompanhar mudanças ao vivo, fechar o Studio, executar `rojo plugin install` uma vez, reabrir o lugar e executar `rojo serve .\roblox\default.project.json`. No plugin Rojo, conectar ao endereço local mostrado no terminal, normalmente `localhost:34872`. Conferir a prévia antes de sincronizar. Usar somente o lugar de desenvolvimento. Manter o terminal aberto e reiniciar o teste após mudanças de inicialização. Desconectar e usar Ctrl+C para encerrar. [Guia de build e sincronização](https://rojo.space/docs/v7/getting-started/new-game/).
4. Se o comando não for encontrado, conferir `Get-Command rojo`. Se não atualizar, verificar o projeto selecionado, a conexão e o Output. Se o arquivo estiver ausente, conferir se o build terminou com sucesso. A entrega local em arquivo funciona sem o servidor de sincronização.

Testes com vários clientes consomem mais recursos. Anotar se uma queda de desempenho aparece também em Test solo. Não é preciso publicar o jogo para esses ensaios.
