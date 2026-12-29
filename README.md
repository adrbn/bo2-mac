<div align="center">

<img src="docs/assets/art/hero.svg" alt="Black Ops II on your Mac. Call of Duty: Black Ops II, statically recompiled from 32-bit x86 Windows to native ARM64 macOS, built on your Mac from your own Steam copy." width="100%">

### Native on Apple silicon. No Windows, no Wine, no virtual machine.

<a href="#install"><img src="docs/assets/art/btn-download.svg" alt="Download" height="52"></a>&nbsp;
<a href="https://github.com/adrbn/bo2-mac/raw/main/docs/assets/gameplay.mp4"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/btn-watch-light.svg">  <img src="docs/assets/art/btn-watch-dark.svg" alt="Watch it run" height="52"></picture></a>&nbsp;
<a href="#play-together"><picture>  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/btn-together-light.svg">  <img src="docs/assets/art/btn-together-dark.svg" alt="Play together" height="52"></picture></a>

<b>English</b> · <a href="README.fr.md">Français</a> · <a href="README.es.md">Español</a> · <a href="README.pt-BR.md">Português</a> · <a href="README.de.md">Deutsch</a> · <a href="README.it.md">Italiano</a> · <a href="README.ru.md">Русский</a> · <a href="README.ja.md">日本語</a> · <a href="README.ko.md">한국어</a> · <a href="README.zh.md">中文</a>

<img src="docs/assets/art/tile-campaign.svg" alt="Campaign, 60 fps: every mission, to the end credits" width="32%"> <img src="docs/assets/art/tile-zombies.svg" alt="Zombies, 60 fps: six maps, solo or co-op" width="32%"> <img src="docs/assets/art/tile-multiplayer.svg" alt="Multiplayer, 60 fps: bots, or friends over LAN" width="32%">

<sub>60 fps on a base M1, the limit of its 60 Hz screen. <a href="https://news.ycombinator.com/item?id=50449891">Featured on Hacker News</a> · <a href="https://github.com/adrbn/bo2-mac/releases/latest">latest release</a></sub>

</div>

> [!IMPORTANT]
> **No game file and no translated game code in this repository.** It turns your own Steam copy of Black Ops II into
> an app for your Mac, on your Mac. Each player builds their own, and it may not be shared. Unofficial fan project, not
> affiliated with Activision, Treyarch or Microsoft. To play, buy the game. Beta: read [what has and has not been proven](docs/PRERELEASE.md).

<a name="three-steps"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-steps-light.svg">
  <img src="docs/assets/art/title-steps-dark.svg" alt="Three steps" height="76">
</picture>

**From your Steam folder to the main menu.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/steps-light.svg">
  <img src="docs/assets/art/steps-dark.svg" alt="1, download the app. 2, point it at Steam. 3, play." width="100%">
</picture>

