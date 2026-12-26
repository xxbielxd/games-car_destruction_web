# Como acompanhar o jogo no Windows

## Preparar um novo PC

Para jogar as entregas locais, você precisa de uma conta Roblox e do **Roblox Studio**. O aplicativo Roblox Player sozinho não abre o projeto para desenvolvimento. Na inspeção de 26/12/2026, encontrei Git e Node, mas não localizei o Studio nos caminhos usuais nem o comando `rojo` no PATH. Nenhum programa foi instalado nesta etapa.

1. Acesse a [instalação oficial do Studio](https://create.roblox.com/docs/studio/setup), clique em **Download Studio**, execute `RobloxStudio.exe` e entre na sua conta no próprio programa.
2. Abra uma experiência nova com o modelo **Baseplate**. Abra os painéis **Explorer** e **Output** pelo menu de janelas do Studio.
3. Selecione **Test** e pressione **F5**. Você deve ver seu avatar sobre a base e conseguir andar com WASD. **Shift+F5** encerra. Feche a base sem publicar. Esse teste confirma apenas que o Studio está pronto.
4. Durante o desenvolvimento, deixe o Studio aberto. Para relatar falhas, envie o ID da tarefa, as teclas usadas, o que apareceu e os erros de Output. Uma captura curta ajuda a avaliar câmera e direção.

## Abrir uma entrega

O arquivo previsto é `C:\git\pessoal\games-car_destruction_web\roblox\build\Arena.rbxlx`. Gere o arquivo conforme abaixo. A primeira entrega de ambiente terá uma base de teste. O carro chega em P1.

- Abra o arquivo local pelo Studio. Use **Test / F5** para jogar. **Run / F8** simula sem inserir seu avatar e não serve para validar os controles do motorista.
- Para uma nova versão gerada em disco, pare o teste e reabra o arquivo atualizado. Não salve mudanças manuais sobre a cópia gerada. Informe os ajustes desejados para que entrem no código.
- A partir de P3, escolha **Server & Clients**, selecione **2 clientes** e pressione **F7**. Aguarde o servidor e as duas janelas. Alterne o foco para controlar um carro de cada vez. Compare o placar e a vida. Encerre as sessões com **End Session**. Veja os [modos de teste oficiais](https://create.roblox.com/docs/studio/testing-modes).

## Gerar no Windows x64

Na raiz do clone atualizado, use PowerShell. Na primeira vez, execute setup. Nas seguintes, basta build enquanto as versões não mudarem.

```powershell
.\roblox\setup.ps1
.\roblox\build.ps1
```

O setup baixa [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1) e [Luau 0.751](https://github.com/luau-lang/luau/releases/tag/0.751) para roblox/.tools e verifica SHA256 antes de extrair. O build roda os testes, compila os scripts e gera roblox/build/Arena.rbxlx. Só abra se o build terminar com sucesso. As duas pastas geradas ficam fora do Git. O Studio não exige plugin para abrir o arquivo.
