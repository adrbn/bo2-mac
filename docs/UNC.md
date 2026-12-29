# Online play through UNC (in development)

Online play uses [Unbound Network Crossplay (UNC)](https://unc-bo2.fun/). You can find the network code and
integration guides on [GitHub](https://github.com/Unbound-Project/UNC-NetworkCode).

Stage 1, not in a release: a server browser and lobby hosting in Multiplayer, tested against a private local
directory only. bo2-mac reports the platform ID `macos`.

## What is there

| Piece | File |
| --- | --- |
| Directory client (listing, list, ping, join, PIN, NAT punch, count, presence, admin kick/block/stop) | `runtime/win32/unc_directory.{h,cpp}` |
| Sockets, address policy, menu requests, party join | `runtime/win32/dw_local.cpp` (search `UNC`) |
| UNC ONLINE browser (main lobby) and the host's UNC ONLINE switch (CUSTOM GAMES) | `scripts/lua/unc_menus.lua` |
| Private local directory and its end-to-end test | `tools/unc/mock_directory.py`, `tools/unc/test_directory.sh` |
| UNC's files and license | `third_party/unc/` ([NOTICE](../third_party/unc/NOTICE.md)) |

UNC is off unless `BO2_UNC_INDEX` names a directory, and it needs `BO2_LAN=1`. A public address is reached only when it
is the directory or a peer the directory introduced.

## Test locally

```bash
bash tools/unc/test_directory.sh
```

In the game, two copies on one Mac against the local directory:

```bash
python3 tools/unc/mock_directory.py --port 20800
```

Then start both copies with `BO2_LAN=1 BO2_UNC_INDEX=127.0.0.1:20800`, the second with `BO2_LAN_PORT_OFFSET=10`
and `BO2_LAN_PLAYER=1`. The host turns **UNC ONLINE** on in CUSTOM GAMES; the other opens **UNC ONLINE** in the main
lobby and joins. `BO2_UNC_LUA=scripts/lua/unc_menus.lua` serves the menus straight from the tree.

Never point a test build at the live UNC directory: a faulty client can get the whole project banned
([UNC's integration guide](https://github.com/Unbound-Project/UNC-NetworkCode/blob/main/integration/HANDOFF.md)).

## Not yet

- Joining a running match (only waiting lobbies), hosting a private lobby with a PIN, the relay path.
- The netfield checksum the game advertises (`netfieldchk`), needed before crossplay with other platforms.
- `uncVer` is not published: bo2-mac has no host migration, and a missing value means a host without it.
- Matchmaking, progression, host migration, platform icons: later stages.
- Zombies uses the same code (`mode zm`) but is not tested yet.
