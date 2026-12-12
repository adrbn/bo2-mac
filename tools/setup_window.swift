// setup_window.swift <log> <pid> — first-launch window of the source-only app (make_app.sh --from-source). Every second it
// rereads the last "[prepare] NN %  step" line of the build_steam.sh log and shows the four steps, the time left
// and the battery state, in the Mac's language (9 languages, English otherwise). Exit codes read by the launcher:
// 0 = "Play" (boot built), 3 = "Try Again" (build_steam.sh resumes where it stopped), 1 = window closed (the
// preparation keeps going). The icon is the one read from the player's t6sp.exe (<log folder>/icon.png), else the app's own.
import AppKit
import IOKit.ps
import SwiftUI

let args = CommandLine.arguments
// setup_window.swift --accueil: the welcome window, before anything runs (make_app.sh): where the game folder is, and
// whether the three prepared exes are in ~/.bo2-native/steam. Prints the folder on stdout and exits 0; 1 = closed.
// setup_window.swift --icone <png>: draws our neutral mark (1024 px), make_app.sh's AppIcon. Never the game's logo.
if args.count == 3 && args[1] == "--icone" {
    exit(marque().tiffRepresentation.flatMap { NSBitmapImageRep(data: $0)?.representation(using: .png, properties: [:]) }
        .map { (try? $0.write(to: URL(fileURLWithPath: args[2]))) != nil } == true ? 0 : 1)
}
let accueil = args.count == 2 && args[1] == "--accueil"
let maison = ProcessInfo.processInfo.environment["HOME"] ?? NSHomeDirectory()   // the launcher's $HOME (NSHomeDirectory ignores it)
guard accueil || (args.count == 3 && pid_t(args[2]) != nil) else { exit(2) }
let pid = accueil ? 0 : pid_t(args[2])!
let journal = accueil ? maison + "/.bo2-native/app-local/preparation.log" : args[1]
let dossier = (journal as NSString).deletingLastPathComponent
// The last mode the conversion goes to (scripts/build_steam.sh, issue #3)
let demande = (try? String(contentsOfFile: dossier + "/boot_cache/conversion_target", encoding: .utf8))?
    .trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
let cible: String = demande == "sps" || demande == "zms" ? demande : "mps"

struct Etape { let cle: String; let debut, fin, minutes: Double }
// Bounds = the percentages build_steam.sh prints; minutes = an M1 with 4 performance cores
// (fresh lift, 2026-10-25; Steam: full run without interruption, 2026-11-01, then the forking remill of 2026-11-02:
// campaign measured at 61 min, Zombies and multiplayer = their 11-01 times minus the same lift saving, not measured).
let etapes = [
    Etape(cle: "e1", debut: 0, fin: 10, minutes: 6), Etape(cle: "s2", debut: 10, fin: 40, minutes: 61),
    Etape(cle: "s3", debut: 40, fin: 70, minutes: 36), Etape(cle: "s4", debut: 70, fin: 100, minutes: 50),
]

