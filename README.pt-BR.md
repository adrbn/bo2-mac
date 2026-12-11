<div align="center">

<img src="docs/assets/art/pt-BR/hero.svg" alt="Black Ops II no seu Mac. Call of Duty: Black Ops II, recompilado estaticamente de Windows x86 de 32 bits para macOS ARM64 nativo, compilado no seu Mac a partir da sua própria cópia da Steam." width="100%">

### Nativo no Apple silicon. Sem Windows, sem Wine, sem máquina virtual.

<a href="#install"><img src="docs/assets/art/pt-BR/btn-download.svg" alt="Baixar" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/btn-watch-light.svg">  <img src="docs/assets/art/pt-BR/btn-watch-dark.svg" alt="Ver em ação" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/btn-together-light.svg">  <img src="docs/assets/art/pt-BR/btn-together-dark.svg" alt="Jogar juntos" height="52"></picture></a>

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <b>Português</b> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/pt-BR/tile-campaign.svg" alt="Campanha, 60 fps: todas as missões, até os créditos finais" width="32%"> <img src="docs/assets/art/pt-BR/tile-zombies.svg" alt="Zombies, 60 fps: seis mapas, solo ou co-op" width="32%"> <img src="docs/assets/art/pt-BR/tile-multiplayer.svg" alt="Multiplayer, 60 fps: bots, ou amigos por LAN" width="32%">

<sub>60 fps em um M1 básico, o limite da sua tela de 60 Hz. <a href="https://news.ycombinator.com/item?id=50449891">Destaque no Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">última release</a></sub>

</div>

> [!IMPORTANT]
> **Nenhum arquivo do jogo e nenhum código do jogo traduzido neste repositório.** Ele transforma a sua própria cópia do
> Black Ops II na Steam em um app para o seu Mac, no seu Mac. Cada jogador compila o seu, e ele não pode ser
> compartilhado. Projeto de fã não oficial, sem vínculo com a Activision, a Treyarch ou a Microsoft. Para jogar, compre
> o jogo. Beta: leia [o que foi e o que não foi provado](docs/PRERELEASE.md).

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-steps-light.svg">
  <img src="docs/assets/art/pt-BR/title-steps-dark.svg" alt="Três passos" height="76">
</picture>

**Da sua pasta da Steam ao menu principal.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/steps-light.svg">
  <img src="docs/assets/art/pt-BR/steps-dark.svg" alt="1, baixe o app. 2, aponte para a Steam. 3, jogue." width="100%">
</picture>

