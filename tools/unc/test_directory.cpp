// End-to-end check of runtime/win32/unc_directory.cpp against the local mock directory (tools/unc/mock_directory.py),
// over loopback: a host publishes, a player lists, pings, joins (the host punches back), a private lobby refuses a
// missing and a wrong PIN, the count answers, the bye takes the lobby off. Run by tools/unc/test_directory.sh.
#include "../../runtime/win32/unc_directory.h"

#include <arpa/inet.h>
#include <fcntl.h>
#include <sys/socket.h>
#include <unistd.h>

#include <chrono>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <thread>

namespace {
int g_failed = 0;
#define CHECK(c) do { if (!(c)) { fprintf(stderr, "FAIL %s:%d %s\n", __FILE__, __LINE__, #c); g_failed++; } } while (0)

uint64_t now_ms() {
    using namespace std::chrono;
    return (uint64_t)duration_cast<milliseconds>(steady_clock::now().time_since_epoch()).count();
}

struct Peer {
    int fd = -1;
    uint16_t port = 0;
    unc::Directory dir;
    int game_packets = 0;                     // datagrams the directory left for the game
    int drop_pings = 0;                       // lose this many outgoing browser pings
    Peer() : dir([this](uint32_t ip, uint16_t p, const void* d, size_t n) {
        if (drop_pings > 0 && n > 11 && memcmp(d, "T6IX1 ping ", 11) == 0) { drop_pings--; return; }
        sockaddr_in a{};
        a.sin_family = AF_INET; a.sin_addr.s_addr = ip; a.sin_port = htons(p);
        sendto(fd, d, n, 0, (sockaddr*)&a, sizeof a);
    }) {
        fd = socket(AF_INET, SOCK_DGRAM, 0);
        sockaddr_in a{};
        a.sin_family = AF_INET; a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
        bind(fd, (sockaddr*)&a, sizeof a);
        socklen_t l = sizeof a;
        getsockname(fd, (sockaddr*)&a, &l);
        port = ntohs(a.sin_port);
        fcntl(fd, F_SETFL, O_NONBLOCK);
    }
    ~Peer() { close(fd); }
    void pump() {
        uint8_t b[2048];
        sockaddr_in a{};
        socklen_t l = sizeof a;
        ssize_t n;
        while ((n = recvfrom(fd, b, sizeof b, 0, (sockaddr*)&a, &l)) > 0) {
            if (!dir.take_packet(a.sin_addr.s_addr, ntohs(a.sin_port), b, (size_t)n, now_ms())) game_packets++;
            l = sizeof a;
        }
        dir.frame(now_ms());
    }
};

template <class F> bool until(Peer& a, Peer& b, F done, int ms = 5000) {
    for (int t = 0; t < ms; t += 10) {
        a.pump(); b.pump();
        if (done()) return true;
        std::this_thread::sleep_for(std::chrono::milliseconds(10));
    }
    return false;
}
}  // namespace

