<div align="center">

<img src="docs/assets/art/it/hero.svg" alt="Black Ops II sul tuo Mac. Call of Duty: Black Ops II, ricompilato staticamente da x86 a 32 bit per Windows ad ARM64 nativo per macOS, costruito sul tuo Mac a partire dalla tua copia Steam." width="100%">

### Nativo su Apple silicon. Niente Windows, niente Wine, niente macchina virtuale.

<a href="#install"><img src="docs/assets/art/it/btn-download.svg" alt="Scarica" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/btn-watch-light.svg">  <img src="docs/assets/art/it/btn-watch-dark.svg" alt="Guardalo in azione" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/btn-together-light.svg">  <img src="docs/assets/art/it/btn-together-dark.svg" alt="Gioca insieme" height="52"></picture></a>

<a href="README.md">English</a> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <b>Italiano</b> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/it/tile-campaign.svg" alt="Campagna, 60 fps: tutte le missioni, fino ai titoli di coda" width="32%"> <img src="docs/assets/art/it/tile-zombies.svg" alt="Zombies, 60 fps: sei mappe, in singolo o in co-op" width="32%"> <img src="docs/assets/art/it/tile-multiplayer.svg" alt="Multiplayer, 60 fps: contro i bot, o con gli amici in LAN" width="32%">

<sub>60 fps su un M1 di base, il limite del suo schermo a 60 Hz. <a href="https://news.ycombinator.com/item?id=50449891">In evidenza su Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">ultima release</a></sub>

</div>

> [!IMPORTANT]
> **Nessun file del gioco e nessun codice di gioco tradotto in questo repository.** Trasforma la tua copia Steam di Black Ops II
> in un'app per il tuo Mac, sul tuo Mac. Ogni giocatore costruisce la propria, e non può essere condivisa. Progetto amatoriale non
> ufficiale, non affiliato a Activision, Treyarch o Microsoft. Per giocare, compra il gioco. Beta: leggi [che cosa è stato dimostrato e che cosa no](docs/PRERELEASE.md).

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-steps-light.svg">
  <img src="docs/assets/art/it/title-steps-dark.svg" alt="Tre passi" height="76">
</picture>

**Dalla tua cartella Steam al menu principale.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/steps-light.svg">
  <img src="docs/assets/art/it/steps-dark.svg" alt="1, scarica l'app. 2, indicale Steam. 3, gioca." width="100%">
</picture>