let textes: [String: [String: String]] = [
    "sous_titre": ["fr": "Première ouverture sur ce Mac", "en": "First launch on this Mac", "de": "Erster Start auf diesem Mac", "es": "Primera apertura en este Mac", "it": "Primo avvio su questo Mac", "pt": "Primeira abertura neste Mac", "pl": "Pierwsze uruchomienie na tym Macu", "ru": "Первый запуск на этом Mac", "ja": "このMacでの初回起動"],
    "pret": ["fr": "Prêt à jouer", "en": "Ready to play", "de": "Bereit zum Spielen", "es": "Listo para jugar", "it": "Pronto per giocare", "pt": "Pronto para jogar", "pl": "Gotowe do gry", "ru": "Готово к игре", "ja": "プレイの準備完了"],
    "intro": ["fr": "Votre jeu est un programme Windows pour processeur Intel. Il est traduit une seule fois pour votre puce Apple ; ensuite, il s'ouvre directement.", "en": "Your game is a Windows program for Intel processors. It gets translated once for your Apple chip; after that, it opens straight away.", "de": "Ihr Spiel ist ein Windows-Programm für Intel-Prozessoren. Es wird einmalig für Ihren Apple-Chip übersetzt; danach startet es sofort.", "es": "Su juego es un programa de Windows para procesadores Intel. Se traduce una sola vez para su chip de Apple; después se abre directamente.", "it": "Il Suo gioco è un programma Windows per processori Intel. Viene tradotto una sola volta per il Suo chip Apple; poi si apre subito.", "pt": "Seu jogo é um programa do Windows para processadores Intel. Ele é traduzido uma única vez para o seu chip Apple; depois, abre direto.", "pl": "Gra jest programem dla Windows na procesory Intel. Zostanie jednorazowo przetłumaczona na układ Apple tego Maca; potem uruchamia się od razu.", "ru": "Ваша игра — программа для Windows на процессорах Intel. Она переводится один раз для вашего чипа Apple; после этого запускается сразу.", "ja": "このゲームはIntelプロセッサ向けのWindowsプログラムです。お使いのAppleチップ向けに一度だけ変換すれば、次回からすぐに起動します。"],
    "s2": ["fr": "Campagne", "en": "Campaign", "de": "Kampagne", "es": "Campaña", "it": "Campagna", "pt": "Campanha", "pl": "Kampania", "ru": "Кампания", "ja": "キャンペーン"],
    "s2d": ["fr": "Traduction, optimisation et assemblage de ce mode", "en": "Translating, optimizing and assembling this mode", "de": "Dieser Modus wird übersetzt, optimiert und zusammengesetzt", "es": "Traduciendo, optimizando y ensamblando este modo", "it": "Traduzione, ottimizzazione e assemblaggio di questa modalità", "pt": "Traduzindo, otimizando e montando este modo", "pl": "Tłumaczenie, optymalizacja i składanie tego trybu", "ru": "Перевод, оптимизация и сборка этого режима", "ja": "このモードを翻訳、最適化、組み立て中"],
    "s3": ["fr": "Zombies", "en": "Zombies", "de": "Zombies", "es": "Zombis", "it": "Zombi", "pt": "Zumbis", "pl": "Zombie", "ru": "Зомби", "ja": "ゾンビ"],
    "s3d": ["fr": "Traduction, optimisation et assemblage de ce mode", "en": "Translating, optimizing and assembling this mode", "de": "Dieser Modus wird übersetzt, optimiert und zusammengesetzt", "es": "Traduciendo, optimizando y ensamblando este modo", "it": "Traduzione, ottimizzazione e assemblaggio di questa modalità", "pt": "Traduzindo, otimizando e montando este modo", "pl": "Tłumaczenie, optymalizacja i składanie tego trybu", "ru": "Перевод, оптимизация и сборка этого режима", "ja": "このモードを翻訳、最適化、組み立て中"],
    "s4": ["fr": "Multijoueur", "en": "Multiplayer", "de": "Mehrspieler", "es": "Multijugador", "it": "Multigiocatore", "pt": "Multijogador", "pl": "Tryb wieloosobowy", "ru": "Мультиплеер", "ja": "マルチプレイヤー"],
    "s4d": ["fr": "Traduction, optimisation et assemblage de ce mode", "en": "Translating, optimizing and assembling this mode", "de": "Dieser Modus wird übersetzt, optimiert und zusammengesetzt", "es": "Traduciendo, optimizando y ensamblando este modo", "it": "Traduzione, ottimizzazione e assemblaggio di questa modalità", "pt": "Traduzindo, otimizando e montando este modo", "pl": "Tłumaczenie, optymalizacja i składanie tego trybu", "ru": "Перевод, оптимизация и сборка этого режима", "ja": "このモードを翻訳、最適化、組み立て中"],
    "e1": ["fr": "Outils de traduction", "en": "Translation tools", "de": "Übersetzungswerkzeuge", "es": "Herramientas de traducción", "it": "Strumenti di traduzione", "pt": "Ferramentas de tradução", "pl": "Narzędzia tłumaczenia", "ru": "Инструменты перевода", "ja": "変換ツール"],
    "e1d": ["fr": "Compilation de Remill, le traducteur x86 → ARM, sur votre Mac", "en": "Remill, the x86 → ARM translator, is being built on your Mac", "de": "Remill, der x86-→-ARM-Übersetzer, wird auf Ihrem Mac gebaut", "es": "Compilando Remill, el traductor x86 → ARM, en su Mac", "it": "Compilazione di Remill, il traduttore x86 → ARM, sul Suo Mac", "pt": "Compilando o Remill, o tradutor x86 → ARM, no seu Mac", "pl": "Remill, tłumacz x86 → ARM, kompiluje się na tym Macu", "ru": "Remill, транслятор x86 → ARM, собирается на вашем Mac", "ja": "x86 → ARM 変換ツール Remill をこのMacでビルド中"],
    "batterie": ["fr": "Branchez votre Mac : sur batterie, la préparation est beaucoup plus lente.", "en": "Plug in your Mac: on battery, preparation is much slower.", "de": "Schließen Sie Ihren Mac ans Netzteil an: Im Akkubetrieb dauert die Vorbereitung viel länger.", "es": "Conecte su Mac a la corriente: con batería, la preparación es mucho más lenta.", "it": "Colleghi il Mac all'alimentazione: a batteria la preparazione è molto più lenta.", "pt": "Conecte seu Mac à energia: na bateria, a preparação é muito mais lenta.", "pl": "Zalecane jest podłączenie Maca do zasilania: na baterii przygotowanie trwa znacznie dłużej.", "ru": "Подключите Mac к сети: от батареи подготовка идёт намного медленнее.", "ja": "Macを電源に接続してください。バッテリー駆動では準備に大幅に時間がかかります。"],
    "fermer": ["fr": "Vous pouvez fermer cette fenêtre : la préparation continue, et le Mac ne se met pas en veille. Rouvrez Black Ops II pour la suivre.", "en": "You can close this window: preparation keeps going and your Mac won't sleep. Reopen Black Ops II to check on it.", "de": "Sie können dieses Fenster schließen: Die Vorbereitung läuft weiter und der Mac geht nicht in den Ruhezustand. Öffnen Sie Black Ops II erneut, um den Fortschritt zu sehen.", "es": "Puede cerrar esta ventana: la preparación continúa y el Mac no entrará en reposo. Vuelva a abrir Black Ops II para seguirla.", "it": "Può chiudere questa finestra: la preparazione continua e il Mac non va in stop. Riapra Black Ops II per seguirla.", "pt": "Você pode fechar esta janela: a preparação continua e o Mac não entra em repouso. Abra o Black Ops II de novo para acompanhar.", "pl": "To okno można zamknąć: przygotowanie trwa dalej, a Mac nie przejdzie w uśpienie. Postęp widać po ponownym otwarciu Black Ops II.", "ru": "Это окно можно закрыть: подготовка продолжится, а Mac не уйдёт в сон. Откройте Black Ops II снова, чтобы следить за ней.", "ja": "このウインドウは閉じても大丈夫です。準備は続き、Macはスリープしません。進み具合はBlack Ops IIを再度開くと確認できます。"],
    "fini": ["fr": "La traduction est faite", "en": "Translation complete", "de": "Übersetzung abgeschlossen", "es": "Traducción completada", "it": "Traduzione completata", "pt": "Tradução concluída", "pl": "Tłumaczenie zakończone", "ru": "Перевод завершён", "ja": "変換が完了しました"],
    "fini_texte": ["fr": "Les prochaines fois, Black Ops II s'ouvrira directement.", "en": "From now on, Black Ops II opens straight away.", "de": "Ab jetzt startet Black Ops II sofort.", "es": "A partir de ahora, Black Ops II se abrirá directamente.", "it": "D'ora in poi Black Ops II si aprirà subito.", "pt": "A partir de agora, o Black Ops II abre direto.", "pl": "Od teraz Black Ops II uruchamia się od razu.", "ru": "Теперь Black Ops II будет запускаться сразу.", "ja": "次回からBlack Ops IIはすぐに起動します。"],
    "jouer_campagne": ["fr": "Jouer à la campagne", "en": "Play the campaign", "de": "Kampagne spielen", "es": "Jugar la campaña", "it": "Gioca la campagna", "pt": "Jogar a campanha", "pl": "Zagraj w kampanię", "ru": "Играть в кампанию", "ja": "キャンペーンをプレイ"],
    "jouer_campagne_texte": ["fr": "La campagne est prête. Jouez-y maintenant : les autres modes seront convertis quand vous les choisirez dans le menu du jeu.", "en": "The campaign is ready. Play it now: the other modes get converted when you pick them in the game's menu.", "de": "Die Kampagne ist bereit. Spielen Sie sie jetzt: Die anderen Modi werden umgewandelt, wenn Sie sie im Spielmenü auswählen.", "es": "La campaña está lista. Juégala ya: los demás modos se convertirán cuando los elijas en el menú del juego.", "it": "La campagna è pronta. Giocala subito: le altre modalità verranno convertite quando le sceglierai nel menu del gioco.", "pt": "A campanha está pronta. Jogue agora: os outros modos serão convertidos quando você escolhê-los no menu do jogo.", "pl": "Kampania jest gotowa. Można w nią zagrać od razu: pozostałe tryby zostaną przekonwertowane po wybraniu ich w menu gry.", "ru": "Кампания готова. Играйте сейчас: остальные режимы будут преобразованы, когда вы выберете их в меню игры.", "ja": "キャンペーンの準備ができました。今すぐプレイできます。ほかのモードは、ゲームのメニューで選んだときに変換されます。"],
    "jouer": ["fr": "Jouer", "en": "Play", "de": "Spielen", "es": "Jugar", "it": "Gioca", "pt": "Jogar", "pl": "Graj", "ru": "Играть", "ja": "プレイ"],
    "echec": ["fr": "La préparation s'est arrêtée", "en": "Preparation stopped", "de": "Die Vorbereitung wurde angehalten", "es": "La preparación se detuvo", "it": "La preparazione si è interrotta", "pt": "A preparação parou", "pl": "Przygotowanie zostało przerwane", "ru": "Подготовка остановилась", "ja": "準備が停止しました"],
    "echec_garde": ["fr": "Ce qui est déjà fait est gardé : « Réessayer » reprend où elle s'est arrêtée.", "en": "Nothing done so far is lost: “Try Again” picks up where it stopped.", "de": "Bisherige Arbeit bleibt erhalten: „Erneut versuchen“ macht dort weiter, wo es aufgehört hat.", "es": "No se pierde nada de lo hecho: «Reintentar» continúa donde se detuvo.", "it": "Il lavoro già fatto non va perso: «Riprova» riprende da dove si era fermata.", "pt": "Nada do que já foi feito se perde: “Tentar novamente” continua de onde parou.", "pl": "Nic z dotychczasowej pracy nie przepada: „Spróbuj ponownie” wznawia od miejsca przerwania.", "ru": "Уже сделанное сохраняется: «Повторить» продолжит с места остановки.", "ja": "ここまでの処理は保持されます。「再試行」で中断したところから再開します。"],
    "echec_muet": ["fr": "La préparation s'est arrêtée sans dire pourquoi.", "en": "Preparation stopped without giving a reason.", "de": "Die Vorbereitung wurde ohne Angabe von Gründen beendet.", "es": "La preparación se detuvo sin indicar el motivo.", "it": "La preparazione si è interrotta senza indicare il motivo.", "pt": "A preparação parou sem informar o motivo.", "pl": "Przygotowanie zatrzymało się bez podania przyczyny.", "ru": "Подготовка остановилась без объяснения причины.", "ja": "理由が示されないまま準備が停止しました。"],
    "journal": ["fr": "Voir le journal", "en": "Show Log", "de": "Protokoll anzeigen", "es": "Ver registro", "it": "Mostra registro", "pt": "Ver registro", "pl": "Pokaż dziennik", "ru": "Показать журнал", "ja": "ログを表示"],
    "reessayer": ["fr": "Réessayer", "en": "Try Again", "de": "Erneut versuchen", "es": "Reintentar", "it": "Riprova", "pt": "Tentar novamente", "pl": "Spróbuj ponownie", "ru": "Повторить", "ja": "再試行"],
    "estimation": ["fr": "estimation en cours…", "en": "estimating…", "de": "wird geschätzt…", "es": "calculando…", "it": "stima in corso…", "pt": "calculando…", "pl": "szacowanie…", "ru": "оценка…", "ja": "残り時間を計算中…"],
    "moins_minute": ["fr": "moins d'une minute", "en": "less than a minute left", "de": "weniger als eine Minute", "es": "menos de un minuto", "it": "meno di un minuto", "pt": "menos de um minuto", "pl": "mniej niż minuta", "ru": "меньше минуты", "ja": "残り1分未満"],
    "min": ["fr": "environ %d min restantes", "en": "about %d min left", "de": "noch etwa %d Min.", "es": "unos %d min restantes", "it": "circa %d min rimanenti", "pt": "cerca de %d min restantes", "pl": "jeszcze ok. %d min", "ru": "осталось около %d мин", "ja": "残り約%d分"],
    "h": ["fr": "environ %d h %02d restantes", "en": "about %d h %02d min left", "de": "noch etwa %d Std. %02d Min.", "es": "unas %d h %02d min restantes", "it": "circa %d h %02d min rimanenti", "pt": "cerca de %d h %02d min restantes", "pl": "jeszcze ok. %d h %02d min", "ru": "осталось около %d ч %02d мин", "ja": "残り約%d時間%02d分"],
    "r_disque": ["fr": "Il faut au moins 8 Go libres sur le disque (il en reste %d). Libérez de la place, puis réessayez.", "en": "At least 8 GB of free disk space is needed (%d GB left). Free up some space, then try again.", "de": "Es werden mindestens 8 GB freier Speicher benötigt (noch %d GB frei). Bitte schaffen Sie Platz und versuchen Sie es erneut.", "es": "Se necesitan al menos 8 GB libres en el disco (quedan %d). Libere espacio y vuelva a intentarlo.", "it": "Servono almeno 8 GB liberi sul disco (ne restano %d). Liberi spazio e riprovi.", "pt": "São necessários pelo menos 8 GB livres no disco (restam %d). Libere espaço e tente de novo.", "pl": "Potrzeba co najmniej 8 GB wolnego miejsca na dysku (zostało %d). Należy zwolnić miejsce i spróbować ponownie.", "ru": "Нужно минимум 8 ГБ свободного места на диске (осталось %d). Освободите место и повторите.", "ja": "ディスクに8GB以上の空き容量が必要です（残り%dGB）。空き容量を増やしてから再試行してください。"],
    "r_outils": ["fr": "Il manque des outils de développement. Installez Homebrew (brew.sh), puis collez cette commande dans Terminal :", "en": "Some developer tools are missing. Install Homebrew (brew.sh), then paste this command into Terminal:", "de": "Es fehlen Entwicklerwerkzeuge. Installieren Sie Homebrew (brew.sh) und fügen Sie dann diesen Befehl im Terminal ein:", "es": "Faltan herramientas de desarrollo. Instale Homebrew (brew.sh) y pegue este comando en Terminal:", "it": "Mancano alcuni strumenti di sviluppo. Installi Homebrew (brew.sh), poi incolli questo comando nel Terminale:", "pt": "Faltam ferramentas de desenvolvimento. Instale o Homebrew (brew.sh) e cole este comando no Terminal:", "pl": "Brakuje narzędzi programistycznych. Należy zainstalować Homebrew (brew.sh), a potem wkleić to polecenie w Terminalu:", "ru": "Не хватает инструментов разработчика. Установите Homebrew (brew.sh), затем вставьте эту команду в Терминал:", "ja": "開発ツールが不足しています。Homebrew（brew.sh）をインストールしてから、次のコマンドをターミナルに貼り付けてください："],
    "r_clt": ["fr": "Il faut les outils de ligne de commande d'Apple (gratuits). Cliquez sur « Installer » dans la fenêtre que macOS vient d'ouvrir, attendez la fin de l'installation, puis cliquez sur « Réessayer ».", "en": "Apple's Command Line Tools are needed (free). Click “Install” in the window macOS just opened, wait for the installation to finish, then click “Try Again”.", "de": "Die Befehlszeilentools von Apple werden benötigt (kostenlos). Klicken Sie im Fenster, das macOS gerade geöffnet hat, auf „Installieren“, warten Sie das Ende der Installation ab und klicken Sie dann auf „Erneut versuchen“.", "es": "Se necesitan las herramientas de línea de comandos de Apple (gratuitas). Haga clic en «Instalar» en la ventana que macOS acaba de abrir, espere a que termine la instalación y luego haga clic en «Reintentar».", "it": "Servono gli strumenti da riga di comando di Apple (gratuiti). Clicchi su «Installa» nella finestra che macOS ha appena aperto, attenda la fine dell'installazione, poi clicchi su «Riprova».", "pt": "São necessárias as ferramentas de linha de comando da Apple (gratuitas). Clique em “Instalar” na janela que o macOS acabou de abrir, aguarde o fim da instalação e clique em “Tentar novamente”.", "pl": "Potrzebne są bezpłatne narzędzia wiersza poleceń Apple. Należy kliknąć „Zainstaluj” w oknie otwartym przez macOS, poczekać na koniec instalacji, a potem kliknąć „Spróbuj ponownie”.", "ru": "Нужны инструменты командной строки Apple (бесплатно). Нажмите «Установить» в окне, которое только что открыла macOS, дождитесь окончания установки, затем нажмите «Повторить».", "ja": "Appleのコマンドライン・デベロッパ・ツール（無料）が必要です。macOSが開いたウインドウで「インストール」をクリックし、インストールが終わったら「再試行」をクリックしてください。"],
    "installer": ["fr": "Installer les outils", "en": "Install the tools", "de": "Tools installieren", "es": "Instalar las herramientas", "it": "Installa gli strumenti", "pt": "Instalar as ferramentas", "pl": "Zainstaluj narzędzia", "ru": "Установить инструменты", "ja": "ツールをインストール"],
    "r_enveloppe": ["fr": "C'est bien la bonne version Steam, mais elle a encore son enveloppe SteamStub : seule l'enveloppe doit être retirée (README, Installation).", "en": "This is the right Steam version, but it still has its SteamStub wrapper: only the wrapper must be removed (README, Install).", "de": "Das ist die richtige Steam-Version, aber sie hat noch ihre SteamStub-Hülle: Nur die Hülle muss entfernt werden (README, Installation).", "es": "Es la versión de Steam correcta, pero aún tiene su envoltorio SteamStub: solo hay que quitar el envoltorio (README, instalación).", "it": "È la versione Steam giusta, ma ha ancora il suo involucro SteamStub: va rimosso solo l'involucro (README, installazione).", "pt": "É a versão da Steam certa, mas ainda tem o invólucro SteamStub: só o invólucro precisa ser removido (README, instalação).", "pl": "To właściwa wersja ze Steama, ale nadal ma opakowanie SteamStub: trzeba usunąć tylko opakowanie (README, instalacja).", "ru": "Это нужная версия из Steam, но на ней ещё обёртка SteamStub: снять нужно только обёртку (README, установка).", "ja": "正しいSteam版ですが、まだSteamStubのラッパーが付いています。ラッパーだけを外してください（README、インストール）。"],
    "r_build": ["fr": "Steam a mis à jour ce jeu : ce %@ est une version plus récente que celle que le portage traduit. Téléchargez chez Steam, avec votre compte, la version qu'il traduit : le Terminal s'ouvre pour la connexion à Steam (la première fois : mot de passe et code Steam Guard). Retirez ensuite seulement l'enveloppe SteamStub des trois fichiers obtenus (README, Installation), puis cliquez sur « Réessayer ».", "en": "Steam updated this game: this %@ is a newer build than the one the port translates. Download the build it translates from Steam, with your account: Terminal opens to sign in to Steam (the first time: password and Steam Guard code). Then remove only the SteamStub wrapper from the three files you get (README, Install), and click “Try Again”.", "de": "Steam hat dieses Spiel aktualisiert: Diese %@ ist eine neuere Version als die, die der Port übersetzt. Laden Sie mit Ihrem Konto die Version, die er übersetzt, von Steam herunter: Das Terminal öffnet sich für die Anmeldung bei Steam (beim ersten Mal: Passwort und Steam-Guard-Code). Entfernen Sie dann nur die SteamStub-Hülle der drei erhaltenen Dateien (README, Installation) und klicken Sie auf „Erneut versuchen“.", "es": "Steam actualizó este juego: este %@ es una versión más reciente que la que traduce el port. Descargue de Steam, con su cuenta, la versión que traduce: se abre Terminal para iniciar sesión en Steam (la primera vez: contraseña y código de Steam Guard). Después quite solo el envoltorio SteamStub de los tres archivos obtenidos (README, instalación) y haga clic en «Reintentar».", "it": "Steam ha aggiornato questo gioco: questo %@ è una versione più recente di quella che il port traduce. Scarichi da Steam, con il Suo account, la versione che traduce: si apre il Terminale per l'accesso a Steam (la prima volta: password e codice Steam Guard). Poi rimuova solo l'involucro SteamStub dai tre file ottenuti (README, installazione) e clicchi su «Riprova».", "pt": "A Steam atualizou este jogo: este %@ é uma versão mais nova do que a que o port traduz. Baixe da Steam, com a sua conta, a versão que ele traduz: o Terminal abre para entrar na Steam (na primeira vez: senha e código do Steam Guard). Depois remova só o invólucro SteamStub dos três arquivos obtidos (README, instalação) e clique em “Tentar novamente”.", "pl": "Steam zaktualizował tę grę: ten %@ to nowsza wersja niż ta, którą tłumaczy port. Wersję, którą tłumaczy, należy pobrać ze Steama na własne konto: otworzy się Terminal do logowania w Steamie (za pierwszym razem: hasło i kod Steam Guard). Następnie z trzech pobranych plików należy usunąć tylko opakowanie SteamStub (README, instalacja) i kliknąć „Spróbuj ponownie”.", "ru": "Steam обновил игру: этот %@ — более новая версия, чем та, которую переводит порт. Скачайте из Steam со своей учётной записью версию, которую он переводит: откроется Терминал для входа в Steam (в первый раз — пароль и код Steam Guard). Затем снимите с трёх полученных файлов только обёртку SteamStub (README, установка) и нажмите «Повторить».", "ja": "Steamでこのゲームが更新されました。この%@は、移植版が変換するバージョンより新しいビルドです。移植版が変換するバージョンを、ご自分のアカウントでSteamからダウンロードしてください。Steamへのサインイン用にターミナルが開きます（初回はパスワードとSteam Guardコード）。そのあと、手に入れた3つのファイルからSteamStubのラッパーだけを外し（README、インストール）、「再試行」をクリックしてください。"],
    "telecharger": ["fr": "Télécharger chez Steam", "en": "Download from Steam", "de": "Von Steam herunterladen", "es": "Descargar de Steam", "it": "Scarica da Steam", "pt": "Baixar da Steam", "pl": "Pobierz ze Steama", "ru": "Скачать из Steam", "ja": "Steamからダウンロード"],
    "r_exe": ["fr": "Ce %@ n'est pas la version que le portage sait traduire (README, Installation).", "en": "This %@ is not the version the port can translate (README, Install).", "de": "Diese %@ ist nicht die Version, die der Port übersetzen kann (README, Installation).", "es": "Este %@ no es la versión que el port sabe traducir (README, instalación).", "it": "Questo %@ non è la versione che il port sa tradurre (README, installazione).", "pt": "Este %@ não é a versão que o port sabe traduzir (README, instalação).", "pl": "Ten %@ to nie wersja, którą port potrafi przetłumaczyć (README, instalacja).", "ru": "Этот %@ — не та версия, которую умеет переводить порт (README, установка).", "ja": "この%@は移植版が変換できるバージョンではありません（README、インストール）。"],
    "d_fichiers": ["fr": "Fichiers compilés : %@ / %@", "en": "Files compiled: %@ / %@", "de": "Kompilierte Dateien: %@ / %@", "es": "Archivos compilados: %@ / %@", "it": "File compilati: %@ / %@", "pt": "Arquivos compilados: %@ / %@", "pl": "Skompilowane pliki: %@ / %@", "ru": "Скомпилировано файлов: %@ / %@", "ja": "コンパイル済みファイル：%@ / %@"],
    "signaler": ["fr": "Signaler le problème", "en": "Report the problem", "de": "Problem melden", "es": "Informar del problema", "it": "Segnala il problema", "pt": "Relatar o problema", "pl": "Zgłoś problem", "ru": "Сообщить о проблеме", "ja": "問題を報告"],
    // Welcome window (--accueil)
    "a_glisser": ["fr": "Glissez ici le dossier de Black Ops II", "en": "Drop the Black Ops II folder here", "de": "Ziehen Sie den Ordner von Black Ops II hierher", "es": "Arrastre aquí la carpeta de Black Ops II", "it": "Trascini qui la cartella di Black Ops II", "pt": "Arraste para cá a pasta do Black Ops II", "pl": "Folder Black Ops II można przeciągnąć tutaj", "ru": "Перетащите сюда папку Black Ops II", "ja": "Black Ops IIのフォルダをここにドラッグしてください"],
    "a_quel": ["fr": "Le dossier qui contient t6sp.exe. Avec Steam, il est d'habitude dans steamapps › common › Call of Duty Black Ops II.", "en": "The folder that contains t6sp.exe. With Steam, it is usually in steamapps › common › Call of Duty Black Ops II.", "de": "Der Ordner, der t6sp.exe enthält. Bei Steam liegt er meist unter steamapps › common › Call of Duty Black Ops II.", "es": "La carpeta que contiene t6sp.exe. Con Steam, suele estar en steamapps › common › Call of Duty Black Ops II.", "it": "La cartella che contiene t6sp.exe. Con Steam di solito si trova in steamapps › common › Call of Duty Black Ops II.", "pt": "A pasta que contém o t6sp.exe. Com a Steam, ela costuma ficar em steamapps › common › Call of Duty Black Ops II.", "pl": "Folder zawierający t6sp.exe. W Steamie zwykle znajduje się w steamapps › common › Call of Duty Black Ops II.", "ru": "Папка, в которой лежит t6sp.exe. В Steam она обычно находится в steamapps › common › Call of Duty Black Ops II.", "ja": "t6sp.exeが入っているフォルダです。Steamでは通常 steamapps › common › Call of Duty Black Ops II にあります。"],
    "a_choisir": ["fr": "Choisir…", "en": "Choose…", "de": "Auswählen…", "es": "Elegir…", "it": "Scegli…", "pt": "Escolher…", "pl": "Wybierz…", "ru": "Выбрать…", "ja": "選択…"],
    "a_invite": ["fr": "Choisissez le dossier de Black Ops II (celui qui contient t6sp.exe)", "en": "Choose the Black Ops II folder (the one containing t6sp.exe)", "de": "Wählen Sie den Ordner von Black Ops II (der t6sp.exe enthält)", "es": "Elija la carpeta de Black Ops II (la que contiene t6sp.exe)", "it": "Scelga la cartella di Black Ops II (quella che contiene t6sp.exe)", "pt": "Escolha a pasta do Black Ops II (a que contém o t6sp.exe)", "pl": "Folder Black Ops II (zawierający t6sp.exe)", "ru": "Выберите папку Black Ops II (в которой лежит t6sp.exe)", "ja": "Black Ops IIのフォルダ（t6sp.exeがあるフォルダ）を選択してください"],
    "a_trouve": ["fr": "Jeu trouvé sur ce Mac", "en": "Game found on this Mac", "de": "Spiel auf diesem Mac gefunden", "es": "Juego encontrado en este Mac", "it": "Gioco trovato su questo Mac", "pt": "Jogo encontrado neste Mac", "pl": "Znaleziono grę na tym Macu", "ru": "Игра найдена на этом Mac", "ja": "このMacでゲームが見つかりました"],
    "a_choisi": ["fr": "Dossier du jeu", "en": "Game folder", "de": "Spielordner", "es": "Carpeta del juego", "it": "Cartella del gioco", "pt": "Pasta do jogo", "pl": "Folder gry", "ru": "Папка игры", "ja": "ゲームフォルダ"],
    "a_autre": ["fr": "Un autre dossier…", "en": "Another folder…", "de": "Anderer Ordner…", "es": "Otra carpeta…", "it": "Un'altra cartella…", "pt": "Outra pasta…", "pl": "Inny folder…", "ru": "Другая папка…", "ja": "別のフォルダ…"],
    "a_pas_exe": ["fr": "Aucun t6sp.exe dans « %@ » : choisissez le dossier qui le contient.", "en": "No t6sp.exe in “%@”: choose the folder that contains it.", "de": "Keine t6sp.exe in „%@“: Wählen Sie den Ordner, der sie enthält.", "es": "No hay ningún t6sp.exe en «%@»: elija la carpeta que lo contiene.", "it": "Nessun t6sp.exe in «%@»: scelga la cartella che lo contiene.", "pt": "Nenhum t6sp.exe em “%@”: escolha a pasta que o contém.", "pl": "Brak t6sp.exe w „%@”: należy wybrać folder, który go zawiera.", "ru": "В «%@» нет t6sp.exe: выберите папку, в которой он лежит.", "ja": "「%@」にt6sp.exeがありません。t6sp.exeが入っているフォルダを選んでください。"],
    "a_exes": ["fr": "Les trois exécutables préparés", "en": "The three prepared executables", "de": "Die drei vorbereiteten Programmdateien", "es": "Los tres ejecutables preparados", "it": "I tre eseguibili preparati", "pt": "Os três executáveis preparados", "pl": "Trzy przygotowane pliki wykonywalne", "ru": "Три подготовленных исполняемых файла", "ja": "準備済みの3つの実行ファイル"],
    "a_manque": ["fr": "Il en manque dans ~/.bo2-native/steam. La section « Install » du README explique comment les préparer à partir de votre copie Steam. Cette fenêtre les voit dès qu'ils sont là.", "en": "Some are missing from ~/.bo2-native/steam. The “Install” section of the README explains how to prepare them from your Steam copy. This window sees them as soon as they are there.", "de": "In ~/.bo2-native/steam fehlen welche. Der Abschnitt „Install“ der README erklärt, wie Sie sie aus Ihrer Steam-Kopie vorbereiten. Dieses Fenster erkennt sie, sobald sie da sind.", "es": "Faltan algunos en ~/.bo2-native/steam. La sección «Install» del README explica cómo prepararlos a partir de su copia de Steam. Esta ventana los detecta en cuanto están ahí.", "it": "Ne mancano alcuni in ~/.bo2-native/steam. La sezione «Install» del README spiega come prepararli dalla Sua copia Steam. Questa finestra li vede appena ci sono.", "pt": "Faltam alguns em ~/.bo2-native/steam. A seção “Install” do README explica como prepará-los a partir da sua cópia da Steam. Esta janela os detecta assim que estiverem lá.", "pl": "Brakuje części z nich w ~/.bo2-native/steam. Sekcja „Install” w README wyjaśnia, jak je przygotować z własnej kopii ze Steama. To okno wykryje je, gdy tylko się tam pojawią.", "ru": "В ~/.bo2-native/steam не хватает файлов. Раздел «Install» в README объясняет, как подготовить их из вашей копии Steam. Это окно заметит их, как только они появятся.", "ja": "~/.bo2-native/steam に足りないファイルがあります。READMEの「Install」セクションに、お持ちのSteam版から準備する方法が書かれています。ファイルが置かれると、このウインドウはすぐに認識します。"],
    "a_ouvrir": ["fr": "Ouvrir le dossier", "en": "Open the folder", "de": "Ordner öffnen", "es": "Abrir la carpeta", "it": "Apri la cartella", "pt": "Abrir a pasta", "pl": "Otwórz folder", "ru": "Открыть папку", "ja": "フォルダを開く"],
    "a_readme": ["fr": "Lire le README", "en": "Read the README", "de": "README lesen", "es": "Leer el README", "it": "Leggi il README", "pt": "Ler o README", "pl": "Przeczytaj README", "ru": "Открыть README", "ja": "READMEを読む"],
    "a_continuer": ["fr": "Continuer", "en": "Continue", "de": "Weiter", "es": "Continuar", "it": "Continua", "pt": "Continuar", "pl": "Dalej", "ru": "Продолжить", "ja": "続ける"],
    "copier": ["fr": "Copier", "en": "Copy", "de": "Kopieren", "es": "Copiar", "it": "Copia", "pt": "Copiar", "pl": "Kopiuj", "ru": "Копировать", "ja": "コピー"],
]

