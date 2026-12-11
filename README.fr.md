<div align="center">

<img src="docs/assets/art/fr/hero.svg" alt="Black Ops II sur votre Mac. Call of Duty: Black Ops II, recompilé statiquement de x86 32 bits Windows vers ARM64 macOS natif, construit sur votre Mac à partir de votre propre copie Steam." width="100%">

### Natif sur Apple silicon. Ni Windows, ni Wine, ni machine virtuelle.

<a href="#install"><img src="docs/assets/art/fr/btn-download.svg" alt="Télécharger" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/btn-watch-light.svg">  <img src="docs/assets/art/fr/btn-watch-dark.svg" alt="Le voir tourner" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/btn-together-light.svg">  <img src="docs/assets/art/fr/btn-together-dark.svg" alt="Jouer ensemble" height="52"></picture></a>

<a href="README.md">English</a> · <b>Français</b> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/fr/tile-campaign.svg" alt="Campagne, 60 i/s : chaque mission, jusqu'au générique de fin" width="32%"> <img src="docs/assets/art/fr/tile-zombies.svg" alt="Zombies, 60 i/s : six cartes, en solo ou en coopération" width="32%"> <img src="docs/assets/art/fr/tile-multiplayer.svg" alt="Multijoueur, 60 i/s : contre des bots, ou entre amis en LAN" width="32%">

<sub>60 i/s sur un M1 de base, la limite de son écran 60 Hz. <a href="https://news.ycombinator.com/item?id=50449891">À la une de Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">dernière version</a></sub>

</div>

