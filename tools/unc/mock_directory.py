#!/usr/bin/env python3
"""A private, local UNC directory for testing bo2-mac's client (runtime/win32/unc_directory.cpp) without the live
network. It answers the T6IX1 messages a client sends (see unc_directory.h): cookie proof, host heartbeats and byes,
server lists in pages, joins (punch to the host, joinok to the player), PINs, player counts and presence.

    python3 tools/unc/mock_directory.py [--port 20800] [--bind 127.0.0.1]

It never talks to the real UNC. Each line it prints is one event, for tests to read.
"""
import argparse
import secrets
import socket
import sys
import time

PREFIX = b"T6IX1 "
PAGE = 8
EXPIRY = 32


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--port", type=int, default=20800)
    ap.add_argument("--bind", default="127.0.0.1")
    a = ap.parse_args()
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    s.bind((a.bind, a.port))
    print(f"listening {a.bind}:{s.getsockname()[1]}", flush=True)
    cookies = {}            # addr -> cookie
    servers = {}            # id -> {addr, info, seen, pin}
    by_addr = {}            # addr -> id
    presence = {}           # uid -> (plat, mode, state, server, seen)
    next_id = [1]

    def send(addr, text):
        s.sendto(PREFIX + text.encode(), addr)

    def info_value(info, key):
        parts = info.split("\\")
        for i in range(1, len(parts) - 1, 2):
            if parts[i] == key:
                return parts[i + 1]
        return ""

    def proven(addr, cookie):
        if cookie != "-" and cookies.get(addr) == cookie:
            return True
        cookies.setdefault(addr, secrets.token_hex(6))
        send(addr, f"cookie {cookies[addr]}")
        return False

    while True:
        data, addr = s.recvfrom(2048)
        now = time.time()
        for sid in [k for k, v in servers.items() if now - v["seen"] > EXPIRY]:
            by_addr.pop(servers.pop(sid)["addr"], None)
        if not data.startswith(PREFIX):
            continue
        text = data[len(PREFIX):].decode("latin-1")
        head, _, body = text.partition("\n")
        w = head.split(" ")
        cmd = w[0]
        if len(w) < 2 or not proven(addr, w[1]):
            continue
        if cmd == "hb":
            info = body
            if "\\plat\\" not in info:
                send(addr, "err badinfo no platform")
                continue
            sid = by_addr.get(addr)
            if not sid:
                sid = f"{next_id[0]:04d}"
                next_id[0] += 1
                by_addr[addr] = sid
            pin = info_value(info, "pin")
            servers[sid] = {"addr": addr, "info": _without(info, "pin") + ("\\lock\\1" if pin else ""),
                            "seen": now, "pin": pin}
            send(addr, f"ok {sid} 10")
            print(f"hb {sid} {addr[0]}:{addr[1]} {info}", flush=True)
        elif cmd == "bye":
            sid = by_addr.pop(addr, None)
            if sid:
                servers.pop(sid, None)
                print(f"bye {sid}", flush=True)
        elif cmd == "list":
            mode = w[4] if len(w) > 4 else "*"
            rows = [(k, v) for k, v in servers.items()
                    if mode in ("*", info_value(v["info"], "mode"))]
            pages = max(1, (len(rows) + PAGE - 1) // PAGE)
            for p in range(pages):
                lines = []
                for k, v in rows[p * PAGE:(p + 1) * PAGE]:
                    show = "-" if v["pin"] else f"{v['addr'][0]}:{v['addr'][1]}"
                    lines.append(f"{k} {show} {v['info']}")
                send(addr, f"servers {p + 1} {pages} {len(rows)}\n" + "\n".join(lines))
            print(f"list {mode} plat={w[6] if len(w) > 6 else '-'} -> {len(rows)}", flush=True)
        elif cmd == "join" and len(w) >= 5:
            sid, how = w[2], w[3]
            pin = w[5] if len(w) > 5 else ""
            v = servers.get(sid)
            if not v:
                send(addr, "err noserver That server is gone.")
            elif v["pin"] and not pin:
                send(addr, "err locked This lobby is private.")
            elif v["pin"] and pin != v["pin"]:
                send(addr, "err badpin Wrong PIN.")
            elif how == "relay":
                send(addr, "err norelay No relay on this test directory.")
            else:
                hip, hport = v["addr"]
                send(v["addr"], f"punch {addr[0]} {addr[1]} {cookies[v['addr']]}")
                kind = "match" if info_value(v["info"], "state") == "match" else "lobby"
                send(addr, f"joinok {sid} {hip} {hport} {kind} direct")
                print(f"join {sid} from {addr[0]}:{addr[1]} -> {hip}:{hport} {kind}", flush=True)
        elif cmd == "count":
            online = sum(1 for p in presence.values() if now - p[4] < 90)
            send(addr, f"count {online} {len(servers)}")
        elif cmd == "hello" and len(w) >= 7:
            presence[w[2]] = (w[3], w[4], w[5], w[6], now)
            print(f"hello {w[2]} plat={w[3]} mode={w[4]} state={w[5]} server={w[6]} name={body}", flush=True)


def _pairs(info):
    parts = info.split("\\")
    return [(parts[i], parts[i + 1]) for i in range(1, len(parts) - 1, 2)]


def _without(info, key):
    return "".join(f"\\{k}\\{v}" for k, v in _pairs(info) if k != key)


if __name__ == "__main__":
    sys.exit(main())