// The Mac's language (fr, en, de, es, it, pt, pl, ru, ja), English otherwise.
let langue: String = {
    let l = String((Locale.preferredLanguages.first ?? "en").prefix(2))
    return textes["jouer"]![l] != nil ? l : "en"
}()
func t(_ cle: String) -> String { textes[cle]?[langue] ?? textes[cle]?["en"] ?? cle }
final class Modele: ObservableObject {
    @Published var pct = 0.0
    @Published var echec: String?
    @Published var commande: String?   // to paste into Terminal (missing tools, Homebrew build)
    @Published var outilsApple = false  // app build without Command Line Tools: a button reopens Apple's installer
    @Published var buildSteam = false  // newer Steam build in the game folder: a button opens get_steam_build.sh in Terminal
    @Published var fini = false
    @Published var campagnePrete = false   // Steam: the campaign is linked, playable before the other two modes
    @Published var surBatterie = false
    @Published var detail: String?     // what the running step is doing right now, read from its own log
    @Published var restant = t("estimation")
    private var entree: [Int: Date] = [:]   // when each step was seen starting (window open)
    private var facteur = 1.0               // actual / nominal speed, learnt on steps seen from start to end
    private var brut = -1.0                 // last percentage build_steam.sh printed
    private var depuis = Date()             // when it printed it (the log's modification time)

