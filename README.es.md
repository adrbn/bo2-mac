<div align="center">

<img src="docs/assets/art/es/hero.svg" alt="Black Ops II en tu Mac. Call of Duty: Black Ops II, recompilado estáticamente de Windows x86 de 32 bits a macOS ARM64 nativo, compilado en tu Mac a partir de tu propia copia de Steam." width="100%">

### Nativo en Apple silicon. Sin Windows, sin Wine, sin máquina virtual.

<a href="#install"><img src="docs/assets/art/es/btn-download.svg" alt="Descargar" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/btn-watch-light.svg">  <img src="docs/assets/art/es/btn-watch-dark.svg" alt="Verlo en marcha" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/btn-together-light.svg">  <img src="docs/assets/art/es/btn-together-dark.svg" alt="Jugar juntos" height="52"></picture></a>

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <b>Español</b> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/es/tile-campaign.svg" alt="Campaña, 60 fps: todas las misiones, hasta los créditos finales" width="32%"> <img src="docs/assets/art/es/tile-zombies.svg" alt="Zombies, 60 fps: seis mapas, en solitario o en cooperativo" width="32%"> <img src="docs/assets/art/es/tile-multiplayer.svg" alt="Multijugador, 60 fps: contra bots, o con amigos por LAN" width="32%">

<sub>60 fps en un M1 básico, el límite de su pantalla de 60 Hz. <a href="https://news.ycombinator.com/item?id=50449891">Destacado en Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">última versión</a></sub>

</div>

> [!IMPORTANT]
> **Ningún archivo del juego ni código del juego traducido en este repositorio.** Convierte tu propia copia de Steam de
> Black Ops II en una app para tu Mac, en tu Mac. Cada jugador compila la suya, y no puede compartirse. Proyecto no oficial
> de aficionados, sin ninguna relación con Activision, Treyarch ni Microsoft. Para jugar, compra el juego. Beta: lee [lo que se ha
> demostrado y lo que no](docs/PRERELEASE.md).

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-steps-light.svg">
  <img src="docs/assets/art/es/title-steps-dark.svg" alt="Tres pasos" height="76">
</picture>

**De tu carpeta de Steam al menú principal.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/steps-light.svg">
  <img src="docs/assets/art/es/steps-dark.svg" alt="1, descarga la app. 2, indícale Steam. 3, juega." width="100%">
</picture>

