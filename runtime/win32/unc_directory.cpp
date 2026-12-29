// UNC directory client (see unc_directory.h). Independent implementation of the UNC directory protocol for bo2-mac,
// GPL-3.0. Timings follow UNC's integration rules: a heartbeat every interval the directory gives (10 s by default),
// every 2 s until the first ok, 30 s apart after a refusal; requests resent every second, three times; a list waits
// 3.5 s, a join 4.5 s; presence every 30 s, at once on a change but at most every 2 s.
#include "unc_directory.h"

#include <arpa/inet.h>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <random>

namespace unc {
namespace {
constexpr char kPrefix[] = "T6IX1 ";
constexpr size_t kPrefixLen = sizeof kPrefix - 1;
constexpr size_t kPacketMax = 1400;
constexpr uint64_t kRegisterRetryMs = 2000, kChangeMinMs = 1000, kRefusedRetryMs = 30000;
constexpr uint64_t kRequestRetryMs = 1000, kListTimeoutMs = 3500, kJoinTimeoutMs = 4500, kCountTimeoutMs = 3500;
constexpr int kRequestTries = 3;
constexpr uint64_t kPresenceMs = 30000, kPresenceChangeMs = 2000;
constexpr uint64_t kPunchBurstMs = 100, kPunchSlowMs = 1000, kPunchForMs = 20000;
constexpr int kPunchBurst = 12;
constexpr uint64_t kPingRetryMs = 400, kPingWindowMs = 4000;   // a browser ping: 3 tries, answers count for 4 s
constexpr uint8_t kPingTries = 3;
constexpr size_t kMaxEntries = 256, kMaxPunches = 16, kMaxBlocks = 32, kMaxEvents = 16;
constexpr uint8_t kPunch1[8] = {'T', '6', 'P', 'U', 'N', 'C', 'H', 1};
constexpr uint8_t kPunch2[8] = {'T', '6', 'P', 'U', 'N', 'C', 'H', 2};
constexpr uint8_t kPunchAck[8] = {'T', '6', 'P', 'A', 'C', 'K', '!', 2};

// Words the protocol carries (ids, platform, mode, state): letters and digits only.
std::string word(const std::string& s, size_t max = 31) {
    std::string w;
    for (char c : s)
        if (((c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') || (c >= '0' && c <= '9')) && w.size() < max) w += c;
    return w;
}

// Text from the directory, shown in menus: printable ASCII, no format or info-string characters.
std::string printable(const std::string& s, size_t max = 95) {
    std::string t;
    for (char c : s) {
        if (c == '\n' || t.size() >= max) break;
        t += (c >= 0x20 && c < 0x7f && c != '%' && c != '\\') ? c : ' ';
    }
    return t;
}

bool parse_ipv4(const std::string& s, uint32_t* ip) {
    in_addr a{};
    if (inet_pton(AF_INET, s.c_str(), &a) != 1) return false;
    *ip = a.s_addr;
    return true;
}

std::vector<std::string> split_words(const std::string& line, size_t max) {
    std::vector<std::string> out;
    size_t at = 0;
    while (at <= line.size() && out.size() < max) {
        if (out.size() + 1 == max) { out.push_back(line.substr(at)); break; }   // the last keeps the rest
        size_t sp = line.find(' ', at);
        out.push_back(line.substr(at, sp == std::string::npos ? std::string::npos : sp - at));
        if (sp == std::string::npos) break;
        at = sp + 1;
    }
    return out;
}
}  // namespace

std::string info_value(const std::string& info, const std::string& key) {
    const std::string k = "\\" + key + "\\";
    size_t at = 0;
    while ((at = info.find(k, at)) != std::string::npos) {
        // keys sit at even positions: count the backslashes before this one
        size_t n = 0;
        for (size_t i = 0; i < at; i++) n += info[i] == '\\';
        if (n % 2 == 0) {
            const size_t v = at + k.size();
            const size_t e = info.find('\\', v);
            return info.substr(v, e == std::string::npos ? std::string::npos : e - v);
        }
        at++;
    }
    return "";
}

std::string info_safe(const std::string& v, size_t max) {
    std::string t;
    for (char c : v)
        if (c >= 0x20 && c < 0x7f && c != '\\' && c != '"' && c != ';' && t.size() < max) t += c;
    return t;
}

bool parse_addr(const std::string& text, uint32_t* ip, uint16_t* port) {
    const size_t c = text.rfind(':');
    if (c == std::string::npos) return false;
    const int p = atoi(text.c_str() + c + 1);
    if (p <= 0 || p > 65535 || !parse_ipv4(text.substr(0, c), ip)) return false;
    *port = (uint16_t)p;
    return true;
}

std::string make_uid() {
    std::random_device rd;
    const uint64_t v = (uint64_t)rd() << 32 | rd();
    char b[17];
    snprintf(b, sizeof b, "%016llx", (unsigned long long)v);
    return b;
}

void Directory::set_server(uint32_t ip, uint16_t port) {
    std::lock_guard<std::mutex> l(mu_);
    if (ip == ip_ && port == port_) return;
    ip_ = ip;
    port_ = port ? port : kDefaultPort;
    cookie_.clear();
    prev_cookie_.clear();
}

bool Directory::is_server(uint32_t ip, uint16_t port) const {
    std::lock_guard<std::mutex> l(mu_);
    return ip_ && ip == ip_ && port == port_;
}

uint32_t Directory::server_ip() const {
    std::lock_guard<std::mutex> l(mu_);
    return ip_;
}

void Directory::set_identity(const std::string& uid, const std::string& name) {
    std::lock_guard<std::mutex> l(mu_);
    uid_ = word(uid, 32);
    name_ = printable(name, 31);
}

void Directory::out(uint32_t ip, uint16_t port, const std::string& text) {
    const std::string p = kPrefix + text;
    if (ip && port && p.size() <= kPacketMax) send_(ip, port, p.data(), p.size());
}

void Directory::to_server(const std::string& text) { out(ip_, port_, text); }

void Directory::push(EventType t, const std::string& text) {
    if (events_.size() < kMaxEvents) events_.push_back({t, text});
}

bool Directory::take_event(Event* e) {
    std::lock_guard<std::mutex> l(mu_);
    if (events_.empty()) return false;
    *e = events_.front();
    events_.erase(events_.begin());
    return true;
}

void Directory::fail(Request& r, const std::string& why, const std::string& code) {
    r.state = FAILED;
    r.error = why;
    r.code = code;
}

// ---- host ----
void Directory::send_hb(uint64_t now) {
    to_server("hb " + std::string(cookie()) + " " + std::to_string(++host_.seq) + "\n" + host_.info);
    host_.sent = host_.info;
    host_.last = now;
}

void Directory::host(bool publish, const std::string& info, uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    if (!publish) {
        if (host_.publishing && host_.registered) {
            const std::string bye = "bye " + std::string(cookie());
            to_server(bye);
            to_server(bye);                        // a lost bye only costs the directory's expiry
        }
        host_.publishing = host_.registered = host_.stopped = false;
        host_.id.clear();
        return;
    }
    host_.info = info;
    if (!host_.publishing) {
        host_.publishing = true;
        host_.registered = host_.stopped = false;
        host_.retry_ms = 0;
        host_.error.clear();
        if (ip_) send_hb(now);
    }
}

bool Directory::listed() const {
    std::lock_guard<std::mutex> l(mu_);
    return host_.publishing && host_.registered;
}

std::string Directory::listed_id() const {
    std::lock_guard<std::mutex> l(mu_);
    return host_.registered ? host_.id : "";
}

std::string Directory::host_error() const {
    std::lock_guard<std::mutex> l(mu_);
    return host_.error;
}

// ---- presence ----
void Directory::send_hello(uint64_t now) {
    auto dash = [](const std::string& s) { return s.empty() ? std::string("-") : s; };
    to_server("hello " + std::string(cookie()) + " " + dash(uid_) + " " + kPlatform + " " + dash(pres_.mode) + " " +
              (pres_.state.empty() ? std::string("menu") : pres_.state) + " " + dash(pres_.server) + "\n" + name_);
    pres_.sent = pres_.state + " " + pres_.server;
    pres_.last = now;
}

void Directory::presence(bool enabled, const std::string& mode, const std::string& state, const std::string& server,
                         uint64_t) {
    std::lock_guard<std::mutex> l(mu_);
    pres_.enabled = enabled;
    pres_.mode = word(mode, 8);
    pres_.state = word(state, 8);
    pres_.server = word(server, 7);
}

// ---- browser ----
void Directory::send_list(uint64_t now) {
    const std::string proto = list_.protocol > 0 ? std::to_string(list_.protocol) : "*";
    const std::string chk = list_.protocol > 0 ? std::to_string(list_.chk) : "*";
    to_server("list " + std::string(cookie()) + " " + proto + " " + chk + " " + (list_.mode.empty() ? "*" : list_.mode) +
              " " + (uid_.empty() ? "-" : uid_) + " " + kPlatform);
    list_.last = now;
}

void Directory::request_list(int protocol, uint32_t chk, const std::string& mode, uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    if (!ip_) { fail(list_, "UNC is not configured"); return; }
    list_.state = WAITING;
    list_.start = now;
    list_.tries = 1;
    list_.error.clear();
    list_.protocol = protocol;
    list_.chk = chk;
    list_.mode = word(mode, 4);
    list_.pages_seen = 0;
    list_.total = 0;
    list_.entries.clear();
    list_.pings.clear();
    send_list(now);
}

State Directory::list_state() const { std::lock_guard<std::mutex> l(mu_); return list_.state; }
std::string Directory::list_error() const { std::lock_guard<std::mutex> l(mu_); return list_.error; }

std::vector<Entry> Directory::list(int* total) const {
    std::lock_guard<std::mutex> l(mu_);
    if (total) *total = list_.total;
    return list_.entries;
}

void Directory::ping_list(uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    list_.ping_gen += kPingTries;                 // a fresh token per try, so a late pong times the try it answers
    list_.ping_at = now;
    list_.pings.assign(list_.entries.size(), {});
    for (size_t i = 0; i < list_.entries.size(); i++) {
        list_.entries[i].ping_ms = -1;
        send_ping(i, now);
    }
}

// Called with mu_ held. One more try for entry i, if it has a direct address and tries left.
void Directory::send_ping(size_t i, uint64_t now) {
    const Entry& e = list_.entries[i];
    auto& p = list_.pings[i];
    if (!e.ip || p.tries >= kPingTries) return;
    p.sent[p.tries] = now;
    out(e.ip, e.port, "ping " + std::to_string(list_.ping_gen + p.tries) + ":" + std::to_string(i));
    ++p.tries;
}

void Directory::send_count(uint64_t now) {
    to_server("count " + std::string(cookie()));
    count_.last = now;
}

void Directory::request_count(uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    if (!ip_ || count_.state == WAITING) return;
    count_.state = WAITING;
    count_.start = now;
    count_.tries = 1;
    send_count(now);
}

State Directory::count_state() const { std::lock_guard<std::mutex> l(mu_); return count_.state; }

bool Directory::count(int* online, int* lobbies) const {
    std::lock_guard<std::mutex> l(mu_);
    if (online) *online = count_.online;
    if (lobbies) *lobbies = count_.lobbies;
    return count_.answered;
}

void Directory::send_join(uint64_t now) {
    to_server("join " + std::string(cookie()) + " " + join_.id + " " + (join_.relay ? "relay" : "direct") + " " +
              (uid_.empty() ? "-" : uid_) + (join_.pin.empty() ? "" : " " + join_.pin));
    join_.last = now;
}

void Directory::request_join(const std::string& id, bool relay, const std::string& pin, uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    join_.id = word(id, 7);
    join_.pin = word(pin, 4);
    join_.relay = relay;
    join_.result = {};
    join_.error.clear();
    join_.code.clear();
    if (!ip_ || join_.id.empty()) { fail(join_, "UNC is not configured", ""); return; }
    join_.state = WAITING;
    join_.start = now;
    join_.tries = 1;
    send_join(now);
}

State Directory::join_state() const { std::lock_guard<std::mutex> l(mu_); return join_.state; }
Join Directory::join() const { std::lock_guard<std::mutex> l(mu_); return join_.result; }
std::string Directory::join_code() const { std::lock_guard<std::mutex> l(mu_); return join_.code; }
std::string Directory::join_error() const { std::lock_guard<std::mutex> l(mu_); return join_.error; }
void Directory::cancel_join() { std::lock_guard<std::mutex> l(mu_); join_.state = IDLE; }

bool Directory::blocked(uint32_t ip, uint16_t port, uint64_t now) const {
    std::lock_guard<std::mutex> l(mu_);
    for (const Block& b : blocks_)
        if (b.ip == ip && (b.port == 0 || b.port == port) && now < b.until) return true;
    return false;
}

// ---- punches: the host opens its router toward a joining player ----
void Directory::punch(uint32_t ip, uint16_t port, uint64_t now) {
    for (const Punch& p : punches_)
        if (p.ip == ip && p.port == port) return;
    if (punches_.size() >= kMaxPunches) punches_.erase(punches_.begin());
    std::random_device rd;
    punches_.push_back({ip, port, (uint32_t)rd(), now, 0, 0});
    if (on_peer) on_peer(ip);
}

// ---- packets ----
bool Directory::take_packet(uint32_t ip, uint16_t port, const uint8_t* data, size_t len, uint64_t now) {
    if (len == 8 && memcmp(data, kPunch1, 8) == 0) return true;
    if (len == 12 && memcmp(data, kPunch2, 8) == 0) {
        uint8_t ack[12];
        memcpy(ack, kPunchAck, 8);
        memcpy(ack + 8, data + 8, 4);
        send_(ip, port, ack, sizeof ack);
        return true;
    }
    if (len == 12 && memcmp(data, kPunchAck, 8) == 0) {
        std::lock_guard<std::mutex> l(mu_);
        for (size_t i = 0; i < punches_.size(); i++)
            if (punches_[i].ip == ip && punches_[i].port == port && memcmp(&punches_[i].nonce, data + 8, 4) == 0) {
                punches_.erase(punches_.begin() + (long)i);
                break;
            }
        return true;
    }
    if (len < kPrefixLen || memcmp(data, kPrefix, kPrefixLen) != 0) return false;
    if (len > kPacketMax) return true;
    std::lock_guard<std::mutex> l(mu_);
    take_text(ip, port, std::string((const char*)data + kPrefixLen, len - kPrefixLen), now);
    return true;
}

void Directory::take_text(uint32_t ip, uint16_t port, const std::string& text, uint64_t now) {
    const size_t nl = text.find('\n');
    const std::string head = text.substr(0, nl);
    const std::string body = nl == std::string::npos ? "" : text.substr(nl + 1);
    const std::vector<std::string> t = split_words(head, 8);
    if (t.empty()) return;
    const std::string& w = t[0];
    const size_t n = t.size();

    if (!(ip_ && ip == ip_ && port == port_)) {          // a peer: browser pings and their answers
        if (w == "ping" && n >= 2 && host_.publishing && t[1].size() <= 24 &&
            t[1].find_first_not_of("0123456789:") == std::string::npos)
            out(ip, port, "pong " + t[1]);
        else if (w == "pong" && n == 2) {
            const size_t c = t[1].find(':');
            if (c == std::string::npos) return;
            const uint32_t gen = (uint32_t)strtoul(t[1].c_str(), nullptr, 10);
            const size_t i = (size_t)atoi(t[1].c_str() + c + 1);
            const uint32_t k = gen - list_.ping_gen;
            if (i < list_.entries.size() && i < list_.pings.size() && k < list_.pings[i].tries &&
                now - list_.ping_at < kPingWindowMs && list_.entries[i].ip == ip &&
                list_.entries[i].port == port && list_.entries[i].ping_ms < 0)
                list_.entries[i].ping_ms = (int)(now - list_.pings[i].sent[k]);
        }
        return;
    }
    if (w == "cookie" && n >= 2 && t[1].size() < 64) {
        if (t[1] != cookie_) { prev_cookie_ = cookie_; cookie_ = t[1]; }
        // the address is proven: whatever waited for the cookie goes again now
        if (host_.publishing && !host_.stopped) send_hb(now);
        if (list_.state == WAITING && list_.pages_seen == 0) send_list(now);
        if (join_.state == WAITING) send_join(now);
        if (count_.state == WAITING) send_count(now);
        if (pres_.enabled && pres_.last) send_hello(now);
    } else if (w == "ok" && n >= 3 && host_.publishing) {
        if (!host_.registered || host_.id != t[1]) { host_.id = word(t[1], 7); push(EV_LISTED, host_.id); }
        host_.registered = true;
        host_.retry_ms = 0;
        host_.last_ok = now;
        const uint64_t iv = (uint64_t)atoi(t[2].c_str()) * 1000;
        host_.interval = iv >= 2000 && iv <= 120000 ? iv : 10000;
        host_.error.clear();
    } else if (w == "punch" && n >= 4 && host_.publishing && signed_by_server(t[3])) {
        uint32_t pip = 0;
        const bool relay = t[1] == "0";
        if (relay) pip = ip_;
        else if (!parse_ipv4(t[1], &pip)) pip = 0;
        const int p = atoi(t[2].c_str());
        if (pip && p >= 1024 && p <= 65535) punch(pip, (uint16_t)p, now);
    } else if (w == "servers" && n >= 4 && list_.state == WAITING) {
        const int page = atoi(t[1].c_str()), pages = atoi(t[2].c_str());
        if (page < 1 || page > 32 || pages < 1 || pages > 32 || (list_.pages_seen & (1u << (page - 1)))) return;
        list_.pages_seen |= 1u << (page - 1);
        list_.total = atoi(t[3].c_str());
        size_t at = 0;
        while (at < body.size() && list_.entries.size() < kMaxEntries) {
            size_t e = body.find('\n', at);
            const std::string line = body.substr(at, e == std::string::npos ? std::string::npos : e - at);
            at = e == std::string::npos ? body.size() : e + 1;
            const std::vector<std::string> f = split_words(line, 3);
            if (f.size() < 3 || f[0].empty() || f[0].size() >= 8) continue;
            Entry en;
            en.id = f[0];
            if (f[1] == "-" || !parse_addr(f[1], &en.ip, &en.port)) en.ip = en.port = 0;
            en.info = f[2].substr(0, 447);
            list_.entries.push_back(en);
        }
        const uint32_t all = pages >= 32 ? 0xffffffffu : (1u << pages) - 1;
        if (list_.pages_seen == all) list_.state = DONE;
    } else if (w == "joinok" && n >= 6 && join_.state == WAITING && strcasecmp(t[1].c_str(), join_.id.c_str()) == 0) {
        uint32_t jip = 0;
        if (t[2] == "0") jip = ip_;
        else if (!parse_ipv4(t[2], &jip)) jip = 0;
        const int p = atoi(t[3].c_str());
        if (!jip || p <= 0 || p > 65535) { fail(join_, "the directory sent a bad address"); return; }
        join_.result = {jip, (uint16_t)p, t[4] != "match", t[5] == "relay"};
        if (on_peer) on_peer(jip);
        join_.state = DONE;
    } else if (w == "count" && n >= 3) {
        count_.online = atoi(t[1].c_str());
        count_.lobbies = atoi(t[2].c_str());
        count_.answered = true;
        count_.state = DONE;
    } else if (w == "kick" && n >= 3 && signed_by_server(t[1])) {
        push(EV_KICKED, printable(body.empty() ? "removed by the server admins" : body));
    } else if (w == "block" && n >= 5 && signed_by_server(t[1])) {
        uint32_t bip = 0;
        const int p = atoi(t[3].c_str()), s = atoi(t[4].c_str());
        // never the directory itself, nor every port of its address (relayed players arrive from it)
        if (parse_ipv4(t[2], &bip) && !(bip == ip_ && (p == 0 || p == port_)) && p >= 0 && p <= 65535 && s > 0) {
            if (blocks_.size() >= kMaxBlocks) blocks_.erase(blocks_.begin());
            blocks_.push_back({bip, (uint16_t)p, now + (uint64_t)s * 1000});
        }
    } else if (w == "stop" && n >= 2 && host_.publishing && signed_by_server(t[1])) {
        host_.stopped = true;
        host_.registered = false;
        host_.error = printable(body.empty() ? "taken off the list by the server admins" : body);
        push(EV_STOPPED, host_.error);
    } else if (w == "err" && n >= 2) {
        std::string msg;
        for (size_t i = 2; i < n; i++) msg += (i > 2 ? " " : "") + t[i];
        take_error(word(t[1], 15), printable(msg), now);
    }
}

void Directory::take_error(const std::string& code, const std::string& text, uint64_t) {
    const std::string why = text.empty() ? code : text;
    const bool pin = code == "locked" || code == "badpin" || code == "pinlock";
    if (code == "noserver" || code == "rate" || code == "norelay" || pin) {
        if (join_.state == WAITING) fail(join_, why, code);
        else if (list_.state == WAITING && !pin) fail(list_, why, code);
        return;
    }
    if (host_.publishing) {
        if (host_.error != why) { host_.error = why; push(EV_ERROR, why); }
        if (code == "banned" || code == "full" || code == "killed") {
            host_.registered = false;
            host_.retry_ms = kRefusedRetryMs;
        }
    }
}

// ---- the frame ----
void Directory::retry(Request& r, uint64_t now, uint64_t timeout, void (Directory::*resend)(uint64_t)) {
    if (r.state != WAITING) return;
    if (now - r.start >= timeout) { fail(r, r.tries > 1 ? "UNC did not answer" : "no answer"); return; }
    if (now - r.last >= kRequestRetryMs && r.tries < kRequestTries) { ++r.tries; (this->*resend)(now); }
}

void Directory::frame(uint64_t now) {
    std::lock_guard<std::mutex> l(mu_);
    if (!ip_) return;
    if (host_.publishing && !host_.stopped) {
        const uint64_t every = host_.retry_ms ? host_.retry_ms : host_.registered ? host_.interval : kRegisterRetryMs;
        const bool changed = host_.info != host_.sent && now - host_.last >= kChangeMinMs;
        if (changed || now - host_.last >= every) send_hb(now);
        if (host_.registered && now - host_.last_ok > host_.interval * 3 + 2000) host_.registered = false;   // lost
    }
    if (pres_.enabled) {
        const bool changed = pres_.state + " " + pres_.server != pres_.sent && now - pres_.last >= kPresenceChangeMs;
        if (!pres_.last || changed || now - pres_.last >= kPresenceMs) send_hello(now);
    }
    retry(list_, now, kListTimeoutMs, &Directory::send_list);
    if (now - list_.ping_at < kPingWindowMs)
        for (size_t i = 0; i < list_.pings.size() && i < list_.entries.size(); i++) {
            const auto& p = list_.pings[i];
            if (list_.entries[i].ping_ms < 0 && p.tries && now - p.sent[p.tries - 1] >= kPingRetryMs) send_ping(i, now);
        }
    retry(join_, now, kJoinTimeoutMs, &Directory::send_join);
    retry(count_, now, kCountTimeoutMs, &Directory::send_count);
    for (size_t i = 0; i < punches_.size();) {
        Punch& p = punches_[i];
        if (now - p.start >= kPunchForMs) { punches_.erase(punches_.begin() + (long)i); continue; }
        if (now - p.last >= (p.sent < kPunchBurst ? kPunchBurstMs : kPunchSlowMs)) {
            uint8_t pkt[12];
            memcpy(pkt, kPunch2, 8);
            memcpy(pkt + 8, &p.nonce, 4);
            send_(p.ip, p.port, pkt, sizeof pkt);
            p.last = now;
            ++p.sent;
        }
        ++i;
    }
}

}  // namespace unc
