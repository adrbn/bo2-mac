// UNC directory client: bo2-mac's own implementation of the UNC (Unbound Network Crossplay) directory protocol,
// written from its wire format (third_party/unc, integration/HANDOFF.md upstream). Plain C++, no guest memory: the
// runtime (dw_local.cpp) owns the game's UDP socket, hands every datagram from the directory or a peer to
// take_packet(), and sends what this file asks for through the send callback, from that same bound socket.
//
// Text messages start with "T6IX1 ". Addresses are IPv4 in network order, ports in host order.
//   host   -> ix   hb <cookie> <seq>\n<info>       ix -> host  ok <id> <interval s>
//   host   -> ix   bye <cookie>                    ix -> any   cookie <cookie>    ix -> any  err <code> <text>
//   client -> ix   list <cookie> <proto|*> <netfieldchk|*> <mode|*> <uid|-> <plat|->
//   ix -> client   servers <page> <pages> <total>\n<id> <ip:port|-> <info>\n...
//   client -> ix   join <cookie> <id> <direct|relay> <uid|-> [<pin>]
//   ix -> host     punch <ip|0> <port> <cookie>    ix -> client  joinok <id> <ip|0> <port> <lobby|match> <direct|relay>
//   client -> ix   count <cookie>                  ix -> client  count <online> <lobbies>
//   any -> ix      hello <cookie> <uid|-> <plat|-> <mode|-> <state> <server|->\n<name>
//   client <-> host ping <token> / pong <token>
//   ix -> player   kick <cookie> <s>\n<reason>     ix -> host  block <cookie> <ip> <port> <s>   stop <cookie>\n<reason>
// NAT punch: "T6PUNCH" 2 + 4-byte nonce, answered "T6PACK!" 2 + the nonce; "T6PUNCH" 1 alone is a bare hello.
#pragma once
#include <cstdint>
#include <functional>
#include <mutex>
#include <string>
#include <vector>

namespace unc {

constexpr const char* kPlatform = "macos";     // this port's platform ID on UNC
constexpr uint16_t kDefaultPort = 20800;

enum State { IDLE = 0, WAITING = 1, DONE = 2, FAILED = 3 };

struct Entry {
    std::string id;
    uint32_t ip = 0;          // 0 when the directory hides the address (player lobbies)
    uint16_t port = 0;
    int ping_ms = -1;
    std::string info;         // \hostname\..\mapname\..\gametype\..\players\..\max\..\state\..
};

struct Join {
    uint32_t ip = 0;
    uint16_t port = 0;
    bool lobby = true;        // false: a running match
    bool relay = false;
};

enum EventType { EV_LISTED = 1, EV_ERROR = 2, EV_KICKED = 3, EV_STOPPED = 4 };
struct Event { EventType type; std::string text; };

class Directory {
public:
    using Send = std::function<void(uint32_t ip, uint16_t port, const void* data, size_t len)>;
    explicit Directory(Send send) : send_(std::move(send)) {}
    // Called (under the directory's lock) with each peer the directory introduces: a joining player this host is
    // told to punch, or the host a join leads to. The runtime lets game traffic through to those addresses only.
    std::function<void(uint32_t ip)> on_peer;

    // The directory's address; ip 0 turns everything off.
    void set_server(uint32_t ip, uint16_t port);
    bool is_server(uint32_t ip, uint16_t port) const;
    uint32_t server_ip() const;
    void set_identity(const std::string& uid, const std::string& name);

    // Every datagram before the game sees it: true when it was directory or punch traffic (not for the game).
    bool take_packet(uint32_t ip, uint16_t port, const uint8_t* data, size_t len, uint64_t now_ms);
    // Retries, heartbeats, presence and punches. The game thread, every frame or so.
    void frame(uint64_t now_ms);

    // Host: publish (or update) this lobby's info string; publish false sends one bye if it was listed.
    void host(bool publish, const std::string& info, uint64_t now_ms);
    bool listed() const;
    std::string listed_id() const;
    std::string host_error() const;

    // Presence: mode "mp"/"zm", state "menu"/"lobby"/"play"/"host", server id or "".
    void presence(bool enabled, const std::string& mode, const std::string& state, const std::string& server,
                  uint64_t now_ms);