int main(int argc, char** argv) {
    const uint16_t ix_port = (uint16_t)(argc > 1 ? atoi(argv[1]) : 20800);
    const uint32_t lo = htonl(INADDR_LOOPBACK);
    Peer host, player;
    host.dir.set_server(lo, ix_port);
    player.dir.set_server(lo, ix_port);
    host.dir.set_identity(unc::make_uid(), "MacHost");
    player.dir.set_identity(unc::make_uid(), "MacPlayer");
    CHECK(unc::make_uid().size() == 16);
    CHECK(unc::info_value("\\a\\1\\b\\two", "b") == "two");
    CHECK(unc::info_value("\\a\\b\\b\\c", "b") == "c");
    CHECK(unc::info_safe("x\\y\n\"z;") == "xyz");

    // presence
    player.dir.presence(true, "mp", "menu", "", now_ms());
    // the host publishes a public lobby
    const std::string info = "\\hostname\\MacHost\\mapname\\mp_nuketown_2020\\gametype\\tdm\\players\\1\\max\\12"
                             "\\state\\lobby\\protocol\\2091\\mode\\mp\\plat\\macos";
    host.dir.host(true, info, now_ms());
    CHECK(until(host, player, [&] { return host.dir.listed(); }));
    const std::string id = host.dir.listed_id();
    CHECK(!id.empty());

    // the player lists it
    player.dir.request_list(0, 0, "mp", now_ms());
    CHECK(until(host, player, [&] { return player.dir.list_state() != unc::WAITING; }));
    CHECK(player.dir.list_state() == unc::DONE);
    int total = -1;
    auto rows = player.dir.list(&total);
    CHECK(total == 1 && rows.size() == 1);
    if (!rows.empty()) {
        CHECK(rows[0].id == id);
        CHECK(unc::info_value(rows[0].info, "plat") == "macos");
        CHECK(rows[0].port == host.port);
        player.dir.ping_list(now_ms());
        CHECK(until(host, player, [&] { return player.dir.list()[0].ping_ms >= 0; }));
        // a lost ping is sent again; the number times the try that was answered, not the first
        player.drop_pings = 1;
        player.dir.ping_list(now_ms());
        CHECK(until(host, player, [&] { return player.dir.list()[0].ping_ms >= 0; }));
        CHECK(player.drop_pings == 0 && player.dir.list()[0].ping_ms < 300);
    }

    // joins it: the player gets the host's address, the host punches it and the player acks
    player.dir.request_join(id, false, "", now_ms());
    CHECK(until(host, player, [&] { return player.dir.join_state() != unc::WAITING; }));
    CHECK(player.dir.join_state() == unc::DONE);
    const unc::Join j = player.dir.join();
    CHECK(j.ip == lo && j.port == host.port && j.lobby && !j.relay);
    // the punch burst runs about a second; acks end it, nothing reaches the game
    until(host, player, [] { return false; }, 400);
    CHECK(host.game_packets == 0 && player.game_packets == 0);

    // a private lobby: no PIN, then a wrong one
    host.dir.host(true, info + "\\pin\\1234", now_ms());
    until(host, player, [] { return false; }, 1300);
    player.dir.request_join(id, false, "", now_ms());
    CHECK(until(host, player, [&] { return player.dir.join_state() != unc::WAITING; }));
    CHECK(player.dir.join_state() == unc::FAILED && player.dir.join_code() == "locked");
    player.dir.request_join(id, false, "9999", now_ms());
    CHECK(until(host, player, [&] { return player.dir.join_state() != unc::WAITING; }));
    CHECK(player.dir.join_code() == "badpin");
    player.dir.request_join(id, false, "1234", now_ms());
    CHECK(until(host, player, [&] { return player.dir.join_state() != unc::WAITING; }));
    CHECK(player.dir.join_state() == unc::DONE);

    // the head count
    player.dir.request_count(now_ms());
    CHECK(until(host, player, [&] { return player.dir.count_state() == unc::DONE; }));
    int online = 0, lobbies = 0;
    CHECK(player.dir.count(&online, &lobbies) && online >= 1 && lobbies == 1);

    // the host leaves: the list is empty
    host.dir.host(false, "", now_ms());
    until(host, player, [] { return false; }, 200);
    player.dir.request_list(0, 0, "mp", now_ms());
    CHECK(until(host, player, [&] { return player.dir.list_state() != unc::WAITING; }));
    CHECK(player.dir.list().empty());

    // an unknown server
    player.dir.request_join("9999", false, "", now_ms());
    CHECK(until(host, player, [&] { return player.dir.join_state() != unc::WAITING; }));
    CHECK(player.dir.join_code() == "noserver");

    printf(g_failed ? "unc directory: %d FAILED\n" : "unc directory: all checks passed\n", g_failed);
    return g_failed ? 1 : 0;
}