1. Download `Black Ops II.app` from the [releases](https://github.com/adrbn/bo2-mac/releases) and open it (macOS 26
   or later; on 14 and 15, [build it from the Terminal](#install)).
2. Point it at your Steam game folder. It converts the game on your Mac: about 1 hour 45 on an M1, the campaign first.
3. Play. The app updates itself.

<a name="play-together"></a>
<img src="docs/assets/art/together.svg" alt="Play together. One code, and your friends are in. Same network, or anywhere over Tailscale." width="100%">

**Over LAN or Tailscale**, in multiplayer and Zombies, from the game's own menus:

1. The host opens **CUSTOM GAMES** and turns **LAN GAME** on. A code appears, such as `NG8A-9TB8`. On
   [Tailscale](https://tailscale.com), a **TAILSCALE** line shows a second code.
2. The others pick **JOIN LAN GAME** and type the code.

Nothing goes to the internet, and LAN GAME stays off until the host turns it on. Not yet tested between two Macs: tell
us how it goes.

**Online, through UNC** (in development, not in a release yet): online play uses
[Unbound Network Crossplay (UNC)](https://unc-bo2.fun/). You can find the network code and integration guides on
[GitHub](https://github.com/Unbound-Project/UNC-NetworkCode).

**On one Mac**, in Zombies: plug in a second controller and press Start or A on it in the lobby. Player 2 joins on the
bottom half of the screen (about 28 fps on an M1).

Both are experimental.

<img src="docs/assets/art/stats.svg" alt="150,000 functions translated. 0 lines of Wine. 1 native process." width="100%">

<a name="how-it-works"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-how-light.svg">
  <img src="docs/assets/art/title-how-dark.svg" alt="How it works" height="76">
</picture>

**The game is translated once, before it starts. Then it runs as Mac code.**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/how-light.svg">
  <img src="docs/assets/art/how-dark.svg" alt="Check, lift, fold, runtime, threads" width="100%">
</picture>

- **Ahead of time.** The three executables (campaign, Zombies, multiplayer) are turned from x86 into ARM64 machine
  code on your Mac, about 150,000 functions in all.
- **How.** [Remill](https://github.com/lifting-bits/remill) lifts each function to LLVM IR, our own passes make it fast,
  and a hand-written Win32 runtime runs it. Direct3D 11 is drawn by Metal.
- **Native.** No Wine, no JIT, no virtual machine: one Mac process.
- **Safety net.** Only the short sequences the copy protection hides, and any code the translation missed, run in a
  small x86 interpreter. A gap costs speed, not a crash.

**Why**

- Black Ops II never came out on Mac.
- Under CrossOver it is unplayable, under Rosetta 2 unsupported ([AppleGamingWiki](https://www.applegamingwiki.com/wiki/Call_of_Duty:_Black_Ops_II)).
- In a Parallels virtual machine, reports range from 1 fps on an M1 Max to 60–80 on M3 and M4
  ([MacGamingDB](https://macgamingdb.app/games/call-of-duty-black-ops-ii)).
- Here: 60 fps on a base M1, and it can grow like any Mac app: Zombies split screen, which the PC version never had.

<details>
<summary><b>The five steps in detail</b>, the copy protection, and why not Wine</summary>

In five steps, all on the player's Mac:

1. **Check.** The converter accepts only the exact Steam build of each executable, checked by SHA-256. The
   launcher asks the Steam client on your Mac whether the signed-in account owns the game, and refuses otherwise.
2. **Catalogue and lift.** Ghidra lists the functions of your own executable; Remill v6.0.1 lifts each one to
   LLVM IR. Five patches to the lifter are carried in [tools/remill-patches/](tools/remill-patches/), among them the
   x87 rounding mode, and one that forks a running Remill for each function instead of reloading its x86 semantics.
3. **Fold.** Remill's IR is correct but slow: every guest memory access, flag and x87 push is a call or a store
   into a `State` structure. Our passes rewrite it before `clang -O2`: guest reads and writes are inlined, `lock`
   sequences become hardware atomics, the guest `ret` stays inside the lifted code, and the x87 stack is promoted to
   locals.
4. **Runtime.** [runtime/](runtime/) implements the Windows imports the game really calls, with exact stdcall
   arities (the Steam API ones taken from Valve's public headers). Guest memory is one 4 GiB mapping. Direct3D 11 is
   a fake-COM layer over Metal; DXBC shaders go through [HLSLcc](third_party/HLSLcc). XAudio2 goes to CoreAudio, and
   the videos are decoded natively with libvpx.
5. **Threads.** Guest threads start as coroutines on one host thread, which removes most sources of
   non-determinism and makes a run replayable. The fast configuration moves the server, the render backend, sound mixing and decoding, and the job
   workers onto real host threads. ARM is not TSO, so this needed real memory barriers.

**The copy protection is executed, not bypassed.** The game hides integrity checks behind hardware exceptions,
single-step traps and code it decrypts into the heap. A small x86 machine built on Unicorn
([x86_guest_vm.cpp](runtime/win32/x86_guest_vm.cpp), [heap_code.cpp](runtime/win32/heap_code.cpp)) runs exactly those
sequences and hands control back to the recompiled code. No check result is forced and no key is placed by hand.

**A hole in the translation is built to cost speed, not a crash.** When the game reaches x86 code that was never lifted, the
same machine runs its original bytes ([interp.cpp](runtime/win32/interp.cpp)) and gives control back to the
recompiled code at the next translated block, call or return. Each interpreted address is logged (`[INTERP]`), and the
blocks known to run there are translated ahead of time and checked instruction by instruction against the interpreter.

**The online service is answered locally.** Zombies and multiplayer expect Demonware; a responder written from the
game's own requests ([dw_local.cpp](runtime/win32/dw_local.cpp)) answers the lobby, storage and ticket on your Mac.
Nothing leaves the machine, except the game's own traffic between the players' Macs once a host turns LAN GAME on.

<details>
<summary>Why not Wine, CrossOver, DXVK or DXMT?</summary>

They translate Windows calls at run time and keep the x86 code under Rosetta. Here the x86 code itself is gone: it is
ARM64 machine code before the game starts. DXVK and DXMT are PE DLLs that reach their native backend through Wine's
unixlib mechanism; this port has no Wine, and its Direct3D 11 is its own layer over 32-bit guest memory. Only shader
translation was needed from outside, and HLSLcc, a plain C++ library, covers it.
</details>

</details>

<details>
<summary><b>Measured results</b></summary>

| | measured | conditions |
|---|---|---|
| Campaign | **60 fps** | every mission loads and chains to the end credits; not all played end to end |
| Zombies | **60 fps** | TranZit, Mob of the Dead, Nuketown, Origins, Buried, Die Rise, solo, through the real menus |
| Multiplayer against bots | **60 fps** | eleven game modes through the real menus: a full round, the scoreboard, back to the lobby |
| Playing together (LAN, Tailscale) | **2 players** | two copies on one Mac: the code typed in JOIN LAN GAME, the host's lobby, a full Nuketown round, a TranZit game; not yet between two Macs |
| Game world against real time | **≈ 1.0×** | the game's own server clock against wall time |
| Conversion on the player's Mac | **about 1 hour 45** on an M1 (the campaign alone: about 45 minutes) | the campaign is playable as soon as it is converted; Zombies and multiplayer follow |
| Disk | peak about **10 GB**, about **4 GB** kept | after the conversion, only the linked binaries stay |

Frame rate counts the images really presented to the screen, checked against the Metal HUD. 60 is the limit of the M1's
60 Hz screen; heavy scenes can dip below it. Faster Macs with a 120 Hz screen should go higher, not measured yet.

</details>

<a name="findings"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-found-light.svg">
  <img src="docs/assets/art/title-found-dark.svg" alt="What we found" height="76">
</picture>

**Thirteen bugs, each measured before and after. Three of them:**

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/found-light.svg">
  <img src="docs/assets/art/found-dark.svg" alt="43 to 58 fps: the GPU got the whole map every frame. 8 to 0: one rounding mode shook the camera. 12 to 0: our own log caused the stutter." width="100%">
</picture>

<details>
<summary><b>All thirteen findings</b>: the symptom on screen, the cause that was measured, the effect of the fix</summary>


**F1 · The lifter ignored the x87 rounding mode.** In Zombies the prone view shook. `fistp` rounded to nearest where
the game had asked for truncation, inside the network codec of the view height. The height received by the client was
wrong on 8 samples out of 8, and on 0 out of 8 after a Remill patch and a re-lift of the codec.

**F2 · One reserved bit of the x87 control word.** A campaign mission froze in an effects loop, only with real
threads. The lifter stored bit 6 of the control word differently from real hardware. A one-line Remill patch and four
re-lifted runtime functions fixed it, with no slowdown.

**F3 · A CPU feature flag changes the algorithm.** Our `IsProcessorFeaturePresent` answered "no SSE2", so the C
runtime took its x87 `ceil`, which rounded to nearest under our runtime. An effect then sampled index −1 forever: two
missions froze.

**F4 · Our own log caused the stutter.** Hitches of 170–430 ms were the render thread blocked in `write()`: our log,
redirected to a file on a nearly full disk. Sending it through a pipe to a child process took the hitches per run from
12 and 8 to 0 and 0.

**F5 · Shader translation moved constants by 4 bytes.** HLSLcc placed a `float2` after a `float` at offset 24 where
Direct3D reads it at 20. 31 of 2,664 shaders were affected, among them the eyes and the reticles.

**F6 · The protection has to run.** The options menu froze 8 times out of 8. An integrity check rewrites its own return
address to point at code decrypted into the heap, which the runtime ignored. Running that code, as Windows does, gave
3 out of 3 without a freeze.

**F7 · Our own safety guards were the obstacle.** One guard of ours stopped the game at 28 seconds of play. The largest
gains of the project came from removing our own guards and false sharing, not from clever code.

**F8 · An empty API stub looks like a broken service.** Two stubs that returned nothing (`CryptGenRandom`,
`StringFromGUID2`) looked like a network failure in Zombies.

**F9 · Thread priorities are part of the program.** `SetThreadPriority` was a stub. Passing the mixer's request to
macOS cut the short audio buffers of a run from 908–1872 to 7–71, and the sound gaps with them.

**F10 · Native skinning, bit for bit.** CPU skinning rewritten in NEON gives the same bits as the original x86 and took
a heavy scene from 17.8 to 30.3 fps.

**F11 · Decals need the game's depth bias.** Scorch marks and blood appeared or vanished with a slight turn of the
camera. The game asks for a depth bias on decals; our layer left it at zero. Passing the game's values to Metal fixed it.

**F12 · The render thread was copying the level's geometry every frame.** In multiplayer and Zombies it copied 23–63 MB
of vertex data to the GPU per frame, most of it static. Keeping static buffers resident in Metal brought the copies to
3.5–5 MB per frame: multiplayer 51.8 → 60 fps, Zombies 43.1 → 58.2. The same change does nothing in the campaign,
where the pace is set by the scheduler thread. A speed-up helps only the mode whose bottleneck it touches.

**F13 · A false start inside one instruction cost half the frame rate in combat.** In the first conversions from a
fresh Steam copy, Zombies fell to 25 fps whenever the player fired. Hot functions were running in the interpreter: the
catalogue placed the start of the next function inside the first instruction of a root, so its bounded sweep
decoded zero bytes and the root was dropped without a word. Sweeping such roots without the bound, as the one-by-one
lifter already did, put them back in the translated code.

</details>

<a name="method"></a>

<details>
<summary><b>Method</b>: predict, then measure</summary>

**Predict, then measure.**

- A prediction is written before the result is read: about 1,100 numbered ones by the time of this beta.
- At least three runs per configuration. Run-to-run noise is 30–64%, so a difference under about 40% cannot be seen at n = 3.
- A change must prove it is active: the log has to show it firing.
- A run that never reaches the level is a dead run, not a data point.
- The screen beats the log. When the screen contradicts a probe, the probe is wrong.

**Deterministic record and replay.** With every guest thread a coroutine on one host thread, most sources of
non-determinism are gone; the replay is checked against the recording, not assumed. Three boundaries capture all outside input: the import dispatcher, the window message drain, and the
consumed audio buffers. The journal is about 16 MB. It allows the same run twice with exactly one flag changed.

**The instrument is the thing that fails.** Nearly 200 findings were taken back along the way. The largest share
(31%) were an instrument that answered a different question; the next (17%), one that could not answer at all. So
every oracle here names its input and refuses to answer when that input is missing.

**Clean room for the match rules.** Multiplayer and Zombies take their match rules from a daily patch file that Steam
no longer ships. The replacement in [runtime/match_rules/](runtime/match_rules/) was written by a team that never saw the
original script: one team wrote a behavioural specification from the game, the other wrote the code from that
specification alone, and the two only spoke through written questions and answers, kept with their dates.

**Who does what.** AI agents supply the throughput: writing the shims, bisecting millions of calls per run, reading tens
of thousands of lines. The human supplies the goal, the corrections from what is really on screen, and refuses the
flattering conclusion. This is one game, months of work and heavy manual intervention.


</details>

<a name="install"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-install-light.svg">
  <img src="docs/assets/art/title-install-dark.svg" alt="Install" height="76">
</picture>

**You need**

- An Apple silicon Mac with **20 GB free** (the conversion peaks at about 10 GB, about 4 GB stays).
- Steam for Mac, signed in to the account that owns the game.
- The three game executables without Valve's wrapper (see [Your game files](#your-game-files) below).

**macOS 26 or later: no Terminal**

1. Download `Black Ops II.app` from the [releases](https://github.com/adrbn/bo2-mac/releases) and open it.
2. The first time, macOS offers Apple's free Command Line Tools: click **Install**, then **Try Again** in the app.
3. Point it at your game folder. The conversion takes about **1 hour 45** on an M1.

- The campaign is converted first, in about 45 minutes, and you can play it right away.
- Zombies and multiplayer are converted when you first pick them, or in the background.
- Below 8 GB free, the conversion stops cleanly and resumes later where it was.
- The app carries its own translation tools (built by [scripts/make_toolchain.sh](scripts/make_toolchain.sh)) and no
  game file.

**Updates**

- Once a day, the app looks for a newer release and offers to install it.
- **Install, keep this version** keeps the current app beside the new one, so you can go back.
- An update redoes only what changed: a runtime fix takes about 3 minutes on an M1.

**macOS 14 or 15: from the Terminal**, with Homebrew, then open `Black Ops II.app` as above:

```bash
git clone https://github.com/adrbn/bo2-mac.git && cd bo2-mac
brew install llvm@17 cmake ninja libvpx unicorn
pip3 install capstone
scripts/make_app.sh --from-source
```

To update, or if the conversion stops: `git pull && scripts/make_app.sh --from-source` in the same folder. What is
already converted is kept. If it still fails, open an issue with the log it names.

<a name="your-game-files"></a>
**Your game files**

- Only the exact Steam build is accepted, checked by SHA-256.
- Steam may update the game: the build this port translates stays downloadable. When your game folder has a newer
  build, the app says so, and its **Download from Steam** button runs `bash ~/.bo2-native/app-local/scripts/get_steam_build.sh` in Terminal.
  With your Steam account, it puts the three exes of that build in `~/.bo2-native/steam/download/`. It installs
  Valve's `steamcmd` with Homebrew if needed, and the first sign-in asks for your password and Steam Guard code. Then
  remove the wrapper from these three files as below.
- The Steam executables are encrypted by Valve's SteamStub wrapper, and **this repository provides no way to remove
  it**. Make the three decrypted images yourself from the copy you bought, with a separate tool of your choice.
- Put them in `~/.bo2-native/steam/` as `t6sp.exe.unpacked.exe`, `t6mp.exe.unpacked.exe` and `t6zm.exe.unpacked.exe`.
  The SHA-256 check tells you at once whether a file is right.
- Never share these files.
- **DLC:** the launcher asks Steam which DLC your account owns, as the game does on Windows. A DLC map plays when you
  own it and its files are in your game folder.

<a name="limits"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-limits-light.svg">
  <img src="docs/assets/art/title-limits-dark.svg" alt="Limits" height="76">
</picture>

- **No online play.** Multiplayer and Zombies run against the responder on your Mac. Playing together over LAN or Tailscale is experimental (see [Play together](#play-together)). League Play is refused.
- **Match rules are ours.** Written in a clean room (see [Method](#method)); behaviour may differ from the original in
  places.
- **Heat.** The Mac runs very hot during long sessions (111–116 °C reported on the M1). Play plugged in: on battery,
  macOS throttles the game hard. Plugging in avoids the slowdown, not the heat.
- **First game on each map.** Shaders are translated for Metal on first use, so the first load is longer and the first
  minute can hitch. Everything is cached: the next time, it loads fast and runs smooth.
- **Resolution.** The game draws at 1920×1080, in a 1280×720 window or full screen (⌘F).
- **Controllers.** Xbox and PlayStation pads, wired or over Bluetooth, with vibration. Only a DualSense over Bluetooth has been tested.
- **Other Macs.** Only one M1 has been measured. It also converts and runs on an M2 Pro (first outside report), but no
  number is claimed for other Macs.
- **Zombies.** Grief and Turned have not been tried. Co-op over LAN and local split screen are experimental.
- **macOS audio.** When the system's `coreaudiod` is unhealthy the campaign stalls on its first video. Check that
  `afplay -t 1 /System/Library/Sounds/Tink.aiff` takes about 1 s; restarting the Mac fixes it.

<a name="roadmap"></a>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/title-next-light.svg">
  <img src="docs/assets/art/title-next-dark.svg" alt="What's next" height="76">
</picture>

<picture>
  <source media="(prefers-color-scheme: light)" srcset="docs/assets/art/next-light.svg">
  <img src="docs/assets/art/next-dark.svg" alt="Now: two Macs together. Soon: no shader wait, above 60 at 120 Hz, aim assist. Later: Grief and Turned, crossplay servers." width="100%">
</picture>

1. **Your reports**: Mac model, frame rate and what broke, as [issues](https://github.com/adrbn/bo2-mac/issues). Above
   all, two Macs playing together.
2. **No shader wait**: shaders built before the first match, so the first game on a map neither waits nor hitches.
3. **Shorter conversion**: less optimisation for code that rarely runs. The three modes share only 4 % of their
   functions, so converting shared code once would gain little.
4. **Faster, without heat**: the campaign is bound by the scheduler thread, multiplayer with 11 bots by the server
   thread. Native rewrites of the hottest functions (the reverb already runs natively), then frame rates above 60 for
   120 Hz screens.
5. **Controllers**: aim assist, PlayStation button icons with a PlayStation controller.
6. **Together**: Grief and Turned, a cleaner split screen layout ([#14](https://github.com/adrbn/bo2-mac/issues/14)),
   then online play on community crossplay servers ([#17](https://github.com/adrbn/bo2-mac/issues/17)).
7. **Later**: MetalFX, post-processing when the frame is presented, replacement textures loaded from the player's own
   copy, and ray-traced shadows and ambient occlusion on Macs with hardware ray tracing (M3 and later), then the Theater with recordings kept on the Mac.

<details>
<summary><b>Repository</b>: where everything is</summary>

| path | what it holds |
|---|---|
| [runtime/win32/](runtime/win32/) | the Win32 runtime: kernel32, the scheduler, Direct3D 11, sound, input, the local service responder |
| [runtime/gfx/](runtime/gfx/) | the Metal backend: presentation, shader cache, render targets |
| [runtime/match_rules/](runtime/match_rules/) | the clean-room match rules for multiplayer and Zombies |
| [tools/](tools/) | the lift driver, the catalogue, the IR passes, the disassembly and analysis tools |
| [tools/remill-patches/](tools/remill-patches/) | the patches carried on top of Remill v6.0.1 |
| [scripts/](scripts/) | `make_app.sh`, the Steam installer and converter, the launchers; [scripts/lua/](scripts/lua/), the menu entries for playing together |
| [third_party/HLSLcc](third_party/HLSLcc) | DXBC to Metal shader translation |
| [docs/](docs/) | the prerelease status, the toolchain |

</details>

## Legal

For a copy the user owns, on hardware the user owns.

- No engine source and no leaked code are used.
- Neither the input binary nor the recompiled output is distributed. No game file is included: the player needs their
  own Steam copy of Call of Duty: Black Ops II. The converter only accepts the exact Steam build (SHA-256), and
  ownership is checked each time the game starts by the player's own Steam client: the game refuses to run when Steam
  is not signed in or the account does not own it.
- The copy protection is executed as the game wrote it; nothing in it is patched out. This repository provides no way
  to remove Valve's SteamStub wrapper.
- The online service the game expects is answered by a local responder written from the game's own requests: no
  Activision server is contacted, there is no online play, and game ownership is still checked by the player's Steam.
  Playing together goes directly between the players' Macs, over their network or Tailscale; no server is involved.
  The match rules were written in a clean room.
- The code written here is licensed under GPL-3.0 ([LICENSE](LICENSE)), with an additional permission for the UNC
  NetworkCode files ([LICENSE-EXCEPTION](LICENSE-EXCEPTION)). Those files, in [third_party/unc](third_party/unc), keep
  their own license ([NOTICE](third_party/unc/NOTICE.md)): online play uses
  [Unbound Network Crossplay (UNC)](https://unc-bo2.fun/), network code on
  [GitHub](https://github.com/Unbound-Project/UNC-NetworkCode).
- Unicorn (GPL-2.0) is never combined with GPL-3.0 code in a distributed binary. The app carries Unicorn's unmodified
  library as a separate file next to the other tools; it is linked into the game binary on the player's own Mac
  ([tools/boot.py](tools/boot.py)), and that binary is never distributed. Each release publishes the source of the
  exact Unicorn version it carries (`unicorn-<version>-source.tar.gz`), as GPL-2.0 requires. The licenses of every
  carried tool are in the app, in `Contents/Resources/toolchain/licenses`.

This is an unofficial fan project. Call of Duty and Black Ops are trademarks of Activision Publishing, Inc. Steam is a
trademark of Valve Corporation. This project is not affiliated with, endorsed by or sponsored by Activision, Treyarch,
Microsoft or Valve. To play, buy the game.

## Related projects

- **Black Ops II on Switch and Windows**: [bo2-360-nx](https://github.com/AlvaroEPena/bo2-360-nx) by AlvaroEPena, the Xbox 360 version by static recompilation. Its
  join codes and its way of adding entries to the game's menus showed the way for JOIN LAN GAME here.
- **Black Ops III on Apple Silicon**: [bo3mac](https://github.com/mawlicious/bo3mac) by mawlicious, inspired by bo2-mac. A separate project, not affiliated and not tested here.

## Star History

<a href="https://www.star-history.com/#adrbn/bo2-mac&Date">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date&theme=dark" />
    <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
    <img alt="Star History Chart" src="https://api.star-history.com/svg?repos=adrbn/bo2-mac&type=Date" />
  </picture>
</a>