    func etape(_ p: Double) -> Int { etapes.lastIndex(where: { p >= $0.debut && p < $0.fin }) ?? (p >= 100 ? etapes.count : 0) }
    var indice: Int { etape(pct) }

    func lire() {
        let lignes = ((try? String(contentsOfFile: journal, encoding: .utf8)) ?? "").split(separator: "\n")
        if let l = lignes.last(where: { $0.hasPrefix("[prepare] ") }) {
            let reste = l.dropFirst("[prepare] ".count)
            if reste.hasPrefix("❌") {
                expliquer(String(reste.dropFirst().trimmingCharacters(in: .whitespaces)))
            } else if let n = Double(reste.prefix(while: { $0.isNumber })) {
                if n != brut {
                    brut = n
                    depuis = (try? FileManager.default.attributesOfItem(atPath: journal)[.modificationDate] as? Date) ?? Date()
                }
                let avant = indice
                pct = avancer()
                if indice != avant {
                    if let d = entree[avant], avant < etapes.count {
                        let reel = Date().timeIntervalSince(d) / 60
                        if reel > 1 { facteur = 0.5 * facteur + 0.5 * reel / etapes[avant].minutes }
                    }
                    entree[indice] = Date()
                }
            }
        }
        campagnePrete = FileManager.default.fileExists(atPath: dossier + "/boot_cache/sps/.fini")
        surBatterie = IOPSGetProvidingPowerSourceType(nil)?.takeUnretainedValue() as String? == kIOPSBatteryPowerValue
        detail = detailler(lignes)
        estimer()
        NSApp.dockTile.badgeLabel = fini || echec != nil ? nil : "\(Int(pct)) %"
        if kill(pid, 0) != 0 && echec == nil && !fini {
            if FileManager.default.isExecutableFile(atPath: dossier + "/boot_cache/\(cible)/boot") {
                fini = true
                NSSound(named: "Glass")?.play()
                NSApp.requestUserAttention(.criticalRequest)
            } else {   // died without a ❌ line (build_steam.sh refusal, crash): show its last words
                echec = t("echec_muet") + (lignes.last.map { "\n\n" + $0 } ?? "")
            }
        }
    }