1. Baixe o `Black Ops II.app` das [releases](https://github.com/adrbn/bo2-mac/releases) e abra-o: macOS 26 ou
   posterior, sem Terminal. No macOS 14 e 15, [compile pelo Terminal](#install).
2. Aponte-o para a pasta do jogo na Steam. Ele converte o jogo no seu Mac: cerca de 1 hora e 45 em um M1, a campanha
   primeiro, em cerca de 45 minutos.
3. Jogue. Uma vez por dia o app procura uma versão mais recente e se atualiza sozinho, refazendo apenas o que mudou.

<a name="play-together"></a>
<img src="docs/assets/art/pt-BR/together.svg" alt="Jogar juntos. Um código, e seus amigos entram. Mesma rede, ou de qualquer lugar pelo Tailscale." width="100%">

**Por LAN ou Tailscale.** Multiplayer e Zombies, pelos menus do próprio jogo. O anfitrião abre **CUSTOM GAMES** e liga
o **LAN GAME**: a linha mostra um código como `NG8A-9TB8`, e uma linha **TAILSCALE** mostra um segundo código quando o
Mac está no [Tailscale](https://tailscale.com). Os outros escolhem **JOIN LAN GAME** e digitam o código. Nada vai para
a internet, e o LAN GAME fica desligado até o anfitrião ligá-lo. Ainda não testado entre dois Macs: conte para nós
como foi.

**Em um único Mac.** Conecte um segundo controle e aperte Start ou A nele no lobby do Zombies: o jogador 2 entra na
metade de baixo da tela, como num console (cerca de 28 fps em um M1). Os dois modos são experimentais.

<img src="docs/assets/art/pt-BR/stats.svg" alt="150.000 funções traduzidas. 0 linhas de Wine. 1 processo nativo." width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-how-light.svg">
  <img src="docs/assets/art/pt-BR/title-how-dark.svg" alt="Como funciona" height="76">
</picture>

**O jogo é traduzido uma vez, antes de iniciar. Depois ele roda como código de Mac.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/how-light.svg">
  <img src="docs/assets/art/pt-BR/how-dark.svg" alt="Verificação, elevação, dobra, runtime, threads" width="100%">
</picture>

O bo2-mac pega os três executáveis do Black Ops II, a campanha (`t6sp.exe`), o Zombies (`t6zm.exe`) e o
multiplayer (`t6mp.exe`), e transforma o código de máquina x86 deles em código de máquina ARM64 com antecedência.
O [Remill](https://github.com/lifting-bits/remill) eleva cada função a LLVM IR, uma cadeia de passes nossos reescreve
esse IR, e o resultado é ligado a um runtime Win32 escrito à mão, cujo Direct3D 11 é desenhado pelo Metal. Não há
Wine nem JIT: o jogo roda como código nativo, em um único processo. Cerca de 150.000 funções são traduzidas nos
três executáveis. Apenas as curtas sequências que a proteção contra cópia esconde rodam em um pequeno interpretador
x86, assim como qualquer código que a tradução tenha perdido, de modo que um buraco foi feito para custar velocidade
em vez de derrubar o jogo.

O Black Ops II nunca saiu para Mac e, no Apple Silicon, não era realmente jogável até agora.
A [AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II) o lista como injogável no
CrossOver e não suportado no Rosetta 2. Resta uma máquina virtual Windows ARM no Parallels, com relatos que
vão de 1 quadro por segundo em partidas em um M1 Max a 60–80 em M3 e M4
([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)). Aqui o jogo é traduzido uma vez, antes de
iniciar, para um app ARM64 nativo: 60 quadros por segundo em um M1 básico, sem Windows e sem máquina virtual. Ser
nativo também significa que ele pode ser corrigido e estendido como qualquer app de Mac: a tela dividida, que a versão
de PC nunca teve, está disponível como opção experimental no Zombies.

<details>
<summary><b>As cinco etapas em detalhe</b>, a proteção contra cópia e por que não Wine</summary>

Em cinco etapas, todas no Mac do jogador:

1. **Verificação.** O conversor aceita apenas a build exata da Steam de cada executável, verificada por SHA-256. O
   launcher pergunta ao cliente Steam do seu Mac se a conta conectada possui o jogo, e recusa caso contrário.
2. **Catálogo e elevação.** O Ghidra lista as funções do seu próprio executável; o Remill v6.0.1 eleva cada uma a
   LLVM IR. Cinco patches do lifter estão em [tools/remill-patches/](tools/remill-patches/), entre eles o modo de
   arredondamento do x87, e um que faz fork de um Remill já em execução para cada função em vez de recarregar suas
   semânticas x86.
3. **Dobra.** O IR do Remill é correto, mas lento: cada acesso à memória do guest, cada flag e cada push do x87 é uma
   chamada ou uma escrita em uma estrutura `State`. Nossos passes o reescrevem antes do `clang -O2`: leituras e
   escritas do guest são inlinadas, as sequências `lock` viram atômicas de hardware, o `ret` do guest permanece dentro
   do código elevado e a pilha x87 é promovida a variáveis locais.
4. **Runtime.** O [runtime/](runtime/) implementa as importações do Windows que o jogo realmente chama, com aridades
   stdcall exatas (as da API da Steam tiradas dos headers públicos da Valve). A memória do guest é um único mapeamento
   de 4 GiB. O Direct3D 11 é uma camada fake-COM sobre o Metal; os shaders DXBC passam pelo [HLSLcc](third_party/HLSLcc).
   O XAudio2 vai para o CoreAudio, e os vídeos são decodificados nativamente com libvpx.
5. **Threads.** As threads do guest começam como corrotinas em uma única thread do host, o que elimina a maior parte
   das fontes de não determinismo e torna uma execução reproduzível. A configuração rápida move o servidor, o backend
   de renderização, a mixagem e a decodificação de som e os workers de jobs para threads reais do host. O ARM não é
   TSO, então isso exigiu barreiras de memória reais.

**A proteção contra cópia é executada, não contornada.** O jogo esconde verificações de integridade atrás de exceções
de hardware, traps de passo único e código que ele decripta no heap. Uma pequena máquina x86 construída sobre o Unicorn
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp), [heap_code.cpp](runtime/win32/heap_code.cpp)) executa exatamente
essas sequências e devolve o controle ao código recompilado. Nenhum resultado de verificação é forçado e nenhuma chave
é colocada à mão.

**Um buraco na tradução foi feito para custar velocidade, não uma queda.** Quando o jogo chega a código x86 que nunca
foi elevado, a mesma máquina executa seus bytes originais ([interp.cpp](runtime/win32/interp.cpp)) e devolve o controle
ao código recompilado no próximo bloco traduzido, chamada ou retorno. Cada endereço interpretado é registrado no log
(`[INTERP]`), e os blocos que sabidamente rodam ali são traduzidos com antecedência e conferidos instrução por
instrução com o interpretador.

**O serviço online é respondido localmente.** O Zombies e o multiplayer esperam o Demonware; um responder escrito a
partir das requisições do próprio jogo ([dw_local.cpp](runtime/win32/dw_local.cpp)) responde ao lobby, ao
armazenamento e ao ticket no seu Mac. Nada sai da máquina, exceto o tráfego do próprio jogo entre os Macs dos
jogadores depois que um anfitrião liga o LAN GAME.

<details>
<summary>Por que não Wine, CrossOver, DXVK ou DXMT?</summary>

Eles traduzem chamadas do Windows em tempo de execução e mantêm o código x86 sob o Rosetta. Aqui o próprio código x86
desaparece: ele é código de máquina ARM64 antes de o jogo iniciar. DXVK e DXMT são DLLs PE que alcançam seu backend
nativo pelo mecanismo unixlib do Wine; este port não tem Wine, e seu Direct3D 11 é uma camada própria sobre a memória
guest de 32 bits. Só a tradução de shaders precisou vir de fora, e o HLSLcc, uma biblioteca C++ simples, a cobre.
</details>

</details>

<details>
<summary><b>Resultados medidos</b></summary>

| | medido | condições |
|---|---|---|
| Campanha | **60 fps** | cada missão carrega e encadeia até os créditos finais; nem todas foram jogadas do início ao fim |
| Zombies | **60 fps** | TranZit, Mob of the Dead, Nuketown, Origins, Buried, Die Rise, solo, pelos menus reais |
| Multiplayer contra bots | **60 fps** | onze modos de jogo pelos menus reais: uma rodada completa, o placar, de volta ao lobby |
| Jogar juntos (LAN, Tailscale) | **2 jogadores** | duas cópias em um único Mac: o código digitado em JOIN LAN GAME, o lobby do anfitrião, uma rodada completa de Nuketown, uma partida de TranZit; ainda não entre dois Macs |
| Mundo do jogo contra o tempo real | **≈ 1,0×** | o relógio do servidor do próprio jogo contra o relógio de parede |
| Conversão no Mac do jogador | **cerca de 1 hora e 45** em um M1 (só a campanha: cerca de 45 minutos) | a campanha é jogável assim que é convertida; Zombies e multiplayer vêm em seguida |
| Disco | pico de cerca de **10 GB**, cerca de **4 GB** mantidos | após a conversão, ficam apenas os binários ligados |

A taxa de quadros conta as imagens realmente apresentadas na tela, conferidas com o Metal HUD. 60 é o limite da tela
de 60 Hz do M1; cenas pesadas podem cair abaixo disso. Macs mais rápidos com tela de 120 Hz devem ir além, o que ainda
não foi medido.

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-found-light.svg">
  <img src="docs/assets/art/pt-BR/title-found-dark.svg" alt="O que descobrimos" height="76">
</picture>

**Treze bugs, cada um medido antes e depois. Três deles:**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/found-light.svg">
  <img src="docs/assets/art/pt-BR/found-dark.svg" alt="De 43 para 58 fps: a GPU recebia o mapa inteiro a cada quadro. De 8 para 0: um modo de arredondamento sacudia a câmera. De 12 para 0: nosso próprio log causava os engasgos." width="100%">
</picture>

<details>
<summary><b>Todas as treze descobertas</b>: o sintoma na tela, a causa que foi medida, o efeito da correção</summary>


**F1 · O lifter ignorava o modo de arredondamento do x87.** No Zombies, a visão deitado tremia. O `fistp` arredondava
para o mais próximo onde o jogo havia pedido truncamento, dentro do codec de rede da altura da visão. A altura recebida
pelo cliente estava errada em 8 amostras de 8, e em 0 de 8 após um patch no Remill e uma nova elevação do codec.

**F2 · Um bit reservado da palavra de controle do x87.** Uma missão da campanha travava em um loop de efeitos, apenas
com threads reais. O lifter armazenava o bit 6 da palavra de controle de forma diferente do hardware real. Um patch de
uma linha no Remill e quatro funções do runtime reelevadas resolveram, sem perda de velocidade.

**F3 · Uma flag de recurso da CPU muda o algoritmo.** Nosso `IsProcessorFeaturePresent` respondia "sem SSE2", então o
runtime de C usava seu `ceil` em x87, que arredondava para o mais próximo sob o nosso runtime. Um efeito então
amostrava o índice −1 para sempre: duas missões travavam.

**F4 · Nosso próprio log causava os engasgos.** Os engasgos de 170–430 ms eram a thread de renderização bloqueada em
`write()`: nosso log, redirecionado para um arquivo em um disco quase cheio. Enviá-lo por um pipe para um processo filho
reduziu os engasgos por execução de 12 e 8 para 0 e 0.

**F5 · A tradução de shaders deslocava constantes em 4 bytes.** O HLSLcc colocava um `float2` depois de um `float` no
offset 24, onde o Direct3D o lê em 20. 31 de 2.664 shaders foram afetados, entre eles os olhos e as miras.

**F6 · A proteção precisa rodar.** O menu de opções travava 8 vezes de 8. Uma verificação de integridade reescreve seu
próprio endereço de retorno para apontar para código decriptado no heap, o que o runtime ignorava. Executar esse código,
como o Windows faz, deu 3 de 3 sem travamento.

**F7 · Nossas próprias salvaguardas eram o obstáculo.** Uma salvaguarda nossa parava o jogo aos 28 segundos de partida.
Os maiores ganhos do projeto vieram de remover nossas próprias salvaguardas e o false sharing, não de código engenhoso.

**F8 · Um stub de API vazio parece um serviço quebrado.** Dois stubs que não retornavam nada (`CryptGenRandom`,
`StringFromGUID2`) pareciam uma falha de rede no Zombies.

**F9 · As prioridades de thread fazem parte do programa.** `SetThreadPriority` era um stub. Repassar o pedido do mixer
ao macOS reduziu os buffers de áudio curtos de uma execução de 908–1872 para 7–71, e as falhas de som junto com eles.

**F10 · Skinning nativo, bit a bit.** O skinning em CPU reescrito em NEON dá os mesmos bits que o x86 original e levou
uma cena pesada de 17,8 para 30,3 fps.

**F11 · Decals precisam do depth bias do jogo.** Marcas de queimadura e sangue apareciam ou sumiam com um leve giro da
câmera. O jogo pede um depth bias nos decals; nossa camada o deixava em zero. Repassar os valores do jogo ao Metal
resolveu.

**F12 · A thread de renderização copiava a geometria do nível a cada quadro.** No multiplayer e no Zombies, ela copiava
23–63 MB de dados de vértices para a GPU por quadro, a maior parte estática. Manter os buffers estáticos residentes no
Metal reduziu as cópias para 3,5–5 MB por quadro: multiplayer 51,8 → 60 fps, Zombies 43,1 → 58,2. A mesma mudança não
faz nada na campanha, onde o ritmo é ditado pela thread do scheduler. Um ganho de velocidade só ajuda o modo cujo
gargalo ele toca.

**F13 · Uma falsa largada dentro de uma instrução custou metade da taxa de quadros em combate.** Nas primeiras
conversões a partir de uma cópia nova da Steam, o Zombies caía para 25 fps sempre que o jogador atirava. Funções
quentes estavam rodando no interpretador: o catálogo colocava o início da função seguinte dentro da primeira instrução
de uma raiz, de modo que sua varredura limitada decodificava zero bytes e a raiz era descartada sem uma palavra. Varrer
essas raízes sem o limite, como o lifter um a um já fazia, as devolveu ao código traduzido.

</details>

<a name="method"></a>

<details>
<summary><b>Método</b>: prever, depois medir</summary>

**Prever, depois medir.**

- Uma previsão é escrita antes de o resultado ser lido: cerca de 1.100 numeradas até esta beta.
- No mínimo três execuções por configuração. O ruído entre execuções é de 30–64 %, então uma diferença abaixo de cerca de 40 % não pode ser vista com n = 3.
- Uma mudança precisa provar que está ativa: o log tem que mostrá-la disparando.
- Uma execução que nunca chega ao nível é uma execução morta, não um ponto de dados.
- A tela vence o log. Quando a tela contradiz uma sonda, a sonda está errada.

**Gravação e replay determinísticos.** Com cada thread do guest sendo uma corrotina em uma única thread do host, a
maior parte das fontes de não determinismo desaparece; o replay é conferido com a gravação, não presumido. Três
fronteiras capturam toda a entrada externa: o despachante de importações, o dreno de mensagens da janela e os buffers
de áudio consumidos. O journal tem cerca de 16 MB. Ele permite a mesma execução duas vezes com exatamente uma flag
alterada.

**O instrumento é o que falha.** Quase 200 descobertas foram retiradas pelo caminho. A maior parte (31 %) era um
instrumento que respondia a uma pergunta diferente; a seguinte (17 %), um que não conseguia responder. Por isso cada
oráculo aqui nomeia sua entrada e se recusa a responder quando essa entrada falta.

**Clean room para as regras da partida.** O multiplayer e o Zombies tiram suas regras de partida de um arquivo de patch
diário que a Steam não distribui mais. A substituição em [runtime/match_rules/](runtime/match_rules/) foi escrita por
uma equipe que nunca viu o script original: uma equipe escreveu uma especificação comportamental a partir do jogo, a
outra escreveu o código apenas a partir dessa especificação, e as duas só se falaram por perguntas e respostas
escritas, guardadas com suas datas.

**Quem faz o quê.** Agentes de IA fornecem a vazão: escrever os shims, fazer bisseção de milhões de chamadas por
execução, ler dezenas de milhares de linhas. O humano fornece o objetivo, as correções a partir do que realmente está
na tela, e recusa a conclusão lisonjeira. É um jogo, meses de trabalho e muita intervenção manual.


</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-install-light.svg">
  <img src="docs/assets/art/pt-BR/title-install-dark.svg" alt="Instalação" height="76">
</picture>

Você precisa de um Mac com Apple silicon, no mínimo **20 GB livres** (a conversão atinge um pico de cerca de 10 GB e
cerca de 4 GB permanecem) e da Steam para Mac conectada à conta que possui o jogo.

**macOS 26 ou posterior: sem Terminal.** Baixe o `Black Ops II.app` das [releases](https://github.com/adrbn/bo2-mac/releases)
e abra-o. Ele traz suas próprias ferramentas de tradução (LLVM 17, Remill, Unicorn, libvpx, HLSLcc, capstone, compiladas
por [scripts/make_toolchain.sh](scripts/make_toolchain.sh)) e nenhum arquivo do jogo. Na primeira vez, o macOS se
oferece para instalar as Command Line Tools gratuitas da Apple: clique em "Instalar" e depois em "Tentar novamente" na
janela do app.
Uma vez por dia, ao abrir, o app procura uma versão mais recente e se oferece para instalá-la. "Instalar, manter esta
versão" mantém o app atual ao lado, renomeado com a sua versão, de modo que abri-lo volta atrás. Uma atualização mantém
o que já foi convertido e refaz apenas o que suas mudanças tocam: uma correção do runtime religa os três modos em
cerca de 3 minutos em um M1.

**macOS 14 ou 15: pelo Terminal**, com o Homebrew:

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

Abra o `Black Ops II.app`, aponte-o para a pasta do seu jogo e deixe-o converter: cerca de 1 hora e 45 em um M1, a
campanha primeiro em cerca de 45 minutos. A campanha é jogável assim que é convertida: jogue-a então, e o Zombies e o
multiplayer são convertidos quando você os escolhe pela primeira vez no menu do jogo. Caso contrário, a conversão
continua pelos três. Se o disco ficar com menos de 8 GB livres, a conversão para de forma limpa e retoma de onde estava.

**Atualizar pelo Terminal, ou se a conversão parar.** Execute `git pull && scripts/make_app.sh --from-source` na pasta
do repositório: o que já foi convertido é mantido e a conversão é retomada. Se ainda assim falhar, abra uma issue com o
log que ele indica.

O conversor só aceita a build exata da Steam, verificada por SHA-256. Os executáveis da Steam são criptografados pelo
wrapper SteamStub da Valve e **este repositório não fornece nenhum meio de removê-lo**: o conversor espera as três
imagens decriptadas em `~/.bo2-native/steam/` (`t6sp.exe.unpacked.exe`, `t6mp.exe.unpacked.exe`,
`t6zm.exe.unpacked.exe`). Você mesmo as faz a partir da cópia que comprou, com uma ferramenta separada de sua escolha.
Somente o wrapper deve sair: os nomes de arquivo acima e a verificação SHA-256 dizem na hora se um arquivo está certo.
Nunca compartilhe esses arquivos.

**DLC.** O launcher pergunta ao seu cliente Steam quais DLCs a sua conta possui, exatamente como o jogo faz no Windows.
Um mapa de DLC roda quando você o possui e os arquivos dele estão na pasta do seu jogo.

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-limits-light.svg">
  <img src="docs/assets/art/pt-BR/title-limits-dark.svg" alt="Limites" height="76">
</picture>

- **Sem jogo online.** O multiplayer e o Zombies rodam contra o responder no seu Mac. Jogar juntos por LAN ou Tailscale é experimental (veja [Instalação](#install)). O League Play é recusado.
- **As regras da partida são nossas.** Escritas em clean room (veja [Método](#method)); o comportamento pode diferir do
  original em alguns pontos.
- **Calor.** O Mac esquenta muito em sessões longas (111–116 °C reportados no M1). Jogue na tomada: na bateria, o
  macOS limita o jogo drasticamente. Ligar na tomada evita a lentidão, não o calor.
- **Primeira partida em cada mapa.** No Zombies e no multiplayer, os shaders são traduzidos para o Metal enquanto o
  mapa carrega, então esse primeiro carregamento é mais longo e o primeiro minuto ainda pode engasgar um pouco. Na
  campanha eles são traduzidos quando aparecem pela primeira vez, então a cinemática de carregamento fica fluida e a
  primeira passagem por um lugar pode engasgar. Tudo fica em cache: da próxima vez, carrega rápido e roda fluido.
- **Resolução.** O jogo renderiza em 1920×1080, em uma janela de 1280×720 ou em tela cheia (⌘F).
- **Outros Macs.** Apenas um M1 foi medido. O jogo também converte e roda em um M2 Pro (primeiro relato externo), mas
  nenhum número é afirmado para outros Macs.
- **Zombies.** Grief e Turned não foram testados. O co-op por LAN e a tela dividida local são experimentais.
- **Áudio do macOS.** Quando o `coreaudiod` do sistema não está saudável, a campanha trava no primeiro vídeo. Verifique
  se `afplay -t 1 /System/Library/Sounds/Tink.aiff` leva cerca de 1 s; reiniciar o Mac resolve.

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/title-next-light.svg">
  <img src="docs/assets/art/pt-BR/title-next-dark.svg" alt="O que vem aí" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/pt-BR/next-light.svg">
  <img src="docs/assets/art/pt-BR/next-dark.svg" alt="Agora: dois Macs juntos. Em breve: sem espera de shaders, acima de 60 a 120 Hz, vibração. Depois: Grief e Turned, servidores crossplay." width="100%">
</picture>

1. **Os seus relatos**: modelo do Mac, taxa de quadros e o que quebrou, como [issues](https://github.com/adrbn/bo2-mac/issues).
   Acima de tudo, dois Macs jogando juntos.
2. **Sem espera de shaders**: shaders compilados antes da primeira partida, para que a primeira partida em um mapa não
   espere nem engasgue.
3. **Conversão mais curta**: menos otimização para código que raramente roda. Os três modos compartilham apenas 4 %
   das suas funções, então converter o código compartilhado uma única vez ganharia pouco.
4. **Mais rápido, sem calor**: a campanha é limitada pela thread do scheduler, o multiplayer com 11 bots pela thread
   do servidor. Reescritas nativas das funções mais quentes (a reverberação já roda nativamente), depois taxas de
   quadros acima de 60 para telas de 120 Hz.
5. **Controles**: uma zona morta menor no analógico ([#14](https://github.com/adrbn/bo2-mac/issues/14)), vibração, aim assist.
6. **Juntos**: Grief e Turned, um layout de tela dividida mais limpo ([#14](https://github.com/adrbn/bo2-mac/issues/14)),
   depois jogo online em servidores crossplay da comunidade ([#17](https://github.com/adrbn/bo2-mac/issues/17)).
7. **Mais tarde**: MetalFX, pós-processamento na apresentação do quadro, texturas de substituição carregadas a partir
   da cópia do próprio jogador, e sombras e oclusão de ambiente com ray tracing nos Macs que têm ray tracing por
   hardware (M3 e posteriores).

<details>
<summary><b>Repositório</b>: onde está cada coisa</summary>

| caminho | o que contém |
|---|---|
| [runtime/win32/](runtime/win32/) | o runtime Win32: kernel32, o scheduler, Direct3D 11, som, entrada, o responder do serviço local |
| [runtime/gfx/](runtime/gfx/) | o backend Metal: apresentação, cache de shaders, render targets |
| [runtime/match_rules/](runtime/match_rules/) | as regras de partida em clean room para o multiplayer e o Zombies |
| [tools/](tools/) | o driver de elevação, o catálogo, os passes de IR, as ferramentas de disassembly e análise |
| [tools/remill-patches/](tools/remill-patches/) | os patches aplicados sobre o Remill v6.0.1 |
| [scripts/](scripts/) | `make_app.sh`, o instalador e conversor da Steam, os launchers; [scripts/lua/](scripts/lua/), as entradas de menu para jogar juntos |
| [third_party/HLSLcc](third_party/HLSLcc) | tradução de shaders de DXBC para Metal |
| [docs/](docs/) | o estado da pré-release, a toolchain |

</details>

## Aviso legal

Para uma cópia que o usuário possui, em um hardware que o usuário possui.

- Nenhum código-fonte do engine e nenhum código vazado são usados.
- Nem o binário de entrada nem a saída recompilada são distribuídos. Nenhum arquivo do jogo está incluído: o jogador
  precisa da sua própria cópia do Call of Duty: Black Ops II na Steam. O conversor só aceita a build exata da Steam
  (SHA-256), e a posse é verificada a cada vez que o jogo inicia pelo cliente Steam do próprio jogador: o jogo se
  recusa a rodar quando a Steam não está conectada ou a conta não o possui.
- A proteção contra cópia é executada como o jogo a escreveu; nada nela é removido por patch. Este repositório não
  fornece nenhum meio de remover o wrapper SteamStub da Valve.
- O serviço online que o jogo espera é respondido por um responder local escrito a partir das requisições do próprio
  jogo: nenhum servidor da Activision é contatado, não há jogo online, e a posse do jogo continua sendo verificada pela
  Steam do jogador. Jogar juntos vai direto entre os Macs dos jogadores, pela rede deles ou pelo Tailscale; nenhum
  servidor está envolvido. As regras da partida foram escritas em clean room.
- O código escrito aqui é licenciado sob a GPL-3.0 ([LICENSE](LICENSE)).
- O Unicorn (GPL-2.0) nunca é combinado com código GPL-3.0 em um binário distribuído. O app traz a biblioteca não
  modificada do Unicorn como um arquivo separado ao lado das outras ferramentas; ela é ligada ao binário do jogo no
  próprio Mac do jogador ([tools/boot.py](tools/boot.py)), e esse binário nunca é distribuído. Cada release publica o
  código-fonte da versão exata do Unicorn que traz (`unicorn-<version>-source.tar.gz`), como a GPL-2.0 exige. As
  licenças de cada ferramenta incluída estão no app, em `Contents/Resources/toolchain/licenses`.

Este é um projeto de fã não oficial. Call of Duty e Black Ops são marcas registradas da Activision Publishing, Inc.
Steam é uma marca registrada da Valve Corporation. Este projeto não é afiliado, endossado nem patrocinado pela
Activision, Treyarch, Microsoft ou Valve. Para jogar, compre o jogo.

## Projetos relacionados

- **Black Ops II no Switch e no Windows**: [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx) de AlvaroEPena, a versão de Xbox 360 por recompilação estática. Seus
  códigos de entrada e seu jeito de adicionar entradas aos menus do jogo mostraram o caminho para o JOIN LAN GAME aqui.
- **Black Ops III no Apple Silicon**: [bo3mac](https://github.com/mawlicious/bo3mac) de mawlicious, inspirado no bo2-mac. Um projeto separado, sem afiliação e não testado aqui.

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
