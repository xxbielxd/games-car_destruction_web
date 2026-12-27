# Como acompanhar o jogo no Windows

## Abrir com sincronização ao vivo

1. No Explorador de Arquivos, abra a pasta do projeto e dê dois cliques em **[Abrir Arena.cmd](../Abrir%20Arena.cmd)**. Neste PC ela fica em C:\git\pessoal\games-car_destruction_web. O inicializador usa o Windows PowerShell, prepara ferramentas ausentes, instala o plugin local se necessário e gera Arena.rbxlx se faltar.
2. Deixe a janela do Rojo aberta enquanto desenvolve. Se já existir um servidor desta Arena, o atalho o reutiliza. O servidor escuta apenas neste computador, em 127.0.0.1 na porta 34872.
3. No Studio, confira o título **Arena.rbxlx**. Clique em **Connect** quando aparecer o aviso do projeto **Arena**. Sem aviso, abra **Plugins → Rojo**, confira **localhost** e **34872** e clique em **Connect**. Se aparecer **Confirm sync**, confira as diferenças e use **Accept** para o projeto correto. Em caso de alterações manuais que queira preservar, cancele e salve uma cópia separada antes de sincronizar.
4. **F5** abre o cais. Escolha **1 · Solo**, clique na pista e pressione W ou Enter para jogar contra bots. **Shift+F5** volta ao editor. O piso sozinho é normal no editor. Para receber mudanças, mantenha o Studio no editor com Rojo conectado. Depois de salvar os scripts no disco, pressione F5 novamente para executar a nova versão.
5. Para encerrar, pare o teste, desconecte no plugin e feche a janela do servidor iniciada pelo atalho. Na próxima sessão, repita a partir do primeiro passo.

O fluxo vai do código em roblox/src para o Studio. Edições no Studio não voltam automaticamente ao Git. O arquivo em build é uma cópia gerada e pode estar desatualizado até conectar. Para jogar sem sincronização, gere uma entrega pelo procedimento abaixo. O atalho usa a Arena padrão. Não conecte o projeto Arena à variante Raycer.