    // build_steam.sh refusals are in English: the common ones are translated, the others shown as they are.
    private func expliquer(_ brut: String) {
        if brut.hasPrefix("less than 8 GB free"),
           let n = Int(brut.drop(while: { $0 != "(" }).dropFirst().prefix(while: { $0.isNumber })) {
            echec = String(format: t("r_disque"), n)
        } else if brut.hasPrefix("missing: Command Line Tools") {
            echec = t("r_clt"); outilsApple = true
        } else if brut.hasPrefix("missing: brew") {
            echec = t("r_outils"); commande = "brew install llvm@17 cmake ninja libvpx unicorn"
        } else if brut.hasPrefix("missing: pip3") {
            echec = t("r_outils"); commande = "pip3 install capstone"
        } else if brut.contains("is a newer Steam build than the one this port translates") {
            let fichier = brut.components(separatedBy: " is a newer").first.map { ($0 as NSString).lastPathComponent } ?? "t6sp.exe"
            echec = String(format: t("r_build"), fichier); buildSteam = true
        } else if brut.contains("still has its SteamStub wrapper") {
            echec = t("r_enveloppe")
        } else if brut.contains("is not the Steam build this port translates") {
            let fichier = brut.components(separatedBy: " is not").first.map { ($0 as NSString).lastPathComponent } ?? "t6sp.exe"
            echec = String(format: t("r_exe"), fichier.replacingOccurrences(of: ".unpacked.exe", with: ""))
        } else { echec = brut }
    }