1. Scarica `Black Ops II.app` dalle [release](https://github.com/adrbn/bo2-mac/releases) e aprila: macOS 26 o successivo,
   senza Terminale. Su macOS 14 e 15, [costruiscila dal Terminale](#install).
2. Indicale la cartella del gioco su Steam. Converte il gioco sul tuo Mac: circa 1 ora e 45 su un M1, prima la campagna,
   in circa 45 minuti.
3. Gioca. Una volta al giorno l'app cerca una release più recente e si aggiorna da sola, rifacendo solo ciò che è cambiato.

<a name="play-together"></a>
<img src="docs/assets/art/it/together.svg" alt="Gioca insieme. Un codice, e i tuoi amici sono dentro. Stessa rete, o ovunque con Tailscale." width="100%">

**In LAN o con Tailscale.** Multiplayer e Zombies, dai menu del gioco stesso. L'host apre **CUSTOM GAMES** e attiva
**LAN GAME**: la riga mostra un codice come `NG8A-9TB8`, e una riga **TAILSCALE** mostra un secondo codice quando il Mac
è su [Tailscale](https://tailscale.com). Gli altri scelgono **JOIN LAN GAME** e digitano il codice. Nulla va su
internet, e LAN GAME resta disattivato finché l'host non lo attiva. Non ancora provato tra due Mac: raccontaci come va.

**Su un solo Mac.** Collega un secondo controller e premi Start o A nella lobby di Zombies: il giocatore 2 entra nella
metà inferiore dello schermo, come su console (circa 28 fps su un M1). Entrambi sono sperimentali.

<img src="docs/assets/art/it/stats.svg" alt="150.000 funzioni tradotte. 0 righe di Wine. 1 processo nativo." width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-how-light.svg">
  <img src="docs/assets/art/it/title-how-dark.svg" alt="Come funziona" height="76">
</picture>

**Il gioco viene tradotto una volta sola, prima dell'avvio. Poi gira come codice per Mac.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/how-light.svg">
  <img src="docs/assets/art/it/how-dark.svg" alt="Verifica, sollevamento, ripiegamento, runtime, thread" width="100%">
</picture>

bo2-mac prende i tre eseguibili di Black Ops II, la campagna (`t6sp.exe`), Zombies (`t6zm.exe`) e
il multiplayer (`t6mp.exe`), e ne trasforma in anticipo il codice macchina x86 in codice macchina ARM64.
[Remill](https://github.com/lifting-bits/remill) solleva ogni funzione in LLVM IR, una catena di passi nostri riscrive
quell'IR, e il risultato viene collegato a un runtime Win32 scritto a mano, il cui Direct3D 11 è disegnato da Metal. Non c'è
Wine e non c'è JIT: il gioco gira come codice nativo, in un solo processo. Circa 150.000 funzioni vengono tradotte nei
tre eseguibili. Solo le brevi sequenze che la protezione anticopia nasconde girano in un piccolo interprete x86, così come
qualsiasi codice che la traduzione ha mancato, quindi una lacuna è pensata per costare velocità anziché mandare in crash il gioco.

Black Ops II non è mai uscito per Mac, e su Apple Silicon prima non era davvero giocabile.
[AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II) lo indica come ingiocabile con
CrossOver e non supportato con Rosetta 2. Resta una macchina virtuale Windows ARM in Parallels, con segnalazioni
che vanno da 1 fotogramma al secondo nelle partite su un M1 Max a 60–80 su M3 e M4
([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)). Qui il gioco viene tradotto una volta sola, prima
dell'avvio, in un'app ARM64 nativa: 60 fotogrammi al secondo su un M1 di base, senza Windows e senza macchina virtuale. Essere
nativo significa anche poterlo correggere ed estendere come qualsiasi app per Mac: lo schermo condiviso, che la versione per PC non ha mai avuto, è
disponibile come opzione sperimentale in Zombies.

<details>
<summary><b>I cinque passi nel dettaglio</b>, la protezione anticopia e perché non Wine</summary>

In cinque passi, tutti sul Mac del giocatore:

1. **Verifica.** Il convertitore accetta solo l'esatta build Steam di ciascun eseguibile, verificata tramite SHA-256. Il
   launcher chiede al client Steam sul tuo Mac se l'account connesso possiede il gioco, e rifiuta in caso contrario.
2. **Catalogo e sollevamento.** Ghidra elenca le funzioni del tuo eseguibile; Remill v6.0.1 solleva ciascuna in
   LLVM IR. Cinque patch al lifter sono incluse in [tools/remill-patches/](tools/remill-patches/), tra cui la
   modalità di arrotondamento x87, e una che esegue un fork di un Remill già in esecuzione per ogni funzione invece di ricaricarne le semantiche x86.
3. **Ripiegamento.** L'IR di Remill è corretto ma lento: ogni accesso alla memoria guest, ogni flag e ogni push x87 è una chiamata o una scrittura
   in una struttura `State`. I nostri passi lo riscrivono prima di `clang -O2`: le letture e scritture guest vengono inlinate, le sequenze `lock`
   diventano atomiche hardware, il `ret` guest resta dentro il codice sollevato e lo stack x87 viene promosso a
   variabili locali.
4. **Runtime.** [runtime/](runtime/) implementa le importazioni Windows che il gioco chiama davvero, con arità stdcall esatte
   (quelle della Steam API prese dagli header pubblici di Valve). La memoria guest è un'unica mappatura da 4 GiB. Direct3D 11 è
   un livello fake-COM sopra Metal; gli shader DXBC passano per [HLSLcc](third_party/HLSLcc). XAudio2 va su CoreAudio, e
   i video sono decodificati nativamente con libvpx.
5. **Thread.** I thread guest partono come coroutine su un solo thread host, il che elimina la maggior parte delle fonti di
   non determinismo e rende un'esecuzione riproducibile. La configurazione veloce sposta il server, il backend di rendering, il mixaggio e la decodifica audio, e i worker dei job
   su veri thread host. ARM non è TSO, quindi servivano vere barriere di memoria.

**La protezione anticopia viene eseguita, non aggirata.** Il gioco nasconde i controlli di integrità dietro eccezioni hardware,
trap a passo singolo e codice che decifra nello heap. Una piccola macchina x86 costruita su Unicorn
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp), [heap_code.cpp](runtime/win32/heap_code.cpp)) esegue esattamente quelle
sequenze e restituisce il controllo al codice ricompilato. Nessun esito di controllo viene forzato e nessuna chiave viene inserita a mano.

**Una lacuna nella traduzione è pensata per costare velocità, non un crash.** Quando il gioco raggiunge codice x86 che non è mai stato sollevato, la
stessa macchina esegue i suoi byte originali ([interp.cpp](runtime/win32/interp.cpp)) e restituisce il controllo al
codice ricompilato al blocco tradotto, alla chiamata o al ritorno successivo. Ogni indirizzo interpretato viene registrato nel log (`[INTERP]`), e i
blocchi che si sa passare di lì vengono tradotti in anticipo e verificati istruzione per istruzione rispetto all'interprete.

**Il servizio online riceve risposta in locale.** Zombies e multiplayer si aspettano Demonware; un responder scritto a partire dalle
richieste del gioco ([dw_local.cpp](runtime/win32/dw_local.cpp)) risponde su lobby, storage e ticket sul tuo Mac.
Nulla lascia la macchina, tranne il traffico del gioco stesso tra i Mac dei giocatori una volta che un host attiva LAN GAME.

<details>
<summary>Perché non Wine, CrossOver, DXVK o DXMT?</summary>

Traducono le chiamate Windows a tempo di esecuzione e lasciano il codice x86 sotto Rosetta. Qui il codice x86 stesso non c'è più: è
codice macchina ARM64 prima che il gioco parta. DXVK e DXMT sono DLL PE che raggiungono il loro backend nativo tramite il meccanismo
unixlib di Wine; questo port non ha Wine, e il suo Direct3D 11 è un livello proprio sopra la memoria guest a 32 bit. Da fuori serviva solo la traduzione
degli shader, e HLSLcc, una semplice libreria C++, la copre.
</details>

</details>

<details>
<summary><b>Risultati misurati</b></summary>

| | misurato | condizioni |
|---|---|---|
| Campagna | **60 fps** | ogni missione si carica e si concatena fino ai titoli di coda; non tutte giocate dall'inizio alla fine |
| Zombies | **60 fps** | TranZit, Mob of the Dead, Nuketown, Origins, Buried, Die Rise, in singolo, attraverso i veri menu |
| Multiplayer contro i bot | **60 fps** | undici modalità di gioco attraverso i veri menu: un round completo, il tabellone, il ritorno alla lobby |
| Giocare insieme (LAN, Tailscale) | **2 giocatori** | due copie su un solo Mac: il codice digitato in JOIN LAN GAME, la lobby dell'host, un round completo di Nuketown, una partita a TranZit; non ancora tra due Mac |
| Mondo di gioco rispetto al tempo reale | **≈ 1,0×** | l'orologio del server del gioco rispetto al tempo reale |
| Conversione sul Mac del giocatore | **circa 1 ora e 45** su un M1 (la sola campagna: circa 45 minuti) | la campagna è giocabile non appena è convertita; Zombies e multiplayer seguono |
| Disco | picco di circa **10 GB**, circa **4 GB** conservati | dopo la conversione restano solo i binari collegati |

Il frame rate conta le immagini realmente presentate a schermo, verificate con il Metal HUD. 60 è il limite dello schermo
a 60 Hz dell'M1; le scene pesanti possono scendere sotto. I Mac più veloci con uno schermo a 120 Hz dovrebbero andare oltre,
ma non è ancora stato misurato.

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-found-light.svg">
  <img src="docs/assets/art/it/title-found-dark.svg" alt="Cosa abbiamo scoperto" height="76">
</picture>

**Tredici bug, ognuno misurato prima e dopo. Eccone tre:**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/found-light.svg">
  <img src="docs/assets/art/it/found-dark.svg" alt="Da 43 a 58 fps: la GPU riceveva tutta la mappa a ogni fotogramma. Da 8 a 0: un arrotondamento faceva tremare la visuale. Da 12 a 0: il nostro stesso log causava gli scatti." width="100%">
</picture>

<details>
<summary><b>Tutte e tredici le scoperte</b>: il sintomo a schermo, la causa misurata, l'effetto della correzione</summary>


**F1 · Il lifter ignorava la modalità di arrotondamento x87.** In Zombies la visuale da proni tremava. `fistp` arrotondava al più vicino dove
il gioco aveva chiesto il troncamento, dentro il codec di rete dell'altezza della visuale. L'altezza ricevuta dal client era
sbagliata in 8 campioni su 8, e in 0 su 8 dopo una patch di Remill e un nuovo sollevamento del codec.

**F2 · Un bit riservato della control word x87.** Una missione della campagna si bloccava in un ciclo di effetti, solo con thread
reali. Il lifter memorizzava il bit 6 della control word in modo diverso dall'hardware reale. Una patch di una riga a Remill e quattro
funzioni del runtime sollevate di nuovo l'hanno risolto, senza rallentamenti.

**F3 · Un flag di funzionalità della CPU cambia l'algoritmo.** Il nostro `IsProcessorFeaturePresent` rispondeva «no SSE2», quindi il runtime
C usava il suo `ceil` x87, che sotto il nostro runtime arrotondava al più vicino. Un effetto campionava poi l'indice −1 all'infinito: due
missioni si bloccavano.

**F4 · Il nostro stesso log causava lo scatto.** Gli scatti di 170–430 ms erano il thread di rendering bloccato in `write()`: il nostro log,
reindirizzato su un file in un disco quasi pieno. Inviarlo tramite una pipe a un processo figlio ha portato gli scatti per esecuzione da
12 e 8 a 0 e 0.

**F5 · La traduzione degli shader spostava le costanti di 4 byte.** HLSLcc posizionava un `float2` dopo un `float` all'offset 24 dove
Direct3D lo legge a 20. Sono stati colpiti 31 shader su 2.664, tra cui gli occhi e i reticoli.

**F6 · La protezione deve girare.** Il menu delle opzioni si bloccava 8 volte su 8. Un controllo di integrità riscrive il proprio indirizzo
di ritorno per puntare a codice decifrato nello heap, cosa che il runtime ignorava. Eseguire quel codice, come fa Windows, ha dato
3 su 3 senza blocchi.

**F7 · Le nostre stesse protezioni di sicurezza erano l'ostacolo.** Una nostra protezione fermava il gioco a 28 secondi di partita. I maggiori
guadagni del progetto sono venuti dalla rimozione delle nostre protezioni e del false sharing, non da codice ingegnoso.

**F8 · Uno stub API vuoto sembra un servizio guasto.** Due stub che non restituivano nulla (`CryptGenRandom`,
`StringFromGUID2`) sembravano un guasto di rete in Zombies.

**F9 · Le priorità dei thread fanno parte del programma.** `SetThreadPriority` era uno stub. Passare la richiesta del mixer a
macOS ha ridotto i buffer audio troppo corti di un'esecuzione da 908–1872 a 7–71, e con essi i vuoti nel suono.

**F10 · Skinning nativo, bit per bit.** Lo skinning su CPU riscritto in NEON dà gli stessi bit dell'x86 originale e ha portato
una scena pesante da 17,8 a 30,3 fps.

**F11 · I decal richiedono il depth bias del gioco.** I segni di bruciatura e il sangue comparivano o sparivano con una leggera rotazione della
camera. Il gioco chiede un depth bias sui decal; il nostro livello lo lasciava a zero. Passare a Metal i valori del gioco ha risolto.

**F12 · Il thread di rendering copiava la geometria del livello a ogni fotogramma.** In multiplayer e Zombies copiava 23–63 MB
di dati dei vertici alla GPU per fotogramma, in gran parte statici. Tenere i buffer statici residenti in Metal ha portato le copie a
3,5–5 MB per fotogramma: multiplayer 51,8 → 60 fps, Zombies 43,1 → 58,2. La stessa modifica non fa nulla nella campagna,
dove il ritmo è dettato dal thread dello scheduler. Un'ottimizzazione aiuta solo il modo il cui collo di bottiglia tocca.

**F13 · Una falsa partenza dentro una sola istruzione costava metà del frame rate in combattimento.** Nelle prime conversioni da una
copia Steam nuova, Zombies scendeva a 25 fps ogni volta che il giocatore sparava. Funzioni calde giravano nell'interprete: il
catalogo collocava l'inizio della funzione successiva dentro la prima istruzione di una radice, quindi la sua scansione limitata
decodificava zero byte e la radice veniva scartata senza una parola. Scansionare tali radici senza il limite, come già faceva il lifter
una per una, le ha rimesse nel codice tradotto.

</details>

<a name="method"></a>

<details>
<summary><b>Metodo</b>: prevedi, poi misura</summary>

**Prevedi, poi misura.**

- Una previsione viene scritta prima di leggere il risultato: circa 1.100 numerate al momento di questa beta.
- Almeno tre esecuzioni per configurazione. Il rumore tra un'esecuzione e l'altra è del 30–64%, quindi una differenza inferiore a circa il 40% non si vede con n = 3.
- Una modifica deve dimostrare di essere attiva: il log deve mostrare che scatta.
- Un'esecuzione che non raggiunge mai il livello è un'esecuzione morta, non un dato.
- Lo schermo batte il log. Quando lo schermo contraddice una sonda, la sonda ha torto.

**Registrazione e riproduzione deterministiche.** Con ogni thread guest come coroutine su un solo thread host, la maggior parte delle fonti di
non determinismo sparisce; la riproduzione viene verificata rispetto alla registrazione, non data per scontata. Tre confini catturano ogni input esterno: il dispatcher delle importazioni, lo svuotamento dei messaggi della finestra e i
buffer audio consumati. Il journal pesa circa 16 MB. Permette di eseguire due volte la stessa esecuzione cambiando esattamente un flag.

**Lo strumento è ciò che fallisce.** Quasi 200 risultati sono stati ritirati lungo il percorso. La quota maggiore
(31%) era uno strumento che rispondeva a una domanda diversa; la successiva (17%), uno che non poteva rispondere affatto. Perciò
ogni oracolo qui dichiara il suo input e si rifiuta di rispondere quando quell'input manca.

**Clean room per le regole di partita.** Multiplayer e Zombies prendono le loro regole di partita da un file di patch giornaliero che Steam
non distribuisce più. Il sostituto in [runtime/match_rules/](runtime/match_rules/) è stato scritto da un team che non ha mai visto lo
script originale: un team ha scritto una specifica comportamentale a partire dal gioco, l'altro ha scritto il codice solo da quella
specifica, e i due hanno comunicato solo tramite domande e risposte scritte, conservate con le rispettive date.

**Chi fa cosa.** Gli agenti IA forniscono la capacità di elaborazione: scrivere gli shim, fare bisezione su milioni di chiamate per esecuzione, leggere decine
di migliaia di righe. L'umano fornisce l'obiettivo, le correzioni basate su ciò che è davvero a schermo, e rifiuta la
conclusione lusinghiera. È un solo gioco, mesi di lavoro e un forte intervento manuale.

</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-install-light.svg">
  <img src="docs/assets/art/it/title-install-dark.svg" alt="Installazione" height="76">
</picture>

Ti servono un Mac Apple silicon, almeno **20 GB liberi** (la conversione ha un picco di circa 10 GB e ne restano circa 4) e
Steam per Mac connesso all'account che possiede il gioco.

**macOS 26 o successivo: senza Terminale.** Scarica `Black Ops II.app` dalle [release](https://github.com/adrbn/bo2-mac/releases)
e aprila. Include i propri strumenti di traduzione (LLVM 17, Remill, Unicorn, libvpx, HLSLcc, capstone, costruiti da
[scripts/make_toolchain.sh](scripts/make_toolchain.sh)) e nessun file del gioco. La prima volta, macOS propone di installare i
Command Line Tools gratuiti di Apple: clicca «Installa», poi «Riprova» nella finestra dell'app.
Una volta al giorno all'avvio, l'app cerca una release più recente e propone di installarla. «Installa, mantieni questa versione» conserva
l'app attuale accanto a quella nuova, rinominata con la sua versione, così aprendo quella si torna indietro. Un aggiornamento mantiene ciò che è già
convertito e rifà solo ciò che le sue modifiche toccano: una correzione del runtime ricollega le tre modalità in circa 3 minuti su un M1.

**macOS 14 o 15: dal Terminale**, con Homebrew:

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

Apri `Black Ops II.app`, indicale la cartella del gioco e lascia che converta: circa 1 ora e 45 su un M1, prima la campagna in circa 45 minuti. La campagna è
giocabile non appena è convertita: giocaci subito, e Zombies e multiplayer vengono convertiti la prima volta che li scegli
nel menu del gioco. Altrimenti la conversione prosegue su tutti e tre. Se il disco scende sotto
8 GB liberi, la conversione si ferma in modo pulito e riprende da dove era arrivata.

**Aggiornare dal Terminale, o se la conversione si ferma.** Esegui `git pull && scripts/make_app.sh --from-source` nella
cartella del repository: ciò che è già convertito viene conservato e la conversione riprende. Se continua a fallire, apri una
issue con il log che indica.

Il convertitore accetta solo l'esatta build Steam, verificata tramite SHA-256. Gli eseguibili Steam sono cifrati dal wrapper
SteamStub di Valve e **questo repository non offre alcun modo per rimuoverlo**: il convertitore si aspetta le tre immagini decifrate
in `~/.bo2-native/steam/` (`t6sp.exe.unpacked.exe`, `t6mp.exe.unpacked.exe`, `t6zm.exe.unpacked.exe`). Le prepari
tu stesso dalla copia che hai comprato, con uno strumento separato a tua scelta. Deve sparire solo il wrapper: i nomi dei file
qui sopra e la verifica SHA-256 ti dicono subito se un file è giusto. Non condividere mai questi file.

**DLC.** Il launcher chiede al tuo client Steam quali DLC possiede il tuo account, esattamente come fa il gioco su Windows. Una mappa DLC
si gioca quando la possiedi e i suoi file sono nella cartella del gioco.

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-limits-light.svg">
  <img src="docs/assets/art/it/title-limits-dark.svg" alt="Limiti" height="76">
</picture>

- **Niente gioco online.** Multiplayer e Zombies girano contro il responder sul tuo Mac. Giocare insieme in LAN o con Tailscale è sperimentale (vedi [Installazione](#install)). League Play viene rifiutato.
- **Le regole di partita sono nostre.** Scritte in una clean room (vedi [Metodo](#method)); il comportamento può differire dall'originale in
  alcuni punti.
- **Calore.** Il Mac si scalda molto durante le sessioni lunghe (111–116 °C segnalati sull'M1). Gioca con l'alimentatore collegato: a batteria,
  macOS limita pesantemente il gioco. Collegarlo evita il rallentamento, non il calore.
- **Prima partita su ogni mappa.** In Zombies e multiplayer, gli shader vengono tradotti per Metal mentre la mappa si carica, quindi
  quel primo caricamento è più lungo e il primo minuto può ancora avere qualche leggero scatto. Nella campagna vengono tradotti quando
  compaiono per la prima volta, quindi la cinematica di caricamento resta fluida e il primo passaggio in un luogo può scattare. Tutto
  viene messo in cache: la volta successiva si carica in fretta e gira fluido.
- **Risoluzione.** Il gioco disegna a 1920×1080, in una finestra 1280×720 o a schermo intero (⌘F).
- **Altri Mac.** È stato misurato un solo M1. Converte e gira anche su un M2 Pro (prima segnalazione esterna), ma non si dichiara
  alcun numero per gli altri Mac.
- **Zombies.** Grief e Turned non sono stati provati. La co-op in LAN e lo schermo condiviso locale sono sperimentali.
- **Audio di macOS.** Quando il `coreaudiod` di sistema non è in buono stato, la campagna si blocca sul primo video. Verifica che
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` duri circa 1 s; riavviare il Mac risolve.

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/title-next-light.svg">
  <img src="docs/assets/art/it/title-next-dark.svg" alt="Cosa viene dopo" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/it/next-light.svg">
  <img src="docs/assets/art/it/next-dark.svg" alt="Ora: due Mac insieme. Presto: shader senza attesa, oltre 60 a 120 Hz, vibrazione. Più avanti: Grief e Turned, server crossplay." width="100%">
</picture>

1. **Le tue segnalazioni**: modello di Mac, frame rate e che cosa si è rotto, come [issue](https://github.com/adrbn/bo2-mac/issues). Soprattutto,
   due Mac che giocano insieme.
2. **Niente attesa per gli shader**: shader costruiti prima della prima partita, così la prima partita su una mappa non aspetta e non scatta.
3. **Conversione più breve**: meno ottimizzazione per il codice che gira di rado. I tre modi condividono solo il 4 % delle loro
   funzioni, quindi convertire una volta sola il codice condiviso farebbe guadagnare poco.
4. **Più veloce, senza calore**: la campagna è limitata dal thread dello scheduler, il multiplayer con 11 bot dal thread del
   server. Riscritture native delle funzioni più calde (il riverbero gira già in nativo), poi frame rate oltre i 60 per gli
   schermi a 120 Hz.
5. **Controller**: una deadzone dello stick più piccola ([#14](https://github.com/adrbn/bo2-mac/issues/14)), vibrazione, aim assist.
6. **Insieme**: Grief e Turned, una disposizione più pulita dello schermo condiviso ([#14](https://github.com/adrbn/bo2-mac/issues/14)),
   poi il gioco online su server crossplay della community ([#17](https://github.com/adrbn/bo2-mac/issues/17)).
7. **Più avanti**: MetalFX, post-elaborazione al momento della presentazione del fotogramma, texture sostitutive caricate dalla copia
   del giocatore, e ombre e occlusione ambientale in ray tracing sui Mac che lo hanno in hardware (M3 e successivi).

<details>
<summary><b>Repository</b>: dove si trova ogni cosa</summary>

| percorso | che cosa contiene |
|---|---|
| [runtime/win32/](runtime/win32/) | il runtime Win32: kernel32, lo scheduler, Direct3D 11, audio, input, il responder del servizio locale |
| [runtime/gfx/](runtime/gfx/) | il backend Metal: presentazione, cache degli shader, render target |
| [runtime/match_rules/](runtime/match_rules/) | le regole di partita clean-room per multiplayer e Zombies |
| [tools/](tools/) | il driver di sollevamento, il catalogo, i passi IR, gli strumenti di disassemblaggio e analisi |
| [tools/remill-patches/](tools/remill-patches/) | le patch applicate sopra Remill v6.0.1 |
| [scripts/](scripts/) | `make_app.sh`, l'installer e convertitore Steam, i launcher; [scripts/lua/](scripts/lua/), le voci di menu per giocare insieme |
| [third_party/HLSLcc](third_party/HLSLcc) | traduzione degli shader da DXBC a Metal |
| [docs/](docs/) | lo stato della prerelease, la toolchain |

</details>

## Note legali

Per una copia posseduta dall'utente, su hardware posseduto dall'utente.

- Non vengono usati sorgenti del motore né codice trapelato.
- Né il binario di input né l'output ricompilato vengono distribuiti. Non è incluso alcun file del gioco: il giocatore ha bisogno della
  propria copia Steam di Call of Duty: Black Ops II. Il convertitore accetta solo l'esatta build Steam (SHA-256), e
  il possesso viene verificato a ogni avvio del gioco dal client Steam del giocatore: il gioco si rifiuta di partire quando Steam
  non è connesso o l'account non lo possiede.
- La protezione anticopia viene eseguita come l'ha scritta il gioco; nulla al suo interno viene rimosso con patch. Questo repository non offre alcun modo
  per rimuovere il wrapper SteamStub di Valve.
- Al servizio online che il gioco si aspetta risponde un responder locale scritto a partire dalle richieste del gioco stesso: nessun
  server Activision viene contattato, non c'è gioco online, e il possesso del gioco viene comunque verificato dallo Steam del giocatore.
  Giocare insieme passa direttamente tra i Mac dei giocatori, sulla loro rete o con Tailscale; nessun server è coinvolto.
  Le regole di partita sono state scritte in una clean room.
- Il codice scritto qui è distribuito con licenza GPL-3.0 ([LICENSE](LICENSE)).
- Unicorn (GPL-2.0) non viene mai combinato con codice GPL-3.0 in un binario distribuito. L'app include la libreria di Unicorn non modificata
  come file separato accanto agli altri strumenti; viene collegata al binario del gioco sul Mac del giocatore
  ([tools/boot.py](tools/boot.py)), e quel binario non viene mai distribuito. Ogni release pubblica i sorgenti dell'esatta
  versione di Unicorn che include (`unicorn-<version>-source.tar.gz`), come richiede la GPL-2.0. Le licenze di ogni
  strumento incluso si trovano nell'app, in `Contents/Resources/toolchain/licenses`.

Questo è un progetto amatoriale non ufficiale. Call of Duty e Black Ops sono marchi di Activision Publishing, Inc. Steam è un
marchio di Valve Corporation. Questo progetto non è affiliato a, approvato da né sponsorizzato da Activision, Treyarch,
Microsoft o Valve. Per giocare, compra il gioco.

## Progetti correlati

- **Black Ops II su Switch e Windows**: [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx) di AlvaroEPena, la versione Xbox 360 tramite ricompilazione statica. I suoi
  codici di ingresso e il suo modo di aggiungere voci ai menu del gioco hanno indicato la strada per JOIN LAN GAME qui.
- **Black Ops III su Apple Silicon**: [bo3mac](https://github.com/mawlicious/bo3mac) di mawlicious, ispirato a bo2-mac. Un progetto separato, non affiliato e non testato qui.

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