Se o plugin não aparecer após a primeira instalação, reinicie o Studio uma vez. Se a porta estiver ocupada por outro projeto, encerre o servidor desse projeto antes de tentar novamente. Para verificar a instalação com o servidor ativo, execute .\roblox\dev.ps1 -Check na raiz. Consulte o [guia de sincronização do Rojo](https://rojo.space/docs/v7/getting-started/new-game/).

## Cais 07

**Como reconhecer a cidade.** Em **Arena.rbxlx**, F5 começa a pé no Cais 07. Procure o mapa de nove quadras à esquerda, o portal com as placas Garagem, Solo e Duelo e o círculo laranja e turquesa no chão. Clique em uma quadra para ver a direção e a distância até a entrada. Clique de novo para desmarcar. M esconde ou mostra o mapa. A seta continua visível com o mapa recolhido. Com o destino marcado, você pode dirigir até ele. Se estiver a pé, **Ir à entrada** coloca só o piloto perto do terminal, mantendo o carro onde estava. Levante da mesa antes de usar esse atalho.

Se aparecerem os três boxes antigos e o café ao lado dos terminais, pare com Shift+F5, confira o título e a conexão do Rojo acima e reinicie com F5. Para abrir sem Rojo em outro PC, siga o procedimento de build abaixo. No Pátio 07 com bots, use **Voltar ao cais**.

Use WASD para andar. Pressione E no terminal de Solo, Duelo ou Amigos, no balcão do Café ou na bilheteria do Cine 07. Na garagem, no estacionamento e perto do próprio carro, um toque em E também basta. Os botões na tela e as teclas numéricas funcionam mesmo à distância.

- **1** abre a largada contra os bots. **2** procura um rival neste servidor, a pé ou ao volante. Enquanto aguarda, você pode andar, conversar, sentar, retirar e dirigir seu carro. Backspace ou **Sair da fila** cancela a busca. Use E para descer sem sair da fila.
- **3** cria uma sala. Escolha um piloto disponível, inclusive ao volante. Ele tem 30 s para aceitar o convite com F ou recusar. No Studio, teste com outro cliente local. O seletor de amigos da plataforma exige disponibilidade na experiência publicada.
- **Duelo encontrado** aparece nos dois modos quando a pista fica livre. Cada piloto tem 20 s para confirmar com **F** ou recusar com Backspace. Quem aceitou o convite também confirma a largada. A fila pública preserva o lugar de quem confirmou se o outro piloto desistir ou deixar o prazo acabar. Uma dupla privada desfeita não recebe um rival aleatório. Os carros da cidade ficam com os pilotos até as duas confirmações.
- **G** alterna Brasa GT e Maré SUV. **4** chama o modelo selecionado, coloca o carro em uma vaga livre e embarca o piloto. Também é possível escolher nos expositores da garagem com E. O aviso indica a vaga inicial, por exemplo A12. Use WASD, Espaço para o freio de mão e R para retornar a uma vaga livre.
- **E** desce ao lado do carro. Um P marca a posição dele no mapa. **4** retorna ao mesmo carro de qualquer ponto. De perto, pressione E no veículo. **G** a pé guarda o carro estacionado. Depois use G novamente para trocar. Entrar em partida guarda o veículo urbano e mantém o modelo escolhido.
- **P** e **L** ao volante no Studio iniciam passeios automáticos da rua da garagem até o Cine 07, pela praça ou pela orla. Solte WASD e Espaço. Aguarde cerca de 20 segundos. Dirigir ou frear interrompe o passeio. Se outro carro bloquear o caminho, o seu freia e espera até três segundos. Com **VIA OCUPADA**, assuma o volante ou repita a rota quando a rua liberar. **T** testa a reta.
- **U no cais** demonstra a abertura do centro no Studio. A pé na chegada, caminha até a faixa na rua. Ao volante, atravessa a praça, percorre a avenida leste e freia contra a fachada do café. Em F7 com dois clientes, deixe o outro piloto a pé na chegada para esse percurso. Se ele usar 6 para sentar na mesa do café, U passa a testar a aproximação da cadeira. Para dirigir por conta própria, use WASD. Nenhuma calçada exige passagem pela faixa. Em outros modos do jogo, U mantém a função anterior.
- **5** permite assistir quando a disputa está em andamento. **6** caminha do centro até uma mesa. Para sair da cadeira, clique em **Levantar** ou pressione 6 outra vez. Se um carro estiver atrás da cadeira, o piloto procura espaço na lateral. Se todas as saídas estiverem ocupadas, espere o caminho abrir e tente outra vez. A conversa usa o chat do Roblox conforme as permissões da conta.
- **Voltar ao cais** ou Backspace sai do combate. Abandonar um duelo depois de iniciar a contagem concede a vitória ao rival.

## Combate solo com dois bots

No **Pátio 07**, acelere reto pela rampa azul. Quando o indicador à esquerda do velocímetro mostrar **SHIFT**, aperte Shift uma vez para disparar o nitro. Nas rotas por fora procure os escudos verdes. A blindagem entra na coleta e o medidor da direita mostra pontos e tempo. Para treinar sem perseguição use Shift+V antes da largada. N reinicia. Espere um segundo entre ensaios.

Para testar os itens em sequência no Studio solo, pressione **T** na largada do pátio. Aguarde o aviso **PRESSIONE SHIFT**, toque Shift e solte. A demonstração posiciona o carro junto aos itens e mede a disputa, o impulso, o dano, a renovação e o fim da proteção. Use N para sair. No treino plano M, T continua medindo aceleração.

Na largada do Pátio 07, G testa a travessia das rampas. Shift+G provoca uma capotagem na plataforma. N volta à largada. Com M você volta à pista plana e G continua testando a derrapagem.

Quando a traseira escapar, cada pneu em contato com a pista deixa uma marca e levanta poeira. Com 60 de vida ou menos, o motor solta fumaça e aparece **VIDA CRÍTICA** com os pontos restantes. A proteção verde absorve o próximo dano, mas não recupera esses pontos.

B testa uma caixa de madeira e Shift+B uma ilha de concreto. Fora dos ensaios, acerte a caixa a partir de 22 studs/s de aproximação para abrir passagem. As caixas reaparecem na próxima rodada. No treino plano B continua sendo a batida no alvo.

Para ver o dano de prensagem, use **Shift+Q** antes da largada. Seu carro empurra o azul contra uma ilha e dá ré. Compare com **V** no muro externo. O aviso de pressão deve sumir quando os carros se separam. Q sozinho continua testando a disputa lado a lado.

Abra Arena.rbxlx em Test solo (F5) e escolha 1. Clique na pista e segure **W** para sair assim que aparecer VAI ou pressione **Enter** para começar parado. Os três pilotos aguardam a contagem de três segundos. Você é o carro laranja. O azul persegue e o vermelho tenta antecipar a trajetória. Os dois podem disputar entre si. O painel mostra tempo, vida e último impacto.

O último carro vivo vence. Após três minutos, a maior vida decide. Se necessário, vence quem tiver mais abates. Igualdade nos dois critérios ou destruição conjunta dos últimos carros dá empate. Se seu carro for eliminado, **A** acompanha o azul e **D** acompanha o vermelho até a decisão. O placar permanece por oito segundos e volta ao cais. Para começar outra partida use 1 e depois W ou Enter.

- WASD dirige, espaço aciona o freio de mão e C alterna a câmera.
- N cancela a partida inteira e volta à largada com três carros e 200 pontos de vida para cada um. R reposiciona o carro vivo preservando o dano. R não permite voltar depois da eliminação.
- M alterna entre bots e treino fixo, reiniciando os carros. Use o treino para os ensaios B, T, U e G. Aguarde ao menos um segundo entre reinícios ou trocas.

Para demonstrar o placar no Studio solo, antes da largada use **Shift+Y** para iniciar com os bots a 1 de vida ou **Shift+E** para iniciar com seu carro a 1. Com **Shift+V**, os bots ficam parados por três minutos para testar o limite de tempo. Solte as teclas e aguarde para ver o empate. As teclas sem Shift continuam com seus ensaios de combate.

## Preparar um novo PC

Para jogar as entregas locais, você precisa de uma conta Roblox e do **Roblox Studio**. O aplicativo Roblox Player sozinho não abre o projeto para desenvolvimento. Neste PC, o Studio já foi validado com a pista. O teste em Baseplate é opcional.

1. Acesse a [instalação oficial do Studio](https://create.roblox.com/docs/studio/setup), clique em **Download Studio**, execute `RobloxStudio.exe` e entre na sua conta no próprio programa.
2. Abra uma experiência nova com o modelo **Baseplate**. Abra os painéis **Explorer** e **Output** pelo menu de janelas do Studio.
3. Selecione **Test** e pressione **F5**. Você deve ver seu avatar sobre a base e conseguir andar com WASD. **Shift+F5** encerra. Feche a base sem publicar. Esse teste confirma apenas que o Studio está pronto.
4. Durante o desenvolvimento, deixe o Studio aberto. Para relatar falhas, envie o ID da tarefa, as teclas usadas, o que apareceu e os erros de Output. Uma captura curta ajuda a avaliar câmera e direção.

## Abrir uma entrega

Neste PC o arquivo é `C:\git\pessoal\games-car_destruction_web\roblox\build\Arena.rbxlx`. Gere o arquivo conforme abaixo. No editor é normal ver apenas o piso. F5 abre o cais. Escolha 1 para ver o Pátio 07. Clique na pista para dar foco. Use W para acelerar, S para frear e dar ré, A/D para virar em movimento, espaço para frear, botão direito para olhar em volta e R para voltar à largada. No treino fixo (M), T inicia o teste automático de cinco segundos e freia ao final.

- Abra o arquivo local pelo Studio. Use **Test / F5** para jogar. **Run / F8** simula sem inserir seu avatar e não serve para validar os controles do motorista.
- Sem sincronização, para uma nova versão gerada em disco, pare o teste e reabra o arquivo atualizado. Não salve mudanças manuais sobre a cópia gerada. Informe os ajustes desejados para que entrem no código.
- Para o duelo na Arena padrão, escolha **Servidor e clientes** com **2 clientes** e pressione **F7**. Escolha 2 nas duas janelas, confirme com F nas duas e aguarde a contagem com ambos a 200 de vida. Alterne o foco entre os pilotos. Para a batida frontal no Studio com um teclado, espere o relógio começar sem mover os carros. Pressione **T em cada janela** em até 20 s. Os dois aceleram e freiam após o choque. WASD ou Espaço interrompe a demonstração no próprio cliente. R só desvira e N e M ficam desativados. Quem escolher 5 durante a disputa observa com A/D e, se houver bot vermelho, S. As janelas extras são temporárias. Use **End Session** no botão vermelho e volte a **Teste** para F5. Veja [T06](TESTES.md) e os [modos oficiais](https://create.roblox.com/docs/studio/testing-modes).

## Gerar no Windows x64

Na raiz do clone atualizado, use PowerShell. Na primeira vez, execute setup. Nas seguintes, basta build enquanto as versões não mudarem.

```powershell
.\roblox\setup.ps1
.\roblox\build.ps1
```

O setup baixa [Rojo 7.8.1](https://github.com/rojo-rbx/rojo/releases/tag/v7.8.1) e [Luau 0.751](https://github.com/luau-lang/luau/releases/tag/0.751) para roblox/.tools e verifica SHA256 antes de extrair. O build roda os testes, compila os scripts e gera Arena.rbxlx, Arena-Raycer.rbxlx e Arena-T06.rbxlx em roblox/build. Use a Arena padrão para jogar. O último arquivo é um diagnóstico automático de dois clientes. Não conecte o Rojo a ele. Só abra se o build terminar com sucesso. As duas pastas geradas ficam fora do Git. O Studio não exige plugin para abrir o arquivo.

## Comparar a direção

No Studio solo, pressione M para entrar no treino e confirme LOCAL no painel. C alterna SUAVE e FIXA durante a volta. Faça a mesma passagem entre cones em cada câmera. Para repetir a curva automática, pressione R, aguarde LOCAL e aperte U com o carro parado. WASD ou espaço interrompem a manobra. T continua sendo o ensaio em linha reta no servidor. Sem o Rojo conectado, se o Studio já estava aberto ao gerar a versão nova, reabra o arquivo atualizado sem sobrescrever o build com a sessão antiga.

## Qual carro testar

O mesmo build gera duas opções no diretório roblox/build. Abra Arena.rbxlx para a direção aprovada ou Arena-Raycer.rbxlx para a suspensão Raycer. Use F5 em Test solo e confira ARENA ou RAYCER no painel. A cópia antiga Arena-Direcao.rbxlx deste PC corresponde à direção aprovada e não é recriada pelo build.

Para comparar, mantenha a câmera SUAVE, use R e faça a mesma sequência entre os cones. Compare um toque leve em A/D, uma curva sustentada e a correção após soltar a tecla. Restaure com R antes de U. Espaço no Raycer é freio comum, sem função de derrapagem. T no Raycer usa simulação local.

## Freio de mão na versão principal

Use Arena.rbxlx gerado pelo build atual. Use M para os ensaios automáticos no treino fixo. Em Test solo, acelere com W, entre na curva com A ou D e segure espaço por cerca de meio segundo. Solte espaço e alinhe o carro. Repita devagar e depois acima de 70 studs/s. Em reta, espaço freia. Para uma demonstração automática, pressione R, aguarde LOCAL e aperte G parado. WASD e espaço cancelam a demonstração. O Raycer continua com freio comum.

## Treino de impacto

Abra Arena.rbxlx no Studio em Test solo e pressione M. O alvo azul é fixo e fica atravessado no fim da reta. Ambos começam com 200 de vida. Acerte a lateral com a frente do carro laranja. O painel superior indica vida restante, velocidade de aproximação e pontos perdidos por carro.

- **B** inicia uma investida automática com o carro parado na largada. WASD e espaço interrompem o ensaio.
- **R** recoloca o carro na largada mantendo as vidas durante o treino. Após um resultado final, R também reinicia as vidas.
- **N** começa um treino novo com ambos em 200. Aguarde o painel indicar LOCAL antes de outra investida.

## Testar o peso da batida

No modo com bots, aperte Enter sem acelerar. Observe o recuo em relação à faixa branca. Use N para repetir. Depois, com W e A/D, mire no centro de uma porta e em seguida na quina traseira. Compare o deslocamento e o giro. O alvo fixo de M continua reservado ao teste de dano.

## Arrastar o adversário no Studio solo

Na arena com bots, antes de acelerar, clique na pista e escolha uma tecla. Para sair de qualquer ensaio e voltar à partida normal, pressione N e aguarde um segundo.

- **H** posiciona o azul de lado, com os dois bots sem pilotar. Segure W para empurrar a porta, vire com A/D e dê ré com S. Observe EMPURRANDO. Essa opção usa a direção local da partida.
- **P** faz o mesmo teste automaticamente sob controle do servidor. Após cerca de quatro segundos, confira a distância, o tempo sob pressão e o número de impactos com dano.
- **Shift+H** repete essa sequência a partir do cliente. T11 L OK confirma também que o servidor assumiu a física no contato e devolveu a direção local após a ré. **Q** põe os dois carros em movimento lado a lado e testa a saída com volante e freio.
- **J, K, L** fazem testes automáticos de quina, centro e quina oposta. Segure Shift junto com a tecla para reduzir a velocidade inicial de 75 para 35 studs/s. O painel mostra deslocamento e giro do azul. K mostra também o pico de inclinação das rodas.
- **X** testa a frontal equilibrada e mede o recuo. **Z** acerta o azul por trás e mede o avanço. Use Shift com qualquer uma para testar mais devagar. Compare no topo a região atingida e o dano. A [armadura](IMPACTOS.md) é mais forte atrás e mais fraca nas portas.
- Para jogar com a IA ativa, use W ou Enter na largada. Durante uma disputa o painel indica EMPURRANDO ou SENDO EMPURRADO. M continua alternando o treino com alvo fixo.

## Pressão na parede

Mantenha a frente do carro contra o rival e acelere na direção da barreira. Observe PRENSANDO ou PRENSADO. A pressão tira 4 pontos após 0,75 s e a cada 0,5 s seguintes. Afaste-se para interromper. Na largada em solo use V para ver a demonstração e N para sair.

## Capotar e voltar

Na arena com bots, acerte o centro da porta de frente, em alta velocidade. A força transferida, o ângulo, o ponto de contato e o freio de mão do alvo influenciam o [capotamento](IMPACTOS.md). Compare **Shift+K**, **K** e **Shift+F**. A primeira batida é leve, a segunda pode levantar duas rodas e a última deve virar o azul.

Durante o giro ou ao aparecer CAPOTOU, pressione **R** para desvirar perto do local da queda. O comando aguarda a aterrissagem. Sem intervenção, a volta começa após cerca de 3,5 s. A animação de retorno dura quase um segundo e preserva a vida restante. Fora do capotamento, R mantém sua função de reposicionar.

Na largada solo, pressione **F** para receber a pancada ou **Shift+F** para atingir o azul. Após a demonstração, N restaura a partida. Aguarde um segundo entre reinícios e ensaios. Para combate com bots ativos, use Enter ou W na largada.

## Ver os amassados

Na largada, pressione **E** e aguarde cerca de sete segundos. O azul acerta a traseira esquerda cinco vezes e a direita uma vez. Observe a lanterna apagar, o painel afundar e o pedaço do para-choque cair na pista. T14 OK confirma os estágios da esquerda e da direita e verifica a massa. **N** repara os carros e reinicia. Na partida normal, **R** preserva o desgaste junto com a vida.

## Ouvir o combate

Use **Y** antes de acelerar. O azul começa com 30 de vida, solta fumaça e recebe a pancada final. Em cerca de cinco segundos, T15 mostra quantas explosões ocorreram, efeitos restantes, tempo médio de quadro e pico de áudio dentro do Studio. O número após ♪ não mede o volume dos alto-falantes. Com **N** e **L**, compare uma quina forte com a eliminação. No treino **M**, use **G** para a derrapagem. Os sons são provisórios e o motor ainda não tem som.