    // Each step's tool counts its own progress in its log (build_steam.sh sends them to boot_cache/): show that count.
    private func detailler(_ lignes: [Substring]) -> String? {
        indice == 0 ? compte(queue(dossier + "/boot_cache/remill.log"), #"\[(\d+)/(\d+)\]"#, "d_fichiers") : nil
    }

    private func queue(_ f: String) -> String {   // the last 16 KB: some of these logs grow to megabytes
        guard let h = FileHandle(forReadingAtPath: f) else { return "" }
        defer { try? h.close() }
        let n = (try? h.seekToEnd()) ?? 0
        try? h.seek(toOffset: n > 16384 ? n - 16384 : 0)
        return String(decoding: h.readDataToEndOfFile(), as: UTF8.self)
    }

    private func compte(_ texte: String, _ motif: String, _ cle: String) -> String? {   // last "a/b" → localised "…: a / b"
        guard let m = try? NSRegularExpression(pattern: motif).matches(in: texte, range: NSRange(texte.startIndex..., in: texte)).last,
              let a = Range(m.range(at: 1), in: texte).flatMap({ Int(texte[$0]) }),
              let b = Range(m.range(at: 2), in: texte).flatMap({ Int(texte[$0]) }) else { return nil }
        return String(format: t(cle), a.formatted(), b.formatted())
    }

    // The script prints one line per step: in between, move on the clock (nominal minutes × learnt speed), never past
    // 95 % of what is left of the step, so the bar keeps moving without lying about the end.
    private func avancer() -> Double {
        let i = etape(brut)
        guard i < etapes.count else { return brut }
        let e = etapes[i]
        let minutes = e.minutes * (e.fin - brut) / (e.fin - e.debut) * facteur
        return brut + (e.fin - brut) * min(0.95, Date().timeIntervalSince(depuis) / 60 / max(minutes, 0.1))
    }

    private func estimer() {
        let i = indice
        guard i < etapes.count else { restant = ""; return }
        let e = etapes[i]
        let fait = (pct - e.debut) / (e.fin - e.debut)
        let min = (e.minutes * (1 - fait) + etapes[(i + 1)...].reduce(0) { $0 + $1.minutes }) * facteur
        restant = min < 1 ? t("moins_minute") : min < 60 ? String(format: t("min"), Int(min.rounded()))
            : String(format: t("h"), Int(min) / 60, Int(min) % 60)
    }
}

// --- Look: dark, full-bleed, the game's orange; Liquid Glass panels on macOS 26+, blur material before that.
let orange = Color(red: 1.0, green: 0.47, blue: 0.12)
let braise = Color(red: 0.55, green: 0.10, blue: 0.04)

extension View {
    @ViewBuilder func verre(_ rayon: CGFloat = 24) -> some View {
        if #available(macOS 26, *) {
            glassEffect(.regular, in: RoundedRectangle(cornerRadius: rayon, style: .continuous))
        } else {
            background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: rayon, style: .continuous))
        }
    }
}

// Two slow glows drifting on black. Radial gradients, not blurs: cheap while the Mac is busy translating.
struct Fond: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 20)) { tl in
            let s = tl.date.timeIntervalSinceReferenceDate
            ZStack {
                Color.black
                RadialGradient(colors: [orange.opacity(0.45), .clear], center: .center, startRadius: 0, endRadius: 340)
                    .frame(width: 680, height: 680).offset(x: 230 + 50 * cos(s / 7), y: -170 + 35 * sin(s / 5))
                RadialGradient(colors: [braise.opacity(0.7), .clear], center: .center, startRadius: 0, endRadius: 320)
                    .frame(width: 640, height: 640).offset(x: -260 + 60 * sin(s / 9), y: 220 + 30 * cos(s / 6))
                LinearGradient(colors: [.clear, .black.opacity(0.6)], startPoint: .top, endPoint: .bottom)
            }
        }
        .ignoresSafeArea()
    }
}

// Netflix-style primary button: white, bold, black text.
struct BoutonBlanc: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 17, weight: .bold)).foregroundStyle(.black)
            .padding(.horizontal, 26).padding(.vertical, 11)
            .background(.white.opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.97 : 1)
    }
}

// Secondary button: a glass capsule.
struct BoutonVerre: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold)).foregroundStyle(.white)
            .padding(.horizontal, 18).padding(.vertical, 9)
            .verre(12).opacity(configuration.isPressed ? 0.7 : 1)
    }
}

// One segment per step, filled with the step's share of the percentage, orange to light orange along the whole bar;
// a soft wave runs along the running step, so it visibly moves even while the step prints nothing for half an hour.
// No mask: a mask first drawn with nothing filled (window opened at 0 %) was never applied again, and the whole
// gradient showed as one full bar.
struct Segments: View {
    let pct: Double; let indice: Int
    let ecart: CGFloat = 8
    func part(_ i: Int) -> Double { min(max((pct - etapes[i].debut) / (etapes[i].fin - etapes[i].debut), 0), 1) }
    func teinte(_ x: Double) -> Color { Color(red: 1, green: 0.47 + 0.23 * x, blue: 0.12 + 0.18 * x) }   // x: 0…1 along the bar
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack {
                HStack(spacing: ecart) { ForEach(etapes.indices, id: \.self) { _ in Capsule().fill(.white.opacity(0.12)) } }
                GeometryReader { g in
                    let l = max(0, (g.size.width - ecart * CGFloat(etapes.count - 1)) / CGFloat(etapes.count))
                    let n = Double(etapes.count)
                    HStack(spacing: ecart) {
                        ForEach(etapes.indices, id: \.self) { i in
                            let x = Double(i) / n, fin = x + part(i) / n
                            Capsule().fill(LinearGradient(colors: [teinte(x), teinte(fin)], startPoint: .leading, endPoint: .trailing))
                                .frame(width: l * part(i)).frame(width: l, alignment: .leading)
                        }
                    }
                    .shadow(color: orange.opacity(0.6), radius: 5)
                    if indice < etapes.count {   // a soft wave runs along the running step only
                        let large = l * part(indice)
                        TimelineView(.animation(minimumInterval: 1.0 / 30)) { tl in
                            let x = tl.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 2.2) / 2.2
                            LinearGradient(colors: [.clear, .white.opacity(0.4), .clear], startPoint: .leading, endPoint: .trailing)
                                .frame(width: 70).offset(x: -70 + CGFloat(x) * (large + 70))
                        }
                        .frame(width: large, alignment: .leading).clipShape(Capsule())
                        .offset(x: CGFloat(indice) * (l + ecart))
                    }
                }
            }
            .frame(height: 5)
            HStack(alignment: .top, spacing: ecart) {
                ForEach(etapes.indices, id: \.self) { i in
                    Text(t(etapes[i].cle)).font(.system(size: 11, weight: i == indice ? .semibold : .regular))
                        .foregroundStyle(.white.opacity(i < indice ? 0.55 : i == indice ? 1 : 0.35))
                        .lineLimit(1).minimumScaleFactor(0.7).frame(maxWidth: .infinity, alignment: .leading)
                }
            }
        }
        .animation(.easeOut(duration: 0.6), value: pct)
    }
}

// A pre-filled GitHub issue (opened in the browser, the player reads it before sending): reason, Mac, end of the log.
// The home folder is replaced by ~ so the user name does not leave the Mac.
func ticket(_ raison: String) -> URL {
    var b = [CChar](repeating: 0, count: 128); var n = b.count
    sysctlbyname("machdep.cpu.brand_string", &b, &n, nil, 0)
    let fin = ((try? String(contentsOfFile: journal, encoding: .utf8)) ?? "").split(separator: "\n").suffix(40)
        .joined(separator: "\n").replacingOccurrences(of: NSHomeDirectory(), with: "~")
    let corps = """
        **What happened:** \(raison)

        **Mac:** \(String(cString: b)), \(ProcessInfo.processInfo.operatingSystemVersionString)

        **Last lines of preparation.log:**
        ```
        \(fin)
        ```
        """
    var u = URLComponents(string: "https://github.com/adrbn/bo2-mac/issues/new")!
    u.queryItems = [URLQueryItem(name: "title", value: "Preparation failed: " + raison.prefix(80)), URLQueryItem(name: "body", value: corps)]
    return u.url!
}

struct Entete: View {
    let texte: String
    var icone: NSImage = NSApp.applicationIconImage
    var body: some View {
        HStack(spacing: 20) {
            Image(nsImage: icone).resizable().interpolation(.high)
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                .shadow(color: orange.opacity(0.55), radius: 22)
            VStack(alignment: .leading, spacing: 4) {
                Text("Black Ops II").font(.system(size: 30, weight: .bold))
                Text(texte).font(.system(size: 15)).foregroundStyle(.white.opacity(0.6))
            }
        }
    }
}