1. Descarga `Black Ops II.app` desde las [releases](https://github.com/adrbn/bo2-mac/releases) y ábrela: macOS 26 o
   posterior, sin Terminal. En macOS 14 y 15, [compílala desde la Terminal](#install).
2. Indícale la carpeta de tu juego de Steam. Convierte el juego en tu Mac: cerca de 1 hora 45 en un M1, con la campaña
   primero, en unos 45 minutos.
3. Juega. Una vez al día la app busca una versión más reciente y se actualiza sola, rehaciendo solo lo que cambió.

<a name="play-together"></a>
<img src="docs/assets/art/es/together.svg" alt="Jugar juntos. Un código y tus amigos ya están dentro. Misma red, o desde cualquier sitio con Tailscale." width="100%">

**Por LAN o Tailscale.** Multijugador y Zombies, desde los propios menús del juego. El anfitrión abre **CUSTOM GAMES** y
activa **LAN GAME**: la línea muestra un código como `NG8A-9TB8`, y una línea **TAILSCALE** muestra un segundo código cuando
el Mac está en [Tailscale](https://tailscale.com). Los demás eligen **JOIN LAN GAME** y escriben el código. Nada va a
internet, y LAN GAME sigue desactivado hasta que el anfitrión lo activa. Todavía no probado entre dos Mac: cuéntanos qué tal va.

**En un solo Mac.** Conecta un segundo mando y pulsa Start o A en él en la sala de Zombies: el jugador 2 se une en la
mitad inferior de la pantalla, como en consola (unos 28 fps en un M1). Ambos son experimentales.

<img src="docs/assets/art/es/stats.svg" alt="150 000 funciones traducidas. 0 líneas de Wine. 1 proceso nativo." width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-how-light.svg">
  <img src="docs/assets/art/es/title-how-dark.svg" alt="Cómo funciona" height="76">
</picture>

**El juego se traduce una sola vez, antes de iniciarse. Después corre como código de Mac.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/how-light.svg">
  <img src="docs/assets/art/es/how-dark.svg" alt="Comprobación, elevación, plegado, runtime, hilos" width="100%">
</picture>

bo2-mac toma los tres ejecutables de Black Ops II, la campaña (`t6sp.exe`), Zombies (`t6zm.exe`) y el
multijugador (`t6mp.exe`), y convierte su código máquina x86 en código máquina ARM64 por adelantado.
[Remill](https://github.com/lifting-bits/remill) eleva cada función a LLVM IR, una cadena de pasadas propias reescribe
ese IR, y el resultado se enlaza con un runtime de Win32 escrito a mano, cuyo Direct3D 11 se dibuja con Metal. No hay
Wine ni JIT: el juego se ejecuta como código nativo, en un solo proceso. Se traducen unas 150 000 funciones entre los
tres ejecutables. Solo las secuencias cortas que oculta la protección contra copia se ejecutan en un pequeño intérprete x86, y lo mismo
ocurre con cualquier código que la traducción haya pasado por alto, de modo que un hueco está pensado para costar velocidad en lugar de colgar el juego.

Black Ops II nunca salió para Mac, y en Apple Silicon no era realmente jugable hasta ahora.
[AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II) lo clasifica como injugable en
CrossOver y no compatible con Rosetta 2. Lo que queda es una máquina virtual de Windows ARM en Parallels, con informes
que van desde 1 fotograma por segundo en partidas en un M1 Max hasta 60–80 en M3 y M4
([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)). Aquí el juego se traduce una sola vez, antes de
iniciarse, a una app ARM64 nativa: 60 fotogramas por segundo en un M1 básico, sin Windows y sin máquina virtual. Ser
nativo también significa que se puede corregir y ampliar como cualquier app de Mac: la pantalla dividida, que la versión
de PC nunca tuvo, está disponible como opción experimental en Zombies.

<details>
<summary><b>Los cinco pasos en detalle</b>, la protección contra copia y por qué no Wine</summary>

En cinco pasos, todos en el Mac del jugador:

1. **Comprobación.** El conversor acepta únicamente la compilación exacta de Steam de cada ejecutable, verificada mediante SHA-256. El
   lanzador pregunta al cliente de Steam de tu Mac si la cuenta con sesión iniciada posee el juego, y se niega si no es así.
2. **Catálogo y elevación.** Ghidra lista las funciones de tu propio ejecutable; Remill v6.0.1 eleva cada una a
   LLVM IR. En [tools/remill-patches/](tools/remill-patches/) se incluyen cinco parches al elevador, entre ellos el
   modo de redondeo x87, y uno que bifurca un Remill en ejecución para cada función en lugar de recargar su semántica x86.
3. **Plegado.** El IR de Remill es correcto pero lento: cada acceso a memoria del invitado, cada flag y cada push x87 es una llamada o un almacenamiento
   en una estructura `State`. Nuestras pasadas lo reescriben antes de `clang -O2`: las lecturas y escrituras del invitado se insertan en línea, las secuencias
   `lock` se convierten en atómicas de hardware, el `ret` del invitado permanece dentro del código elevado, y la pila x87 se promueve a
   variables locales.
4. **Runtime.** [runtime/](runtime/) implementa las importaciones de Windows que el juego realmente llama, con aridades stdcall
   exactas (las de la API de Steam tomadas de los encabezados públicos de Valve). La memoria del invitado es un único mapeo de 4 GiB. Direct3D 11 es
   una capa de COM falso sobre Metal; los shaders DXBC pasan por [HLSLcc](third_party/HLSLcc). XAudio2 va a CoreAudio, y
   los vídeos se decodifican de forma nativa con libvpx.
5. **Hilos.** Los hilos del invitado arrancan como corrutinas en un único hilo del anfitrión, lo que elimina la mayoría de las fuentes de
   no determinismo y hace que una ejecución sea reproducible. La configuración rápida traslada el servidor, el backend de renderizado, la mezcla y decodificación de sonido, y los trabajadores de trabajos
   a hilos reales del anfitrión. ARM no es TSO, así que esto exigió barreras de memoria reales.

**La protección contra copia se ejecuta, no se elude.** El juego esconde comprobaciones de integridad tras excepciones de hardware,
trampas de paso único y código que descifra en el heap. Una pequeña máquina x86 construida sobre Unicorn
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp), [heap_code.cpp](runtime/win32/heap_code.cpp)) ejecuta exactamente esas
secuencias y devuelve el control al código recompilado. No se fuerza el resultado de ninguna comprobación ni se coloca ninguna clave a mano.

**Un hueco en la traducción está pensado para costar velocidad, no un cuelgue.** Cuando el juego llega a código x86 que nunca se elevó, la
misma máquina ejecuta sus bytes originales ([interp.cpp](runtime/win32/interp.cpp)) y devuelve el control al código
recompilado en el siguiente bloque traducido, llamada o retorno. Cada dirección interpretada se registra (`[INTERP]`), y los
bloques que se sabe que pasan por ahí se traducen por adelantado y se comprueban instrucción por instrucción contra el intérprete.

**El servicio en línea se responde en local.** Zombies y el multijugador esperan Demonware; un respondedor escrito a partir de las
peticiones del propio juego ([dw_local.cpp](runtime/win32/dw_local.cpp)) responde el lobby, el almacenamiento y el ticket en tu Mac.
Nada sale del equipo, salvo el tráfico propio del juego entre los Mac de los jugadores una vez que un anfitrión activa LAN GAME.

<details>
<summary>¿Por qué no Wine, CrossOver, DXVK o DXMT?</summary>

Traducen las llamadas de Windows en tiempo de ejecución y mantienen el código x86 bajo Rosetta. Aquí el propio código x86 desaparece: es
código máquina ARM64 antes de que el juego se inicie. DXVK y DXMT son DLL PE que llegan a su backend nativo mediante el mecanismo
unixlib de Wine; este port no tiene Wine, y su Direct3D 11 es una capa propia sobre la memoria de invitado de 32 bits. Solo la traducción
de shaders hizo falta de fuera, y HLSLcc, una biblioteca de C++ sencilla, la cubre.
</details>

</details>

<details>
<summary><b>Resultados medidos</b></summary>

| | medido | condiciones |
|---|---|---|
| Campaña | **60 fps** | cada misión carga y encadena hasta los créditos finales; no todas jugadas de principio a fin |
| Zombies | **60 fps** | TranZit, Mob of the Dead, Nuketown, Origins, Buried, Die Rise, en solitario, a través de los menús reales |
| Multijugador contra bots | **60 fps** | once modos de juego a través de los menús reales: una ronda completa, el marcador, de vuelta al lobby |
| Jugar juntos (LAN, Tailscale) | **2 jugadores** | dos copias en un mismo Mac: el código escrito en JOIN LAN GAME, el lobby del anfitrión, una ronda completa de Nuketown, una partida de TranZit; todavía no entre dos Mac |
| Mundo del juego frente al tiempo real | **≈ 1.0×** | el reloj del servidor del propio juego frente al tiempo de pared |
| Conversión en el Mac del jugador | **cerca de 1 hora 45** en un M1 (solo la campaña: unos 45 minutos) | la campaña se puede jugar en cuanto se convierte; Zombies y el multijugador le siguen |
| Disco | pico de unos **10 GB**, se conservan unos **4 GB** | tras la conversión, solo permanecen los binarios enlazados |

La tasa de fotogramas cuenta las imágenes realmente presentadas en pantalla, verificadas con el Metal HUD. 60 es el límite de
la pantalla de 60 Hz del M1; las escenas pesadas pueden bajar de ahí. Los Mac más rápidos con pantalla de 120 Hz deberían
ir más alto, aún sin medir.

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-found-light.svg">
  <img src="docs/assets/art/es/title-found-dark.svg" alt="Lo que encontramos" height="76">
</picture>

**Trece bugs, cada uno medido antes y después. Tres de ellos:**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/found-light.svg">
  <img src="docs/assets/art/es/found-dark.svg" alt="De 43 a 58 fps: la GPU recibía todo el mapa en cada fotograma. De 8 a 0: un modo de redondeo hacía temblar la cámara. De 12 a 0: nuestro propio log causaba los tirones." width="100%">
</picture>

<details>
<summary><b>Los trece hallazgos</b>: el síntoma en pantalla, la causa medida, el efecto de la corrección</summary>


**F1 · El elevador ignoraba el modo de redondeo x87.** En Zombies, la vista en posición tumbada temblaba. `fistp` redondeaba al más cercano donde
el juego había pedido truncamiento, dentro del códec de red de la altura de la vista. La altura recibida por el cliente era
incorrecta en 8 muestras de 8, y en 0 de 8 tras un parche de Remill y una nueva elevación del códec.

**F2 · Un bit reservado de la palabra de control x87.** Una misión de la campaña se congelaba en un bucle de efectos, solo con hilos
reales. El elevador almacenaba el bit 6 de la palabra de control de forma distinta al hardware real. Un parche de una línea en Remill y cuatro
funciones del runtime vueltas a elevar lo solucionaron, sin ninguna ralentización.

**F3 · Un flag de característica de la CPU cambia el algoritmo.** Nuestro `IsProcessorFeaturePresent` respondía «sin SSE2», así que el runtime
de C tomaba su `ceil` x87, que redondeaba al más cercano bajo nuestro runtime. Un efecto muestreaba entonces el índice −1 para siempre: dos
misiones se congelaban.

**F4 · Nuestro propio log causaba el tirón.** Los parones de 170–430 ms eran el hilo de renderizado bloqueado en `write()`: nuestro log,
redirigido a un archivo en un disco casi lleno. Enviarlo por una tubería a un proceso hijo llevó los parones por ejecución
de 12 y 8 a 0 y 0.

**F5 · La traducción de shaders desplazaba constantes 4 bytes.** HLSLcc colocaba un `float2` tras un `float` en el offset 24 donde
Direct3D lo lee en el 20. Se vieron afectados 31 de 2664 shaders, entre ellos los ojos y las miras.

**F6 · La protección tiene que ejecutarse.** El menú de opciones se congelaba 8 veces de 8. Una comprobación de integridad reescribe su propia dirección
de retorno para apuntar a código descifrado en el heap, que el runtime ignoraba. Ejecutar ese código, como hace Windows, dio
3 de 3 sin congelaciones.

**F7 · Nuestras propias salvaguardas eran el obstáculo.** Una de ellas detenía el juego a los 28 segundos de partida. Las mayores
ganancias del proyecto vinieron de eliminar nuestras propias salvaguardas y el false sharing, no de código ingenioso.

**F8 · Un stub de API vacío parece un servicio roto.** Dos stubs que no devolvían nada (`CryptGenRandom`,
`StringFromGUID2`) parecían un fallo de red en Zombies.

**F9 · Las prioridades de los hilos forman parte del programa.** `SetThreadPriority` era un stub. Pasar la petición del mezclador
a macOS redujo los búferes de audio cortos de una ejecución de 908–1872 a 7–71, y los cortes de sonido con ellos.

**F10 · Skinning nativo, bit por bit.** El skinning por CPU reescrito en NEON da los mismos bits que el x86 original y llevó
una escena pesada de 17,8 a 30,3 fps.

**F11 · Los decals necesitan el depth bias del juego.** Las marcas de quemadura y la sangre aparecían o desaparecían con un ligero giro de la
cámara. El juego pide un depth bias en los decals; nuestra capa lo dejaba en cero. Pasar a Metal los valores del juego lo solucionó.

**F12 · El hilo de renderizado copiaba la geometría del nivel en cada fotograma.** En multijugador y Zombies copiaba entre 23 y 63 MB
de datos de vértices a la GPU por fotograma, casi todos estáticos. Mantener los búferes estáticos residentes en Metal redujo las copias a
3,5–5 MB por fotograma: multijugador 51,8 → 60 fps, Zombies 43,1 → 58,2. El mismo cambio no hace nada en la campaña,
donde el ritmo lo marca el hilo del planificador. Una aceleración solo ayuda al modo cuyo cuello de botella toca.

**F13 · Un falso inicio dentro de una sola instrucción costó la mitad de la tasa de fotogramas en combate.** En las primeras conversiones a partir de una
copia nueva de Steam, Zombies caía a 25 fps cada vez que el jugador disparaba. Funciones calientes se ejecutaban en el intérprete: el
catálogo situaba el inicio de la siguiente función dentro de la primera instrucción de una raíz, de modo que su barrido acotado
decodificaba cero bytes y la raíz se descartaba sin avisar. Barrer esas raíces sin la cota, como ya hacía el
elevador uno a uno, las devolvió al código traducido.

</details>

<a name="method"></a>

<details>
<summary><b>Método</b>: predecir y luego medir</summary>

**Predecir y luego medir.**

- Se escribe una predicción antes de leer el resultado: unas 1100 numeradas en el momento de esta beta.
- Al menos tres ejecuciones por configuración. El ruido entre ejecuciones es del 30–64 %, así que una diferencia inferior a un 40 % no se puede ver con n = 3.
- Un cambio debe demostrar que está activo: el log tiene que mostrar que se dispara.
- Una ejecución que nunca llega al nivel es una ejecución muerta, no un dato.
- La pantalla gana al log. Cuando la pantalla contradice a una sonda, la sonda está equivocada.

**Grabación y reproducción deterministas.** Con cada hilo del invitado como corrutina en un único hilo del anfitrión, la mayoría de las fuentes de
no determinismo desaparecen; la reproducción se comprueba contra la grabación, no se da por supuesta. Tres fronteras capturan toda la entrada externa: el despachador de importaciones, el vaciado de mensajes de la ventana y los
búferes de audio consumidos. El journal ocupa unos 16 MB. Permite ejecutar dos veces lo mismo cambiando exactamente un flag.

**El instrumento es lo que falla.** Por el camino se retiraron casi 200 hallazgos. La mayor parte
(31 %) fueron un instrumento que respondía a otra pregunta; el siguiente grupo (17 %), uno que no podía responder en absoluto. Así
que cada oráculo de aquí nombra su entrada y se niega a responder cuando falta.

**Sala limpia para las reglas de partida.** El multijugador y Zombies toman sus reglas de partida de un archivo de parche diario que Steam
ya no distribuye. El sustituto en [runtime/match_rules/](runtime/match_rules/) lo escribió un equipo que nunca vio el
script original: un equipo redactó una especificación de comportamiento a partir del juego, el otro escribió el código solo a partir de esa
especificación, y ambos solo se comunicaron mediante preguntas y respuestas escritas, conservadas con sus fechas.

**Quién hace qué.** Los agentes de IA aportan el rendimiento: escribir los shims, bisecar millones de llamadas por ejecución, leer decenas
de miles de líneas. El humano aporta el objetivo, las correcciones a partir de lo que realmente se ve en pantalla, y rechaza la
conclusión complaciente. Es un solo juego, meses de trabajo y mucha intervención manual.

</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-install-light.svg">
  <img src="docs/assets/art/es/title-install-dark.svg" alt="Instalación" height="76">
</picture>

Necesitas un Mac con Apple silicon, al menos **20 GB libres** (la conversión alcanza un pico de unos 10 GB y se conservan unos 4 GB), y
Steam para Mac con la sesión iniciada en la cuenta que posee el juego.

**macOS 26 o posterior: sin Terminal.** Descarga `Black Ops II.app` desde las [releases](https://github.com/adrbn/bo2-mac/releases)
y ábrela. Incluye sus propias herramientas de traducción (LLVM 17, Remill, Unicorn, libvpx, HLSLcc, capstone, compiladas con
[scripts/make_toolchain.sh](scripts/make_toolchain.sh)) y ningún archivo del juego. La primera vez, macOS ofrece instalar
las Command Line Tools gratuitas de Apple: haz clic en «Instalar» y luego en «Volver a intentar» en la ventana de la app.
Una vez al día, al iniciarse, la app busca una versión más reciente y ofrece instalarla. «Instalar, conservar esta versión» conserva
la app actual a su lado, renombrada con su versión, de modo que abrir esa permite volver atrás. Una actualización conserva lo que ya está
convertido y solo rehace lo que tocan sus cambios: una corrección del runtime vuelve a enlazar los tres modos en unos 3 minutos en un M1.

**macOS 14 o 15: desde la Terminal**, con Homebrew:

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

Abre `Black Ops II.app`, indícale la carpeta de tu juego y deja que convierta: cerca de 1 hora 45 en un M1, con la campaña primero en unos 45 minutos. La campaña se
puede jugar en cuanto se convierte: juégala entonces, y Zombies y el multijugador se convierten cuando los eliges por primera vez
en el menú del juego. De lo contrario, la conversión continúa con los tres. Si el disco baja de
8 GB libres, la conversión se detiene limpiamente y se reanuda donde estaba.

**Actualizar desde la Terminal, o si la conversión se detiene.** Ejecuta `git pull && scripts/make_app.sh --from-source` en la
carpeta del repositorio: lo ya convertido se conserva y la conversión se reanuda. Si aun así falla, abre un issue con el log
que indica.

El conversor solo acepta la compilación exacta de Steam, verificada mediante SHA-256. Los ejecutables de Steam están cifrados por el envoltorio
SteamStub de Valve y **este repositorio no ofrece ninguna forma de quitarlo**: el conversor espera las tres imágenes descifradas
en `~/.bo2-native/steam/` (`t6sp.exe.unpacked.exe`, `t6mp.exe.unpacked.exe`, `t6zm.exe.unpacked.exe`). Las generas
tú mismo a partir de la copia que compraste, con una herramienta aparte de tu elección. Solo debe desaparecer el envoltorio: los nombres de archivo
anteriores y la comprobación SHA-256 te dicen al instante si un archivo es correcto. No compartas nunca estos archivos.

**DLC.** El lanzador pregunta a tu cliente de Steam qué DLC posee tu cuenta, exactamente como hace el juego en Windows. Un mapa de DLC
se juega cuando lo posees y sus archivos están en la carpeta de tu juego.

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-limits-light.svg">
  <img src="docs/assets/art/es/title-limits-dark.svg" alt="Límites" height="76">
</picture>

- **Sin juego en línea.** El multijugador y Zombies funcionan contra el respondedor de tu Mac. Jugar juntos por LAN o Tailscale es experimental (consulta [Instalación](#install)). League Play se rechaza.
- **Las reglas de partida son nuestras.** Escritas en sala limpia (consulta [Método](#method)); el comportamiento puede diferir del original en
  algunos puntos.
- **Calor.** El Mac se calienta mucho durante sesiones largas (111–116 °C reportados en el M1). Juega enchufado: con batería,
  macOS limita el juego con dureza. Enchufarlo evita la ralentización, no el calor.
- **Primera partida en cada mapa.** En Zombies y multijugador, los shaders se traducen a Metal mientras carga el mapa, así que
  esa primera carga es más larga y el primer minuto aún puede dar algún tirón. En la campaña se traducen cuando
  aparecen por primera vez, así que la cinemática de carga se mantiene fluida y el primer paso por un lugar puede dar tirones. Todo
  se guarda en caché: la próxima vez carga rápido y va fluido.
- **Resolución.** El juego dibuja a 1920×1080, en una ventana de 1280×720 o a pantalla completa (⌘F).
- **Otros Mac.** Solo se ha medido un M1. También convierte y funciona en un M2 Pro (primer informe externo), pero no se afirma
  ninguna cifra para otros Mac.
- **Zombies.** Grief y Turned no se han probado. El cooperativo por LAN y la pantalla dividida local son experimentales.
- **Audio de macOS.** Cuando el `coreaudiod` del sistema no está sano, la campaña se atasca en su primer vídeo. Comprueba que
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` tarda aproximadamente 1 s; reiniciar el Mac lo soluciona.

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/title-next-light.svg">
  <img src="docs/assets/art/es/title-next-dark.svg" alt="Lo que viene" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/es/next-light.svg">
  <img src="docs/assets/art/es/next-dark.svg" alt="Ahora: dos Mac juntos. Pronto: shaders sin espera, más de 60 a 120 Hz, vibración. Más adelante: Grief y Turned, servidores crossplay." width="100%">
</picture>

1. **Tus informes**: modelo de Mac, tasa de fotogramas y qué falló, como [issues](https://github.com/adrbn/bo2-mac/issues). Sobre
   todo, dos Mac jugando juntos.
2. **Sin espera de shaders**: shaders compilados antes de la primera partida, para que la primera partida en un mapa ni espere ni dé tirones.
3. **Conversión más corta**: menos optimización para el código que rara vez se ejecuta. Los tres modos comparten solo el 4 % de
   sus funciones, así que convertir el código compartido una sola vez ganaría poco.
4. **Más rápido, sin calor**: la campaña está limitada por el hilo del planificador, el multijugador con 11 bots por el hilo del
   servidor. Reescrituras nativas de las funciones más calientes (la reverberación ya se ejecuta de forma nativa), y luego tasas de
   fotogramas superiores a 60 para pantallas de 120 Hz.
5. **Mandos**: una zona muerta del stick más pequeña ([#14](https://github.com/adrbn/bo2-mac/issues/14)), vibración, aim assist.
6. **Juntos**: Grief y Turned, una disposición más limpia de la pantalla dividida ([#14](https://github.com/adrbn/bo2-mac/issues/14)),
   y después juego en línea en servidores crossplay de la comunidad ([#17](https://github.com/adrbn/bo2-mac/issues/17)).
7. **Más adelante**: MetalFX, posprocesado al presentar el fotograma, texturas de reemplazo cargadas desde la propia copia del jugador,
   y sombras y oclusión ambiental con trazado de rayos en los Mac que lo tienen por hardware (M3 y posteriores).

<details>
<summary><b>Repositorio</b>: dónde está cada cosa</summary>

| ruta | qué contiene |
|---|---|
| [runtime/win32/](runtime/win32/) | el runtime de Win32: kernel32, el planificador, Direct3D 11, sonido, entrada, el respondedor del servicio local |
| [runtime/gfx/](runtime/gfx/) | el backend de Metal: presentación, caché de shaders, render targets |
| [runtime/match_rules/](runtime/match_rules/) | las reglas de partida de sala limpia para el multijugador y Zombies |
| [tools/](tools/) | el driver de elevación, el catálogo, las pasadas de IR, las herramientas de desensamblado y análisis |
| [tools/remill-patches/](tools/remill-patches/) | los parches aplicados sobre Remill v6.0.1 |
| [scripts/](scripts/) | `make_app.sh`, el instalador y conversor de Steam, los lanzadores; [scripts/lua/](scripts/lua/), las entradas de menú para jugar juntos |
| [third_party/HLSLcc](third_party/HLSLcc) | traducción de shaders de DXBC a Metal |
| [docs/](docs/) | el estado de la prerelease, la toolchain |

</details>

## Aviso legal

Para una copia que el usuario posee, en hardware que el usuario posee.

- No se usa código fuente del motor ni código filtrado.
- No se distribuye ni el binario de entrada ni la salida recompilada. No se incluye ningún archivo del juego: el jugador necesita su
  propia copia de Steam de Call of Duty: Black Ops II. El conversor solo acepta la compilación exacta de Steam (SHA-256), y
  la propiedad la comprueba cada vez que se inicia el juego el propio cliente de Steam del jugador: el juego se niega a ejecutarse cuando Steam
  no tiene la sesión iniciada o la cuenta no lo posee.
- La protección contra copia se ejecuta tal como la escribió el juego; no se parchea nada de ella. Este repositorio no ofrece ninguna forma
  de quitar el envoltorio SteamStub de Valve.
- El servicio en línea que espera el juego lo responde un respondedor local escrito a partir de las peticiones del propio juego: no
  se contacta con ningún servidor de Activision, no hay juego en línea, y la propiedad del juego sigue comprobándola el Steam del jugador.
  Jugar juntos va directamente entre los Mac de los jugadores, por su red o por Tailscale; no interviene ningún servidor.
  Las reglas de partida se escribieron en sala limpia.
- El código escrito aquí se licencia bajo GPL-3.0 ([LICENSE](LICENSE)).
- Unicorn (GPL-2.0) nunca se combina con código GPL-3.0 en un binario distribuido. La app incluye la biblioteca sin modificar de Unicorn
  como un archivo aparte junto a las demás herramientas; se enlaza con el binario del juego en el propio Mac del jugador
  ([tools/boot.py](tools/boot.py)), y ese binario nunca se distribuye. Cada release publica el código fuente de la
  versión exacta de Unicorn que incluye (`unicorn-<version>-source.tar.gz`), como exige la GPL-2.0. Las licencias de todas las
  herramientas incluidas están en la app, en `Contents/Resources/toolchain/licenses`.

Este es un proyecto no oficial de aficionados. Call of Duty y Black Ops son marcas registradas de Activision Publishing, Inc. Steam es una
marca registrada de Valve Corporation. Este proyecto no está afiliado a Activision, Treyarch, Microsoft ni Valve, ni cuenta con su respaldo o patrocinio.
Para jugar, compra el juego.

## Proyectos relacionados

- **Black Ops II en Switch y Windows**: [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx) de AlvaroEPena, la versión de Xbox 360 mediante recompilación estática. Sus
  códigos de unión y su forma de añadir entradas a los menús del juego marcaron el camino para JOIN LAN GAME aquí.
- **Black Ops III en Apple Silicon**: [bo3mac](https://github.com/mawlicious/bo3mac) de mawlicious, inspirado en bo2-mac. Un proyecto aparte, sin afiliación y no probado aquí.

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
