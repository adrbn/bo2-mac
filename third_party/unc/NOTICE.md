# UNC NetworkCode files in bo2-mac

The files in this folder come from [UNC-NetworkCode](https://github.com/Unbound-Project/UNC-NetworkCode), the network
code of Unbound Network Crossplay (UNC), maintained by tonytrawl (ToeKnee). They are distributed under the
[UNC NetworkCode License](LICENSE), not under bo2-mac's GPL-3.0. See also [THIRD_PARTY.md](THIRD_PARTY.md).

- **Upstream commit**: `f4b575a7c1c866c449cd4f57aa875c07f09f9b03` (22 December 2026).
- **Taken**: `LICENSE`, `THIRD_PARTY.md`, and
  `client/Game/Client/Executable/modules/lui_pc/server_browser/pc_index_browser.lua` as `lua/pc_index_browser.lua`.
- **Modifications**: none.
- **Use**: kept for reference; bo2-mac does not load it. It is UNC's whole online front end for its own engine
  (T6-Rebuild) and calls native functions the recompiled retail game does not have. bo2-mac's UNC ONLINE browser
  (`scripts/lua/unc_menus.lua`) and directory client (`runtime/win32/unc_directory.cpp`) are bo2-mac's own code.
- **Not taken**: `pc_server_list.lua` (the list widget, extracted from a Wii U `browser.lua` whose authorship this
  project could not establish).

## Permission

bo2-mac is GPL-3.0. Its use of these files rests on the UNC NetworkCode License, which allows UNC integrations, on
the following message from tonytrawl (ToeKnee) on the Unbound Discord, 27 December 2026, answering whether the UNC
code could be merged into bo2-mac:

> You are fully able to merge! just maintain my license alongside your project similar to how GPL 3 works.

and on the additional permission in bo2-mac's [LICENSE-EXCEPTION](../../LICENSE-EXCEPTION).

## Credit

Online play uses [Unbound Network Crossplay (UNC)](https://unc-bo2.fun/). The network code and integration guides
are on [GitHub](https://github.com/Unbound-Project/UNC-NetworkCode).
