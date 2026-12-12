#!/bin/bash
# get_steam_build.sh [Steam account name] — downloads from Steam, with YOUR account, the exact build of the three game
# exes this port translates (its depot manifests are pinned), into ~/.bo2-native/steam/download/. Steam may serve a
# newer build in your game folder: this one is the build the port was made for. Then remove only the SteamStub wrapper
# from these three files, as for your own copy (README, Install). The first login asks for your password and Steam Guard
# code, typed by you here; steamcmd keeps the login cached afterwards. Nothing else is downloaded or changed.
set -eu
O=~/.bo2-native/steam/download
die(){ echo "❌ $*"; exit 1; }
if ! command -v steamcmd >/dev/null; then
  command -v brew >/dev/null || die "Homebrew is needed to install steamcmd, Valve's command-line Steam: see https://brew.sh"
  echo "Installing steamcmd, Valve's command-line Steam: brew install --cask steamcmd"
  brew install --cask steamcmd
fi
# The cask folder: steamcmd writes the depots under it, whatever force_install_dir says.
C=$(sed -n 's/^exec "\(.*\)\/MacOS\/steamcmd.sh".*/\1/p' "$(readlink -f "$(command -v steamcmd)")")
[ -d "$C/MacOS" ] || die "steamcmd's folder not found (from $(command -v steamcmd))"
xattr -dr com.apple.quarantine "$C" 2>/dev/null || true   # else Gatekeeper may call Breakpad.framework "damaged"
U="${1:-}"
[ -n "$U" ] || read -r -p "Steam account name (the one that owns Black Ops II): " U
[ -n "$U" ] || die "no Steam account name"
rm -rf "$C/MacOS/steamapps/content"   # steamcmd does not shorten a longer file it finds there
echo "Signing in to Steam as $U: the first time, type your password and your Steam Guard code when asked."
steamcmd +@sSteamCmdForcePlatformType windows +login "$U" \
  +download_depot 202970 202971 4170196157863797715 \
  +download_depot 202990 202991 1556334963773927220 \
  +download_depot 212910 212911 8633544871776073130 +quit || true   # its exit code says little: the SHA-256 decides
mkdir -p "$O"
for x in t6sp:202970/depot_202971:b0cd3b957dc0441a65706807171bd33220cfe104ee276289eaa58f8fcc266dd6 \
         t6mp:202990/depot_202991:96db6f57835e954f20450018ec90b3537f40354ccc4a2326f7580e8dac7d5c9d \
         t6zm:212910/depot_212911:f6f7104af2bd0c2b931ea1e739969e85845e499affbf686144c6b490b344ab1e; do
  n=${x%%:*}.exe; p=${x#*:}; p=${p%%:*}; f="$C/MacOS/steamapps/content/app_$p/$n"
  [ -f "$f" ] || die "Steam did not send $n: check the account name, that it owns Black Ops II, and the lines above"
  [ "$(shasum -a 256 "$f" | cut -c1-64)" = "${x##*:}" ] || die "$n from Steam is not the expected build"
  cp "$f" "$O/$n" && echo "ok: $O/$n"
done
rm -rf "$C/MacOS/steamapps/content"
echo
echo "The three exes of the build this port translates are in $O/."
echo "Remove only the SteamStub wrapper from each, and put the results in ~/.bo2-native/steam/ as"
echo "t6sp.exe.unpacked.exe, t6mp.exe.unpacked.exe and t6zm.exe.unpacked.exe (README, Install). Then Try Again."
open "$O" 2>/dev/null || true