    // Browser. protocol 0 = any.
    void request_list(int protocol, uint32_t netfieldchk, const std::string& mode, uint64_t now_ms);
    State list_state() const;
    std::vector<Entry> list(int* total = nullptr) const;
    std::string list_error() const;
    void ping_list(uint64_t now_ms);

    void request_count(uint64_t now_ms);
    State count_state() const;
    bool count(int* online, int* lobbies) const;

    void request_join(const std::string& id, bool relay, const std::string& pin, uint64_t now_ms);
    State join_state() const;
    Join join() const;
    // After FAILED: "locked", "badpin", "pinlock", "noserver", "rate", "norelay", "banned", "" (no answer).
    std::string join_code() const;
    std::string join_error() const;
    void cancel_join();

    // An admin block: this host drops that peer for a while.
    bool blocked(uint32_t ip, uint16_t port, uint64_t now_ms) const;
    bool take_event(Event* out);

private:
    struct Request {
        State state = IDLE;
        uint64_t start = 0, last = 0;
        int tries = 0;
        std::string error, code;
    };
    struct Punch { uint32_t ip; uint16_t port; uint32_t nonce; uint64_t start, last; int sent; };
    struct Block { uint32_t ip; uint16_t port; uint64_t until; };

    void out(uint32_t ip, uint16_t port, const std::string& text);
    void to_server(const std::string& text);
    const char* cookie() const { return cookie_.empty() ? "-" : cookie_.c_str(); }
    bool signed_by_server(const std::string& c) const { return !c.empty() && (c == cookie_ || c == prev_cookie_); }
    void send_hb(uint64_t now);
    void send_list(uint64_t now);
    void send_join(uint64_t now);
    void send_count(uint64_t now);
    void send_ping(size_t i, uint64_t now);
    void send_hello(uint64_t now);
    void take_text(uint32_t ip, uint16_t port, const std::string& text, uint64_t now);
    void take_error(const std::string& code, const std::string& text, uint64_t now);
    void fail(Request& r, const std::string& why, const std::string& code = "");
    void retry(Request& r, uint64_t now, uint64_t timeout, void (Directory::*resend)(uint64_t));
    void punch(uint32_t ip, uint16_t port, uint64_t now);
    void push(EventType t, const std::string& text);

    mutable std::mutex mu_;
    Send send_;
    uint32_t ip_ = 0;
    uint16_t port_ = 0;
    std::string cookie_, prev_cookie_, uid_, name_;

    struct {
        bool publishing = false, registered = false, stopped = false, bye_due = false;
        std::string id, info, sent, error;
        uint64_t last = 0, last_ok = 0, retry_ms = 0;
        uint64_t interval = 10000;
        int seq = 0;
    } host_;
    struct {
        bool enabled = false;
        std::string mode, state, server, sent;
        uint64_t last = 0;
    } pres_;
    struct : Request {
        int protocol = 0;
        uint32_t chk = 0;
        std::string mode;
        uint32_t pages_seen = 0;
        int total = 0;
        uint32_t ping_gen = 0;                    // first token of this round; try k answers with ping_gen + k
        uint64_t ping_at = 0;
        std::vector<Entry> entries;
        struct PingTry { uint64_t sent[3] = {}; uint8_t tries = 0; };
        std::vector<PingTry> pings;               // one per entry, for the current round
    } list_;
    struct : Request { int online = 0, lobbies = 0; bool answered = false; } count_;
    struct : Request { std::string id, pin; bool relay = false; Join result; } join_;
    std::vector<Punch> punches_;
    std::vector<Block> blocks_;
    std::vector<Event> events_;
};

// Info-string helper: the value of \key\ in a backslash info string, "" when absent.
std::string info_value(const std::string& info, const std::string& key);
// Keeps an info value from breaking the string: no backslash, no newline, printable ASCII.
std::string info_safe(const std::string& v, size_t max = 63);
// "a.b.c.d:port" -> ip (network order) and port; false when malformed.
bool parse_addr(const std::string& text, uint32_t* ip, uint16_t* port);
// A new player id: 16 hex digits.
std::string make_uid();

}  // namespace unc