> [!IMPORTANT]
> **Aucun fichier du jeu et aucun code de jeu traduit dans ce dépôt.** Il transforme votre propre copie Steam de Black Ops II
> en une app pour votre Mac, sur votre Mac. Chaque joueur construit la sienne, et elle ne peut pas être partagée. Projet de fan
> non officiel, sans lien avec Activision, Treyarch ni Microsoft. Pour jouer, achetez le jeu. Bêta : lisez [ce qui a été prouvé et ce qui ne l'a pas été](docs/PRERELEASE.md).

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-steps-light.svg">
  <img src="docs/assets/art/fr/title-steps-dark.svg" alt="Trois étapes" height="76">
</picture>

**De votre dossier Steam au menu principal.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/steps-light.svg">
  <img src="docs/assets/art/fr/steps-dark.svg" alt="1, téléchargez l'app. 2, indiquez-lui Steam. 3, jouez." width="100%">
</picture>

1. Téléchargez `Black Ops II.app` depuis les [releases](https://github.com/adrbn/bo2-mac/releases) et ouvrez-la : macOS 26 ou
   ultérieur, sans Terminal. Sur macOS 14 et 15, [construisez-la depuis le Terminal](#install).
2. Indiquez-lui le dossier de votre jeu Steam. Elle convertit le jeu sur votre Mac : environ 1 h 45 sur un M1, la campagne
   d'abord, en environ 45 minutes.
3. Jouez. Une fois par jour, l'app cherche une version plus récente et se met à jour, en ne refaisant que ce qui a changé.

<a name="play-together"></a>
<img src="docs/assets/art/fr/together.svg" alt="Jouer ensemble. Un code, et vos amis vous rejoignent. Même réseau, ou n'importe où via Tailscale." width="100%">

**En LAN ou via Tailscale.** Le multijoueur et Zombies, depuis les menus du jeu. L'hôte ouvre **CUSTOM GAMES** et active
**LAN GAME** : la ligne affiche un code comme `NG8A-9TB8`, et une ligne **TAILSCALE** affiche un second code quand le Mac
est sur [Tailscale](https://tailscale.com). Les autres choisissent **JOIN LAN GAME** et saisissent le code. Rien ne part sur
Internet, et LAN GAME reste désactivé tant que l'hôte ne l'active pas. Pas encore testé entre deux Mac : dites-nous ce que ça donne.

**Sur un seul Mac.** Branchez une seconde manette et appuyez sur Start ou A dans le salon Zombies : le joueur 2 rejoint la
partie sur la moitié basse de l'écran, comme sur console (environ 28 i/s sur un M1). Les deux sont expérimentaux.

<img src="docs/assets/art/fr/stats.svg" alt="150 000 fonctions traduites. 0 ligne de Wine. 1 processus natif." width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-how-light.svg">
  <img src="docs/assets/art/fr/title-how-dark.svg" alt="Comment ça marche" height="76">
</picture>

**Le jeu est traduit une seule fois, avant son démarrage. Ensuite, il tourne en code Mac.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/how-light.svg">
  <img src="docs/assets/art/fr/how-dark.svg" alt="Vérification, élévation, repliement, runtime, threads" width="100%">
</picture>

bo2-mac prend les trois exécutables de Black Ops II, la campagne (`t6sp.exe`), Zombies (`t6zm.exe`) et le
multijoueur (`t6mp.exe`), et transforme leur code machine x86 en code machine ARM64 en amont.
[Remill](https://github.com/lifting-bits/remill) élève chaque fonction en LLVM IR, une chaîne de passes maison réécrit
cet IR, et le résultat est lié à un runtime Win32 écrit à la main, dont le Direct3D 11 est dessiné par Metal. Il n'y a
ni Wine ni JIT : le jeu s'exécute en code natif, dans un seul processus. Environ 150 000 fonctions sont traduites sur les
trois exécutables. Seules les courtes séquences que la protection anticopie dissimule tournent dans un petit interpréteur x86, ainsi que
tout code que la traduction a manqué, de sorte qu'un trou est conçu pour coûter de la vitesse plutôt que faire planter le jeu.

Black Ops II n'est jamais sorti sur Mac, et sur Apple Silicon il n'était pas vraiment jouable jusqu'ici.
[AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II) le classe comme injouable sous
CrossOver et non pris en charge sous Rosetta 2. Reste une machine virtuelle Windows ARM dans Parallels, avec des retours
allant de 1 image par seconde en match sur un M1 Max à 60–80 sur M3 et M4
([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)). Ici, le jeu est traduit une seule fois, avant son
démarrage, en une app ARM64 native : 60 images par seconde sur un M1 de base, sans Windows et sans machine virtuelle. Être
natif signifie aussi qu'il peut être corrigé et étendu comme n'importe quelle app Mac : l'écran partagé, que la version PC n'a jamais eu, est
disponible comme option expérimentale dans Zombies.

<details>
<summary><b>Les cinq étapes en détail</b>, la protection anticopie, et pourquoi pas Wine</summary>

En cinq étapes, toutes sur le Mac du joueur :

1. **Vérification.** Le convertisseur n'accepte que le build Steam exact de chaque exécutable, vérifié par SHA-256. Le
   lanceur demande au client Steam de votre Mac si le compte connecté possède le jeu, et refuse dans le cas contraire.
2. **Catalogue et élévation.** Ghidra liste les fonctions de votre propre exécutable ; Remill v6.0.1 élève chacune en
   LLVM IR. Cinq correctifs du lifter sont embarqués dans [tools/remill-patches/](tools/remill-patches/), dont
   le mode d'arrondi x87, et un qui fait un fork d'un Remill déjà lancé pour chaque fonction au lieu de recharger sa sémantique x86.
3. **Repliement.** L'IR de Remill est correct mais lent : chaque accès mémoire invité, chaque flag et chaque push x87 est un appel ou une écriture
   dans une structure `State`. Nos passes le réécrivent avant `clang -O2` : les lectures et écritures invitées sont inlinées, les séquences `lock`
   deviennent des atomiques matérielles, le `ret` invité reste à l'intérieur du code élevé, et la pile x87 est promue en
   variables locales.
4. **Runtime.** [runtime/](runtime/) implémente les imports Windows que le jeu appelle réellement, avec les arités stdcall exactes
   (celles de l'API Steam tirées des en-têtes publics de Valve). La mémoire invitée est un unique mapping de 4 Gio. Direct3D 11 est
   une couche de faux COM au-dessus de Metal ; les shaders DXBC passent par [HLSLcc](third_party/HLSLcc). XAudio2 va vers CoreAudio, et
   les vidéos sont décodées nativement avec libvpx.
5. **Threads.** Les threads invités démarrent comme des coroutines sur un seul thread hôte, ce qui supprime la plupart des sources de
   non-déterminisme et rend une exécution rejouable. La configuration rapide déplace le serveur, le backend de rendu, le mixage et le décodage du son, et les workers de jobs
   vers de vrais threads hôtes. ARM n'est pas TSO, il a donc fallu de vraies barrières mémoire.

**La protection anticopie est exécutée, pas contournée.** Le jeu cache des contrôles d'intégrité derrière des exceptions matérielles,
des pièges de pas-à-pas et du code qu'il déchiffre dans le tas. Une petite machine x86 construite sur Unicorn
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp), [heap_code.cpp](runtime/win32/heap_code.cpp)) exécute exactement ces
séquences et rend la main au code recompilé. Aucun résultat de contrôle n'est forcé et aucune clé n'est posée à la main.

**Un trou dans la traduction est conçu pour coûter de la vitesse, pas un plantage.** Quand le jeu atteint du code x86 qui n'a jamais été élevé, la
même machine exécute ses octets d'origine ([interp.cpp](runtime/win32/interp.cpp)) et rend la main au code
recompilé au prochain bloc traduit, appel ou retour. Chaque adresse interprétée est journalisée (`[INTERP]`), et les
blocs connus pour passer par là sont traduits en amont et vérifiés instruction par instruction par rapport à l'interpréteur.

**Le service en ligne reçoit une réponse locale.** Zombies et le multijoueur attendent Demonware ; un répondeur écrit à partir des
requêtes du jeu lui-même ([dw_local.cpp](runtime/win32/dw_local.cpp)) répond pour le lobby, le stockage et les tickets sur votre Mac.
Rien ne quitte la machine, sauf le trafic propre au jeu entre les Mac des joueurs une fois qu'un hôte active LAN GAME.

<details>
<summary>Pourquoi pas Wine, CrossOver, DXVK ou DXMT ?</summary>

Ils traduisent les appels Windows à l'exécution et laissent le code x86 sous Rosetta. Ici, le code x86 lui-même a disparu : c'est du
code machine ARM64 avant même le démarrage du jeu. DXVK et DXMT sont des DLL PE qui atteignent leur backend natif par le mécanisme
unixlib de Wine ; ce portage n'a pas de Wine, et son Direct3D 11 est sa propre couche au-dessus de la mémoire invitée 32 bits. Seule la traduction
des shaders était nécessaire de l'extérieur, et HLSLcc, une simple bibliothèque C++, s'en charge.
</details>

</details>

<details>
<summary><b>Résultats mesurés</b></summary>

| | mesuré | conditions |
|---|---|---|
| Campagne | **60 i/s** | chaque mission se charge et enchaîne jusqu'au générique de fin ; toutes n'ont pas été jouées de bout en bout |
| Zombies | **60 i/s** | TranZit, Mob of the Dead, Nuketown, Origins, Buried, Die Rise, en solo, via les vrais menus |
| Multijoueur contre des bots | **60 i/s** | onze modes de jeu via les vrais menus : une manche complète, le tableau des scores, retour au lobby |
| Jouer ensemble (LAN, Tailscale) | **2 joueurs** | deux copies sur un seul Mac : le code saisi dans JOIN LAN GAME, le lobby de l'hôte, une manche complète sur Nuketown, une partie de TranZit ; pas encore entre deux Mac |
| Monde du jeu par rapport au temps réel | **≈ 1,0×** | l'horloge serveur propre au jeu comparée à l'horloge murale |
| Conversion sur le Mac du joueur | **environ 1 h 45** sur un M1 (la campagne seule : environ 45 minutes) | la campagne est jouable dès qu'elle est convertie ; Zombies et le multijoueur suivent |
| Disque | pic d'environ **10 Go**, environ **4 Go** conservés | après la conversion, seuls les binaires liés restent |

Le nombre d'images par seconde compte les images réellement présentées à l'écran, vérifiées avec le HUD Metal. 60 est la limite
de l'écran 60 Hz du M1 ; les scènes lourdes peuvent descendre en dessous. Les Mac plus rapides avec un écran 120 Hz devraient
monter plus haut, ce qui n'a pas encore été mesuré.

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-found-light.svg">
  <img src="docs/assets/art/fr/title-found-dark.svg" alt="Ce qu'on a trouvé" height="76">
</picture>

**Treize bugs, chacun mesuré avant et après. En voici trois :**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/found-light.svg">
  <img src="docs/assets/art/fr/found-dark.svg" alt="De 43 à 58 i/s : le GPU recevait toute la carte à chaque image. De 8 à 0 : un mode d'arrondi secouait la caméra. De 12 à 0 : notre propre journal causait les saccades." width="100%">
</picture>

<details>
<summary><b>Les treize constats</b> : le symptôme à l'écran, la cause mesurée, l'effet du correctif</summary>


**F1 · Le lifter ignorait le mode d'arrondi x87.** Dans Zombies, la vue à plat ventre tremblait. `fistp` arrondissait au plus proche là où
le jeu avait demandé la troncature, dans le codec réseau de la hauteur de vue. La hauteur reçue par le client était
fausse sur 8 échantillons sur 8, et sur 0 sur 8 après un correctif de Remill et une nouvelle élévation du codec.

**F2 · Un bit réservé du mot de contrôle x87.** Une mission de la campagne se figeait dans une boucle d'effets, uniquement avec de vrais
threads. Le lifter stockait le bit 6 du mot de contrôle différemment du vrai matériel. Un correctif d'une ligne de Remill et quatre
fonctions du runtime élevées à nouveau l'ont réglé, sans ralentissement.

**F3 · Un flag de fonctionnalité CPU change l'algorithme.** Notre `IsProcessorFeaturePresent` répondait « pas de SSE2 », si bien que le runtime
C utilisait son `ceil` x87, qui arrondissait au plus proche sous notre runtime. Un effet échantillonnait alors l'indice −1 indéfiniment : deux
missions se figeaient.

**F4 · Notre propre journal causait les saccades.** Des à-coups de 170–430 ms étaient le thread de rendu bloqué dans `write()` : notre journal,
redirigé vers un fichier sur un disque presque plein. L'envoyer par un tube vers un processus fils a fait passer les à-coups par exécution
de 12 et 8 à 0 et 0.

**F5 · La traduction des shaders décalait des constantes de 4 octets.** HLSLcc plaçait un `float2` après un `float` à l'offset 24 là où
Direct3D le lit à 20. 31 shaders sur 2 664 étaient touchés, dont les yeux et les réticules.

**F6 · La protection doit s'exécuter.** Le menu des options se figeait 8 fois sur 8. Un contrôle d'intégrité réécrit sa propre adresse
de retour pour pointer vers du code déchiffré dans le tas, ce que le runtime ignorait. Exécuter ce code, comme le fait Windows, a donné
3 sur 3 sans blocage.

**F7 · Nos propres garde-fous étaient l'obstacle.** Un de nos garde-fous arrêtait le jeu après 28 secondes de jeu. Les plus gros
gains du projet sont venus de la suppression de nos propres garde-fous et du faux partage, pas de code astucieux.

**F8 · Un stub d'API vide ressemble à un service en panne.** Deux stubs qui ne renvoyaient rien (`CryptGenRandom`,
`StringFromGUID2`) avaient l'air d'une panne réseau dans Zombies.

**F9 · Les priorités de thread font partie du programme.** `SetThreadPriority` était un stub. Transmettre la demande du mixeur à
macOS a fait passer les tampons audio trop courts d'une exécution de 908–1872 à 7–71, et les trous de son avec.

**F10 · Skinning natif, bit pour bit.** Le skinning CPU réécrit en NEON donne les mêmes bits que le x86 d'origine et a fait passer
une scène lourde de 17,8 à 30,3 i/s.

**F11 · Les décalcomanies ont besoin du depth bias du jeu.** Les traces de brûlure et le sang apparaissaient ou disparaissaient au moindre mouvement de
la caméra. Le jeu demande un depth bias sur les décalcomanies ; notre couche le laissait à zéro. Transmettre les valeurs du jeu à Metal a réglé le problème.

**F12 · Le thread de rendu copiait la géométrie du niveau à chaque image.** En multijoueur et dans Zombies, il copiait 23–63 Mo
de données de sommets vers le GPU par image, en grande partie statiques. Garder les tampons statiques résidents dans Metal a ramené les copies à
3,5–5 Mo par image : multijoueur 51,8 → 60 i/s, Zombies 43,1 → 58,2. Le même changement ne fait rien en campagne,
où le rythme est dicté par le thread d'ordonnancement. Une optimisation n'aide que le mode dont elle touche le goulot d'étranglement.

**F13 · Un faux départ à l'intérieur d'une seule instruction coûtait la moitié des images par seconde en combat.** Dans les premières conversions à partir d'une
copie Steam neuve, Zombies tombait à 25 i/s dès que le joueur tirait. Des fonctions chaudes tournaient dans l'interpréteur : le
catalogue plaçait le début de la fonction suivante à l'intérieur de la première instruction d'une racine, si bien que son balayage borné
décodait zéro octet et que la racine était abandonnée sans un mot. Balayer ces racines sans la borne, comme le faisait déjà le lifter
un par un, les a remises dans le code traduit.

</details>

<a name="method"></a>

<details>
<summary><b>Méthode</b> : prédire, puis mesurer</summary>

**Prédire, puis mesurer.**

- Une prédiction est écrite avant que le résultat soit lu : environ 1 100 numérotées à la date de cette bêta.
- Au moins trois exécutions par configuration. Le bruit d'une exécution à l'autre est de 30–64 %, donc une différence inférieure à environ 40 % n'est pas visible avec n = 3.
- Un changement doit prouver qu'il est actif : le journal doit montrer qu'il se déclenche.
- Une exécution qui n'atteint jamais le niveau est une exécution morte, pas un point de données.
- L'écran l'emporte sur le journal. Quand l'écran contredit une sonde, c'est la sonde qui a tort.

**Enregistrement et rejeu déterministes.** Chaque thread invité étant une coroutine sur un seul thread hôte, la plupart des sources de
non-déterminisme ont disparu ; le rejeu est vérifié par rapport à l'enregistrement, pas supposé. Trois frontières capturent toutes les entrées extérieures : le répartiteur d'imports, le drainage des messages de fenêtre, et les
tampons audio consommés. Le journal fait environ 16 Mo. Il permet de refaire la même exécution deux fois avec exactement un seul flag modifié.

**L'instrument est ce qui échoue.** Près de 200 constats ont été retirés en cours de route. La plus grande part
(31 %) venait d'un instrument qui répondait à une autre question ; la suivante (17 %), d'un instrument qui ne pouvait pas répondre du tout. Donc
chaque oracle ici nomme son entrée et refuse de répondre quand cette entrée manque.

**Clean room pour les règles de match.** Le multijoueur et Zombies tirent leurs règles de match d'un fichier de patch quotidien que Steam
ne distribue plus. Le remplaçant dans [runtime/match_rules/](runtime/match_rules/) a été écrit par une équipe qui n'a jamais vu le
script d'origine : une équipe a rédigé une spécification comportementale à partir du jeu, l'autre a écrit le code à partir de cette
seule spécification, et les deux ne se sont parlé que par questions et réponses écrites, conservées avec leurs dates.

**Qui fait quoi.** Les agents IA apportent le débit : écrire les shims, bissecter des millions d'appels par exécution, lire des dizaines
de milliers de lignes. L'humain apporte l'objectif, les corrections à partir de ce qui est réellement à l'écran, et refuse
la conclusion flatteuse. C'est un seul jeu, des mois de travail et beaucoup d'interventions manuelles.

</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-install-light.svg">
  <img src="docs/assets/art/fr/title-install-dark.svg" alt="Installation" height="76">
</picture>

Il vous faut un Mac Apple silicon, au moins **20 Go libres** (la conversion culmine à environ 10 Go et environ 4 Go restent), et
Steam pour Mac connecté au compte qui possède le jeu.

**macOS 26 ou ultérieur : sans Terminal.** Téléchargez `Black Ops II.app` depuis les [releases](https://github.com/adrbn/bo2-mac/releases)
et ouvrez-la. Elle embarque ses propres outils de traduction (LLVM 17, Remill, Unicorn, libvpx, HLSLcc, capstone, construits par
[scripts/make_toolchain.sh](scripts/make_toolchain.sh)) et aucun fichier du jeu. La première fois, macOS propose d'installer
les Command Line Tools gratuits d'Apple : cliquez sur « Installer », puis sur « Réessayer » dans la fenêtre de l'app.
Une fois par jour au lancement, l'app cherche une version plus récente et propose de l'installer. « Installer, garder cette version » conserve
l'app actuelle à côté, renommée avec sa version, de sorte qu'ouvrir celle-ci permet de revenir en arrière. Une mise à jour conserve ce qui est déjà
converti et ne refait que ce que ses changements touchent : un correctif du runtime relie à nouveau les trois modes en 3 minutes environ sur un M1.

**macOS 14 ou 15 : depuis le Terminal**, avec Homebrew :

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

Ouvrez `Black Ops II.app`, indiquez-lui le dossier de votre jeu et laissez-la convertir : environ 1 h 45 sur un M1, la campagne d'abord en environ 45 minutes. La campagne est
jouable dès qu'elle est convertie : jouez-y alors, et Zombies et le multijoueur sont convertis la première fois que vous les choisissez
dans le menu du jeu. Sinon, la conversion se poursuit sur les trois. Si le disque tombe sous
8 Go libres, la conversion s'arrête proprement et reprend là où elle en était.

**Mise à jour depuis le Terminal, ou si la conversion s'arrête.** Exécutez `git pull && scripts/make_app.sh --from-source` dans le
dossier du dépôt : ce qui est déjà converti est conservé et la conversion reprend. Si cela échoue encore, ouvrez une issue avec
le journal qu'elle indique.

Le convertisseur n'accepte que le build Steam exact, vérifié par SHA-256. Les exécutables Steam sont chiffrés par l'enveloppe
SteamStub de Valve et **ce dépôt ne fournit aucun moyen de la retirer** : le convertisseur attend les trois images déchiffrées
dans `~/.bo2-native/steam/` (`t6sp.exe.unpacked.exe`, `t6mp.exe.unpacked.exe`, `t6zm.exe.unpacked.exe`). Vous les produisez
vous-même à partir de la copie que vous avez achetée, avec un outil séparé de votre choix. Seule l'enveloppe doit disparaître : les noms de fichiers
ci-dessus et la vérification SHA-256 vous disent immédiatement si un fichier est bon. Ne partagez jamais ces fichiers.

**DLC.** Le lanceur demande à votre client Steam quels DLC votre compte possède, exactement comme le fait le jeu sous Windows. Une carte DLC
se joue quand vous la possédez et que ses fichiers sont dans le dossier de votre jeu.

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-limits-light.svg">
  <img src="docs/assets/art/fr/title-limits-dark.svg" alt="Limites" height="76">
</picture>

- **Pas de jeu en ligne.** Le multijoueur et Zombies tournent face au répondeur sur votre Mac. Jouer ensemble en LAN ou via Tailscale est expérimental (voir [Installation](#install)). Le League Play est refusé.
- **Les règles de match sont les nôtres.** Écrites en clean room (voir [Méthode](#method)) ; le comportement peut différer de l'original par
  endroits.
- **Chaleur.** Le Mac chauffe énormément pendant les longues sessions (111–116 °C relevés sur le M1). Jouez branché : sur batterie,
  macOS bride fortement le jeu. Brancher évite le ralentissement, pas la chaleur.
- **Première partie sur chaque carte.** Dans Zombies et le multijoueur, les shaders sont traduits pour Metal pendant le chargement de la carte, si bien que
  ce premier chargement est plus long et que la première minute peut encore saccader légèrement. En campagne, ils sont traduits à
  leur première apparition, donc la cinématique de chargement reste fluide et le premier passage dans un lieu peut saccader. Tout
  est mis en cache : la fois suivante, le chargement est rapide et le jeu fluide.
- **Résolution.** Le jeu dessine en 1920×1080, dans une fenêtre de 1280×720 ou en plein écran (⌘F).
- **Autres Mac.** Un seul M1 a été mesuré. La conversion et le jeu marchent aussi sur un M2 Pro (premier retour extérieur), mais aucun
  chiffre n'est avancé pour les autres Mac.
- **Zombies.** Grief et Turned n'ont pas été essayés. La coopération en LAN et l'écran partagé local sont expérimentaux.
- **Audio macOS.** Quand le `coreaudiod` du système est en mauvais état, la campagne se bloque sur sa première vidéo. Vérifiez que
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` dure environ 1 s ; redémarrer le Mac règle le problème.

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/title-next-light.svg">
  <img src="docs/assets/art/fr/title-next-dark.svg" alt="La suite" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/fr/next-light.svg">
  <img src="docs/assets/art/fr/next-dark.svg" alt="Maintenant : deux Mac ensemble. Bientôt : shaders sans attente, au-delà de 60 à 120 Hz, vibration. Plus tard : Grief et Turned, serveurs crossplay." width="100%">
</picture>

1. **Vos retours** : modèle de Mac, nombre d'images par seconde et ce qui a cassé, en [issues](https://github.com/adrbn/bo2-mac/issues). Avant
   tout, deux Mac qui jouent ensemble.
2. **Plus d'attente de shaders** : des shaders construits avant le premier match, pour que la première partie sur une carte n'attende ni ne saccade.
3. **Conversion plus courte** : moins d'optimisation pour le code qui s'exécute rarement. Les trois modes ne partagent que 4 % de leurs
   fonctions, donc convertir le code partagé une seule fois gagnerait peu.
4. **Plus rapide, sans chaleur** : la campagne est limitée par le thread d'ordonnancement, le multijoueur avec 11 bots par le thread
   serveur. Des réécritures natives des fonctions les plus chaudes (la réverbération tourne déjà en natif), puis des fréquences d'images
   au-delà de 60 pour les écrans 120 Hz.
5. **Manettes** : une zone morte du stick plus petite ([#14](https://github.com/adrbn/bo2-mac/issues/14)), la vibration, l'aim assist.
6. **Ensemble** : Grief et Turned, une disposition plus propre de l'écran partagé ([#14](https://github.com/adrbn/bo2-mac/issues/14)),
   puis le jeu en ligne sur des serveurs crossplay de la communauté ([#17](https://github.com/adrbn/bo2-mac/issues/17)).
7. **Plus tard** : MetalFX, le post-traitement à la présentation de l'image, des textures de remplacement chargées depuis la copie du
   joueur, et des ombres et une occlusion ambiante en ray tracing sur les Mac qui l'ont en matériel (M3 et suivants).

<details>
<summary><b>Dépôt</b> : où se trouve chaque chose</summary>

| chemin | ce qu'il contient |
|---|---|
| [runtime/win32/](runtime/win32/) | le runtime Win32 : kernel32, l'ordonnanceur, Direct3D 11, le son, les entrées, le répondeur du service local |
| [runtime/gfx/](runtime/gfx/) | le backend Metal : présentation, cache de shaders, cibles de rendu |
| [runtime/match_rules/](runtime/match_rules/) | les règles de match en clean room pour le multijoueur et Zombies |
| [tools/](tools/) | le pilote d'élévation, le catalogue, les passes d'IR, les outils de désassemblage et d'analyse |
| [tools/remill-patches/](tools/remill-patches/) | les correctifs embarqués par-dessus Remill v6.0.1 |
| [scripts/](scripts/) | `make_app.sh`, l'installeur et convertisseur Steam, les lanceurs ; [scripts/lua/](scripts/lua/), les entrées de menu pour jouer ensemble |
| [third_party/HLSLcc](third_party/HLSLcc) | traduction de shaders DXBC vers Metal |
| [docs/](docs/) | l'état de la préversion, la toolchain |

</details>

## Mentions légales

Pour une copie que l'utilisateur possède, sur un matériel que l'utilisateur possède.

- Aucun code source du moteur et aucun code ayant fuité ne sont utilisés.
- Ni le binaire d'entrée ni la sortie recompilée ne sont distribués. Aucun fichier du jeu n'est inclus : le joueur a besoin de sa
  propre copie Steam de Call of Duty: Black Ops II. Le convertisseur n'accepte que le build Steam exact (SHA-256), et
  la possession est vérifiée à chaque démarrage du jeu par le propre client Steam du joueur : le jeu refuse de s'exécuter quand Steam
  n'est pas connecté ou que le compte ne le possède pas.
- La protection anticopie est exécutée comme le jeu l'a écrite ; rien n'y est neutralisé. Ce dépôt ne fournit aucun moyen
  de retirer l'enveloppe SteamStub de Valve.
- Le service en ligne attendu par le jeu reçoit une réponse d'un répondeur local écrit à partir des requêtes du jeu lui-même : aucun
  serveur d'Activision n'est contacté, il n'y a pas de jeu en ligne, et la possession du jeu est toujours vérifiée par le Steam du joueur.
  Jouer ensemble passe directement entre les Mac des joueurs, par leur réseau ou Tailscale ; aucun serveur n'est impliqué.
  Les règles de match ont été écrites en clean room.
- Le code écrit ici est sous licence GPL-3.0 ([LICENSE](LICENSE)).
- Unicorn (GPL-2.0) n'est jamais combiné avec du code GPL-3.0 dans un binaire distribué. L'app embarque la bibliothèque non modifiée d'Unicorn
  comme fichier séparé à côté des autres outils ; elle est liée au binaire du jeu sur le Mac du joueur
  ([tools/boot.py](tools/boot.py)), et ce binaire n'est jamais distribué. Chaque release publie les sources de la
  version exacte d'Unicorn qu'elle embarque (`unicorn-<version>-source.tar.gz`), comme l'exige la GPL-2.0. Les licences de chaque
  outil embarqué se trouvent dans l'app, dans `Contents/Resources/toolchain/licenses`.

Ceci est un projet de fan non officiel. Call of Duty et Black Ops sont des marques d'Activision Publishing, Inc. Steam est une
marque de Valve Corporation. Ce projet n'est ni affilié à Activision, Treyarch, Microsoft ou Valve, ni approuvé ni parrainé par eux. Pour jouer, achetez le jeu.

## Projets liés

- **Black Ops II sur Switch et Windows** : [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx) par AlvaroEPena, la version Xbox 360 par recompilation statique. Ses
  codes de connexion et sa façon d'ajouter des entrées aux menus du jeu ont montré la voie pour JOIN LAN GAME ici.
- **Black Ops III sur Apple Silicon** : [bo3mac](https://github.com/mawlicious/bo3mac) par mawlicious, inspiré de bo2-mac. Un projet distinct, sans lien et non testé ici.

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>