struct Vue: View {
    @ObservedObject var m: Modele
    var body: some View {
        VStack(alignment: .leading, spacing: 30) {
            entete
            Group {
                if let raison = m.echec { panneauEchec(raison) } else if m.fini { panneauFini } else { panneauEnCours }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.98)))
        }
        .padding(.horizontal, 44).padding(.top, 52).padding(.bottom, 36)
        .frame(width: 720, alignment: .leading)
        .background { Fond() }   // behind, so it never sizes the window
        .animation(.spring(duration: 0.5), value: m.fini)
        .animation(.spring(duration: 0.5), value: m.echec)
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    var entete: some View { Entete(texte: t(m.fini ? "pret" : "sous_titre")) }

    var panneauEnCours: some View {
        VStack(alignment: .leading, spacing: 22) {
            Text(t("intro")).font(.system(size: 15)).foregroundStyle(.white.opacity(0.75))
                .fixedSize(horizontal: false, vertical: true)
            VStack(alignment: .leading, spacing: 24) {
                HStack(alignment: .firstTextBaseline) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text("\(Int(m.pct))").font(.system(size: 72, weight: .thin, design: .rounded))
                            .monospacedDigit().contentTransition(.numericText())
                            .animation(.easeOut, value: Int(m.pct))
                        Text("%").font(.system(size: 26, weight: .light, design: .rounded))
                    }
                    Spacer()
                    if m.indice < etapes.count {
                        VStack(alignment: .trailing, spacing: 4) {
                            Text(t(etapes[m.indice].cle)).font(.system(size: 18, weight: .semibold))
                            Text(t(etapes[m.indice].cle + "d")).font(.system(size: 13)).foregroundStyle(.white.opacity(0.6))
                                .multilineTextAlignment(.trailing)
                            if let d = m.detail {
                                Text(d).font(.system(size: 13, weight: .medium)).monospacedDigit().foregroundStyle(orange)
                                    .contentTransition(.numericText()).animation(.easeOut, value: d)
                            }
                        }
                    }
                }
                Segments(pct: m.pct, indice: m.indice)
                HStack(spacing: 16) {
                    Label(m.restant, systemImage: "clock").foregroundStyle(.white.opacity(0.7))
                    Spacer()
                    if m.surBatterie {
                        Label(t("batterie"), systemImage: "powerplug.fill").foregroundStyle(orange)
                            .multilineTextAlignment(.trailing)
                    }
                }.font(.system(size: 13, weight: .medium))
            }
            .padding(26).verre()
            if m.campagnePrete {   // 4 = stop the conversion and play the campaign (make_app.sh); it resumes at the next launch
                HStack(spacing: 16) {
                    Text(t("jouer_campagne_texte")).font(.system(size: 13)).foregroundStyle(.white.opacity(0.7))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer()
                    Button { exit(4) } label: { Label(t("jouer_campagne"), systemImage: "play.fill") }.buttonStyle(BoutonBlanc())
                }
            }
            Text(t("fermer")).font(.system(size: 12)).foregroundStyle(.white.opacity(0.45))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    var panneauFini: some View {
        VStack(alignment: .leading, spacing: 26) {
            HStack(spacing: 14) {
                Image(systemName: "checkmark.circle.fill").font(.system(size: 34)).foregroundStyle(orange)
                VStack(alignment: .leading, spacing: 4) {
                    Text(t("fini")).font(.system(size: 24, weight: .bold))
                    Text(t("fini_texte")).font(.system(size: 15)).foregroundStyle(.white.opacity(0.7))
                }
            }
            Button { exit(0) } label: { Label(t("jouer"), systemImage: "play.fill") }
                .buttonStyle(BoutonBlanc()).keyboardShortcut(.defaultAction)
        }
        .padding(.top, 10)
    }

    func panneauEchec(_ raison: String) -> some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 14) {
                Label(t("echec"), systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 20, weight: .bold)).foregroundStyle(Color(red: 1, green: 0.42, blue: 0.38))
                Text(raison).font(.system(size: 15)).textSelection(.enabled).fixedSize(horizontal: false, vertical: true)
                if let c = m.commande {
                    HStack(spacing: 12) {
                        Text(c).font(.system(size: 13, design: .monospaced)).textSelection(.enabled)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer()
                        Button {
                            NSPasteboard.general.clearContents()
                            NSPasteboard.general.setString(c, forType: .string)
                        } label: { Label(t("copier"), systemImage: "doc.on.doc") }
                            .buttonStyle(BoutonVerre())
                    }
                    .padding(12).background(.black.opacity(0.35), in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                }
                Text(t("echec_garde")).font(.system(size: 13)).foregroundStyle(.white.opacity(0.6))
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(26).frame(maxWidth: .infinity, alignment: .leading).verre()
            HStack {
                Button(t("journal")) { NSWorkspace.shared.open(URL(fileURLWithPath: journal)) }.buttonStyle(BoutonVerre())
                Button { NSWorkspace.shared.open(ticket(raison)) } label: { Label(t("signaler"), systemImage: "ladybug") }
                    .buttonStyle(BoutonVerre())
                if m.outilsApple {   // the window build_steam.sh's `xcode-select --install` opened, if the player closed it
                    Button { _ = try? Process.run(URL(fileURLWithPath: "/usr/bin/xcode-select"), arguments: ["--install"]) } label: {
                        Label(t("installer"), systemImage: "arrow.down.circle") }.buttonStyle(BoutonVerre())
                }
                if m.buildSteam {   // Terminal, where the player signs in to Steam (password, Steam Guard) themselves
                    Button {
                        let c = dossier + "/get_steam_build.command"
                        try? "#!/bin/bash\nexec bash '\(dossier)/scripts/get_steam_build.sh'\n".write(toFile: c, atomically: true, encoding: .utf8)
                        try? FileManager.default.setAttributes([.posixPermissions: 0o755], ofItemAtPath: c)
                        NSWorkspace.shared.open(URL(fileURLWithPath: c))
                    } label: { Label(t("telecharger"), systemImage: "arrow.down.circle") }.buttonStyle(BoutonVerre())
                }
                Spacer()
                Button { exit(3) } label: { Label(t("reessayer"), systemImage: "arrow.clockwise") }
                    .buttonStyle(BoutonBlanc()).keyboardShortcut(.defaultAction)
            }
        }
    }
}

// --- Welcome (--accueil): the game folder (found, dropped or picked) and the three exes install_steam.sh checks.
enum EtatExe { case absent, enveloppe, pret }
final class Bienvenue: ObservableObject {
    static let steam = maison + "/.bo2-native/steam"
    static let noms = ["t6sp.exe.unpacked.exe", "t6mp.exe.unpacked.exe", "t6zm.exe.unpacked.exe"]
    @Published var jeu: String? { didSet { if let j = jeu { icone(j) } } }   // the game folder
    @Published var trouve = false        // found on its own: confirmed in one click
    @Published var refus: String?        // the folder given has no t6sp.exe
    @Published var exes: [EtatExe] = []
    @Published var icone: NSImage?       // the game's, once read from its t6sp.exe
    var pret: Bool { jeu != nil && exes.allSatisfy { $0 == .pret } }
    init() { jeu = chercher(); trouve = jeu != nil; verifier(); if let j = jeu { icone(j) } }

    // The game's icon, read from its t6sp.exe as soon as the folder is known, in place of the app's own.
    private func icone(_ d: String) {
        let p = Process()
        p.executableURL = URL(fileURLWithPath: "/bin/bash")
        p.arguments = [dossier + "/scripts/game_icon.sh", d]
        try? p.run()   // verifier() picks up icon.png
    }

    // Same test as install_steam.sh.
    static func valide(_ d: String) -> Bool {
        FileManager.default.fileExists(atPath: d + "/t6sp.exe") && FileManager.default.fileExists(atPath: d + "/zone/all")
    }
    // The folder given before, then every Steam library (libraryfolders.vdf) and ~/Games, one level down. No Desktop,
    // Documents or Downloads: macOS would ask the player for access before anything is shown.
    private func chercher() -> String? {
        let h = maison, fm = FileManager.default
        var bases = [h + "/Library/Application Support/Steam/steamapps/common", h + "/Games"]
        if let vdf = try? String(contentsOfFile: h + "/Library/Application Support/Steam/steamapps/libraryfolders.vdf", encoding: .utf8),
           let re = try? NSRegularExpression(pattern: #""path"\s+"([^"]+)""#) {
            for m in re.matches(in: vdf, range: NSRange(vdf.startIndex..., in: vdf)) {
                if let r = Range(m.range(at: 1), in: vdf) { bases.append(String(vdf[r]) + "/steamapps/common") }
            }
        }
        let avant = ["game_dir", "jeu"].compactMap { try? String(contentsOfFile: h + "/.bo2-native/" + $0, encoding: .utf8) }
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        let candidats = avant + bases + bases.flatMap { b in ((try? fm.contentsOfDirectory(atPath: b)) ?? []).sorted().map { b + "/" + $0 } }
        return candidats.first(where: Bienvenue.valide)
    }
    func choisir(_ url: URL) {
        let d = url.lastPathComponent.lowercased() == "t6sp.exe" ? url.deletingLastPathComponent().path : url.path
        if Bienvenue.valide(d) { jeu = d; trouve = false; refus = nil } else { refus = String(format: t("a_pas_exe"), d) }
    }
    // Present, or still wrapped (the same test as install_steam.sh: ".bind" in the first 4 KB). The SHA-256 is
    // install_steam.sh's, which the preparation window explains if it fails.
    func verifier() {
        let e: [EtatExe] = Bienvenue.noms.map { n in
            guard let h = FileHandle(forReadingAtPath: Bienvenue.steam + "/" + n) else { return .absent }
            defer { try? h.close() }
            let debut = (try? h.read(upToCount: 4096)) ?? Data()
            return debut.isEmpty ? .absent : debut.range(of: Data(".bind".utf8)) != nil ? .enveloppe : .pret
        }
        if e != exes { exes = e }
        if icone == nil, let i = NSImage(contentsOfFile: dossier + "/icon.png") { icone = i; NSApp.applicationIconImage = i }
    }
    func parcourir() {
        let p = NSOpenPanel()
        p.canChooseDirectories = true; p.canChooseFiles = false; p.message = t("a_invite")
        p.beginSheetModal(for: win) { r in if r == .OK, let u = p.url { self.choisir(u) } }
    }
}

