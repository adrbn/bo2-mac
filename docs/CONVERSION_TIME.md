# Where the first-launch conversion spends its time

Measured on an M1 (4 performance + 4 efficiency cores, 16 GB), with the app's own toolchain.
Sources: the timestamps of a full three-mode run (`boot_cache/<mode>/lift.log`, `fold.log`), a later full campaign run
after the parallelism change (`J` = 8 lift jobs, `F` = 6 fold slices), and the per-step profile below (300 campaign
functions drawn at random from the catalogue, one core).

## Stages, per mode

| stage | campaign (55 k fn) | multiplayer (55 k fn) | Zombies (38 k fn) | cores | kept between modes / updates | disk while it runs |
|---|---|---|---|---|---|---|
| Remill + HLSLcc | 0 (prebuilt in the app) | – | – | – | app | – |
| catalogue (`ghidra_csv.py`) | seconds | seconds | seconds | 1 | per mode, kept | < 50 MB |
| lift roots + runways (Python) | ~1.8 min | ~1.1 min | ~2.4 min | 1 | no | – |
| lift: remill + `opt -O2`, one process per function | 15.7 min | 14.5 min | ~10 min | J (8) | per function `.fixed` until the fold ends (resume) | ~1.8 GB (`func_*.bc` + `.fixed`) |
| `llvm-link` into 200-function slices + stubs | 1.5 min | 1.2 min | ~1 min | 1 | until the fold ends | ~0.55 GB |
| `clang -O0` of every slice, `ld -r` → `lifted.o` | ~2 min | ~1.5 min | ~1.2 min | J | only its symbol list is read | ~0.8 GB (+0.8 GB copy `lifted_O0.o`) |
| runtime + first link of `boot` (`_finish_build`) | 0.9 min | 0.9 min | 0.9 min | 1–J | thrown away: relinked after the fold | ~0.5 GB |
| fold: `llvm-dis`, 7 Python filters, `llvm-as`, `clang -O2` per slice | 22.3 min | ~20 min | ~14 min | F (6) | `lifted.o` kept (`.plie`) | ~0.7 GB parts |
| native fallbacks + interpreted blocks | < 1 min | < 1 min | < 1 min | 1 | rebuilt on every link | small |
| final link (runtime, `boot`, codesign) | ~1 min | ~1 min | ~1 min | 1–J | redone when only the runtime changed (`.sig_link`) | `boot` 0.3–0.55 GB |
| **total** | **~47 min** | **~41 min** (est.) | **~31 min** (est.) | | | peak ~5 GB per mode |

The whole conversion is therefore ~2 h on this Mac for the three modes (the campaign alone is playable after its
47 minutes). The lift (~40 min of the three) and the fold (~56 min) are 85 % of it.

Shaders are not part of the conversion: they are translated at run time and cached (`msl_cache`).

## Inside the lift, per function (one core)

| step | share | ms per function |
|---|---|---|
| `opt -O2` on remill's text IR | 58 % | 47 |
| `remill-lift --serve` | 32 % | 26 |
| other tools (`llvm-dis` for untagging) | 9 % | 7 |
| Python (`fix_ir_text`) | 1 % | 1 |

Of the `opt -O2` time, ~40 % is reading and writing ~180 KB of IR text; feeding it bitcode instead saves only 5 %.

## Inside one fold slice (200 functions, one core)

| step | time |
|---|---|
| `llvm-dis` + 7 Python filters + `llvm-as` | 1.0 s |
| `clang -O2`: middle-end passes (InstCombine 40 %, CVP 15 %, GVN 14 %) | 8.3 s |
| `clang -O2`: AArch64 back end (instruction selection 4.7 s, register allocation, scheduling) | 10.9 s |
| `clang -O1` instead, whole | 14.3 s (−17 %) |
| `clang -O0` instead, whole | 2.5 s (−86 %, object 1.7× larger) |

More cores do not help much any more: 3 → 8 fold slices in parallel is only −28 % wall time, 4 → 8 lift jobs −20 %.
The remaining gains have to come from doing less work.

## Ranked wins

1. **Stop building, then throwing away, the unfolded `lifted.o` and the first `boot`** (~−6 to −9 min for the three
   modes, output byte for byte the same). The lift compiles every slice at `-O0`, joins them, compiles the runtime and
   links a 0.5 GB `boot`; the fold then replaces `lifted.o`, and the link step relinks `boot`. The fold reads the `-O0`
   object only for its list of `_sub_` entries, which `llvm-nm` can read from the slices' bitcode. Also saves ~1.6 GB of
   peak disk. Risk: low.
2. **Fold cold code at `-O0`, hot code at `-O2`** (~−30 to −35 min). Same folded IR, so the same behaviour; cold code
   becomes larger and slower. Needs a list of hot functions from sampling the three modes in play (addresses only).
   Risk: frame rate, if a hot function is classed cold. Needs game runs on this Mac to build and to check.
3. **`clang -O1` for the fold** (~−9 min). Middle-end lighter, same back end. Risk: some frame rate; to be measured in
   game.
4. **Lighter per-function `opt` in the lift** (up to ~−20 min): not proposed. The fold's filters match the IR that
   `opt -O2` produces; changing it changes every function's code.
5. **Sharing work between modes**: ~0 % of the functions have the same address and bytes in two modes, so nothing can be
   reused as is. Not worth it.
