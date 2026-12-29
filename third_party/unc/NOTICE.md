# UNC NetworkCode files in bo2-mac

The files in this folder come from [UNC-NetworkCode](https://github.com/Unbound-Project/UNC-NetworkCode), the network
code of Unbound Network Crossplay (UNC), maintained by tonytrawl (ToeKnee). They are distributed under the
[UNC NetworkCode License](LICENSE), not under bo2-mac's GPL-3.0. See also [THIRD_PARTY.md](THIRD_PARTY.md).

- **Upstream commits**: `f4b575a7c1c866c449cd4f57aa875c07f09f9b03` (22 December 2026) for `THIRD_PARTY.md` and
  `pc_index_browser.lua`; `LICENSE` as of `990eefea2f91430a53d6104aca3ff73d3e75f0ae` (28 December 2026, adds
  section 3a), unchanged through `5e4de66a988434aa9fb9d6d6678ad11598d13502`.
- **Taken**: `LICENSE`, `THIRD_PARTY.md`, and
  `client/Game/Client/Executable/modules/lui_pc/server_browser/pc_index_browser.lua` as `lua/pc_index_browser.lua`.
- **Modifications**: none.
- **Use**: kept for reference; bo2-mac does not load it. It is UNC's whole online front end for its own engine
  (T6-Rebuild) and calls native functions the recompiled retail game does not have. bo2-mac's UNC ONLINE browser
  (`scripts/lua/unc_menus.lua`) and directory client (`runtime/win32/unc_directory.cpp`) are bo2-mac's own code.
- **Not taken**: `pc_server_list.lua` (the list widget, extracted from a Wii U `browser.lua` whose authorship this
  project could not establish).

## Which license covers what

- **UNC NetworkCode License** ([LICENSE](LICENSE)): every file in this folder, `third_party/unc/`, and nothing else.
- **GPL-3.0** ([LICENSE](../../LICENSE)) with the additional permission in [LICENSE-EXCEPTION](../../LICENSE-EXCEPTION):
  the rest of bo2-mac, including its own UNC code: `runtime/win32/unc_directory.{h,cpp}`, the UNC parts of
  `runtime/win32/dw_local.cpp`, `scripts/lua/unc_menus.lua`, and `tools/unc/`.
- Other third-party folders keep the licenses stated in them.

No UNC file is compiled into or loaded by the game today, so the build does not combine UNC code with GPL code.

## Permission

bo2-mac is GPL-3.0. Its use of these files rests on the UNC NetworkCode License, which allows UNC integrations, on
the following message from tonytrawl (ToeKnee) on the Unbound Discord, 27 December 2026, answering whether the UNC
code could be merged into bo2-mac:

> You are fully able to merge! just maintain my license alongside your project similar to how GPL 3 works.

and on the additional permission in bo2-mac's [LICENSE-EXCEPTION](../../LICENSE-EXCEPTION).

## Credit

Online play uses [Unbound Network Crossplay (UNC)](https://unc-bo2.fun/). The network code and integration guides
are on [GitHub](https://github.com/Unbound-Project/UNC-NetworkCode).