struct VueBienvenue: View {
    @ObservedObject var b: Bienvenue
    @State private var survol = false
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Entete(texte: t("sous_titre"), icone: b.icone ?? NSApp.applicationIconImage)   // the getter keeps its old object
            panneauJeu
            panneauExes
            HStack {
                Spacer()
                Button {
                    FileHandle.standardOutput.write(Data((b.jeu ?? "").utf8)); exit(0)
                } label: { Label(t("a_continuer"), systemImage: "arrow.right") }
                    .buttonStyle(BoutonBlanc()).keyboardShortcut(.defaultAction)
                    .disabled(!b.pret).opacity(b.pret ? 1 : 0.35)
            }
        }
        .padding(.horizontal, 44).padding(.top, 52).padding(.bottom, 36)
        .frame(width: 720, alignment: .leading)
        .background { Fond() }
        .animation(.spring(duration: 0.4), value: b.jeu)
        .animation(.spring(duration: 0.4), value: b.exes)
        .foregroundStyle(.white)
        .environment(\.colorScheme, .dark)
    }

    var panneauJeu: some View {
        VStack(alignment: .leading, spacing: 14) {
            if let d = b.jeu {
                HStack(spacing: 14) {
                    Image(systemName: "checkmark.circle.fill").font(.system(size: 26)).foregroundStyle(orange)
                    VStack(alignment: .leading, spacing: 3) {
                        Text(t(b.trouve ? "a_trouve" : "a_choisi")).font(.system(size: 15, weight: .semibold))
                        Text(d.replacingOccurrences(of: maison, with: "~")).font(.system(size: 12))
                            .foregroundStyle(.white.opacity(0.6)).lineLimit(1).truncationMode(.middle)
                    }
                    Spacer()
                    Button(t("a_autre")) { b.parcourir() }.buttonStyle(BoutonVerre())
                }
            } else {
                VStack(spacing: 10) {
                    Image(systemName: "folder.badge.plus").font(.system(size: 34)).foregroundStyle(orange)
                    Text(t("a_glisser")).font(.system(size: 17, weight: .semibold))
                    Text(t("a_quel")).font(.system(size: 13)).foregroundStyle(.white.opacity(0.6))
                        .multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
                    Button(t("a_choisir")) { b.parcourir() }.buttonStyle(BoutonVerre()).padding(.top, 4)
                }
                .frame(maxWidth: .infinity).padding(24)
                .background(survol ? orange.opacity(0.12) : .clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .strokeBorder(survol ? orange : .white.opacity(0.25), style: StrokeStyle(lineWidth: 1.5, dash: [6, 5])))
            }
            if let r = b.refus {
                Text(r).font(.system(size: 13)).foregroundStyle(Color(red: 1, green: 0.42, blue: 0.38))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading).verre()
        .dropDestination(for: URL.self) { urls, _ in
            guard let u = urls.first else { return false }
            b.choisir(u); return true
        } isTargeted: { survol = $0 }
    }

    var panneauExes: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(t("a_exes")).font(.system(size: 15, weight: .semibold))
            ForEach(Bienvenue.noms.indices, id: \.self) { i in
                let e = i < b.exes.count ? b.exes[i] : .absent
                HStack(spacing: 10) {
                    Image(systemName: e == .pret ? "checkmark.circle.fill" : e == .enveloppe ? "exclamationmark.circle.fill" : "circle.dashed")
                        .foregroundStyle(e == .absent ? .white.opacity(0.35) : orange)
                    Text(Bienvenue.noms[i]).font(.system(size: 13))
                        .foregroundStyle(.white.opacity(e == .pret ? 0.85 : 0.5))
                }
            }
            if !b.exes.allSatisfy({ $0 == .pret }) {
                Text(t(b.exes.contains(.enveloppe) ? "r_enveloppe" : "a_manque")).font(.system(size: 13))
                    .foregroundStyle(.white.opacity(0.7)).fixedSize(horizontal: false, vertical: true).padding(.top, 4)
                HStack {
                    Button(t("a_ouvrir")) {
                        try? FileManager.default.createDirectory(atPath: Bienvenue.steam, withIntermediateDirectories: true)
                        NSWorkspace.shared.open(URL(fileURLWithPath: Bienvenue.steam))
                    }.buttonStyle(BoutonVerre())
                    Button { NSWorkspace.shared.open(URL(string: "https://github.com/adrbn/bo2-mac#install")!) } label: {
                        Label(t("a_readme"), systemImage: "book") }.buttonStyle(BoutonVerre())
                }
            }
        }
        .padding(22).frame(maxWidth: .infinity, alignment: .leading).verre()
    }
}

// The mark shown until the game's icon is read from its t6sp.exe: a controller on the window's dark orange, ours.
func marque() -> NSImage {
    let c = 1024.0, r = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: Int(c), pixelsHigh: Int(c), bitsPerSample: 8,
                                         samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: r)
    let fond = NSBezierPath(roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: 185, yRadius: 185)
    NSGradient(colors: [NSColor(red: 0.30, green: 0.12, blue: 0.04, alpha: 1), NSColor(red: 0.04, green: 0.03, blue: 0.03, alpha: 1)])!
        .draw(in: fond, angle: -90)
    let conf = NSImage.SymbolConfiguration(pointSize: 400, weight: .regular)
        .applying(NSImage.SymbolConfiguration(paletteColors: [NSColor(red: 1, green: 0.47, blue: 0.12, alpha: 1)]))
    if let m = NSImage(systemSymbolName: "gamecontroller.fill", accessibilityDescription: nil)?.withSymbolConfiguration(conf) {
        m.draw(in: NSRect(x: (c - m.size.width) / 2, y: (c - m.size.height) / 2, width: m.size.width, height: m.size.height))
    }
    NSGraphicsContext.restoreGraphicsState()
    let i = NSImage(size: NSSize(width: 512, height: 512)); i.addRepresentation(r); return i
}

let app = NSApplication.shared
app.setActivationPolicy(.regular)
app.applicationIconImage = NSImage(contentsOfFile: dossier + "/icon.png") ?? marque()   // never the empty or folder icon
let modele = Modele()
let bienvenue = accueil ? Bienvenue() : nil
let win = NSWindow(contentRect: .zero, styleMask: [.titled, .closable, .fullSizeContentView], backing: .buffered, defer: false)
win.titlebarAppearsTransparent = true
win.titleVisibility = .hidden
win.isMovableByWindowBackground = true
win.appearance = NSAppearance(named: .darkAqua)
win.backgroundColor = .black
win.contentView = NSHostingView(rootView: bienvenue.map { AnyView(VueBienvenue(b: $0)) } ?? AnyView(Vue(m: modele)))
win.setContentSize(win.contentView!.fittingSize)
win.center()
win.makeKeyAndOrderFront(nil)
app.activate(ignoringOtherApps: true)
if !accueil { modele.lire() }
Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
    if let b = bienvenue { b.verifier() } else { modele.lire() }   // the exes may appear while the window is open
    let taille = win.contentView!.fittingSize   // the panel changes height (running / done / failed)
    if taille != win.contentLayoutRect.size { win.setContentSize(taille) }
}
NotificationCenter.default.addObserver(forName: NSWindow.willCloseNotification, object: win, queue: nil) { _ in exit(1) }
app.run()
