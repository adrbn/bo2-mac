// stick_deadzone.h — the analog stick curve handed to the game (issue #14: "huge deadzone").
//
// The game filters each stick itself (t6mp 0x77ae50, same dvars and defaults in t6sp and t6zm):
// L = radial length of the XInput SHORTs / 32767; L < gpad_stick_deadzone_min (0.20) gives 0,
// L > 1 - gpad_stick_deadzone_max (0.99) gives 1, otherwise (L - 0.20) / 0.79, direction kept.
// So the first fifth of the stick throw does nothing. Both dvars are cheat protected: we cannot
// just lower them.
//
// Instead we pre-distort the stick (an anti-deadzone, as Steam Input does): our own small radial
// deadzone, rescaled to 0..1, then placed in the game's live band 0.20..0.99. The game undoes that
// placement, so the player gets out = (r - deadzone) / (1 - deadzone): continuous, no jump at
// either edge. If a player edits those two dvars, this mapping is off by that much.
//
// Self-check:
//   clang++ -std=c++17 -x c++ -DSTICK_DEADZONE_SELFTEST runtime/input/stick_deadzone.h -o /tmp/sdz && /tmp/sdz
#pragma once
#include <cmath>
#include <cstdint>

namespace stick {

constexpr float kGameMin = 0.20f;    // gpad_stick_deadzone_min default
constexpr float kGameMax = 0.01f;    // gpad_stick_deadzone_max default
constexpr float kDeadzone = 0.08f;   // ours: covers resting drift; XInput's own suggestion is 0.24

// GameController axis values (-1..1, Y up) -> the XInput SHORTs to hand the game.
inline void to_xinput(float x, float y, float deadzone, int16_t& ox, int16_t& oy) {
    const float r = std::hypot(x, y);
    if (r <= deadzone) { ox = oy = 0; return; }
    const float out = std::fmin((r - deadzone) / (1.f - deadzone), 1.f);
    const float len = kGameMin + (1.f - kGameMin - kGameMax) * out;   // the game maps this back to `out`
    const float k = len * 32767.f / r;                                // |result| <= len * 32767, no overflow
    ox = (int16_t)std::lround(x * k);
    oy = (int16_t)std::lround(y * k);
}

}  // namespace stick

#ifdef STICK_DEADZONE_SELFTEST
#include <cassert>
#include <cstdio>

// The game's filter, as disassembled at t6mp 0x77ae50: radial length after its deadzone.
static float game_filter(int16_t x, int16_t y) {
    const float L = std::hypot(x / 32767.f, y / 32767.f);
    if (stick::kGameMin > L) return 0.f;
    if (L > 1.f - stick::kGameMax) return 1.f;
    return (L - stick::kGameMin) / (1.f - (stick::kGameMin + stick::kGameMax));
}

int main() {
    const float dz = stick::kDeadzone;
    int16_t x, y;
    // Before: raw passthrough, 15% of the throw is swallowed by the game.
    assert(game_filter((int16_t)(0.15f * 32767), 0) == 0.f);
    // Inside our deadzone: centered.
    stick::to_xinput(dz * 0.99f, 0.f, dz, x, y);
    assert(x == 0 && y == 0);
    // Across the throw, every direction: the game ends up with our curve, no jump anywhere.
    for (int a = 0; a < 360; a += 15) {
        const float c = std::cos(a * 3.14159265f / 180.f), s = std::sin(a * 3.14159265f / 180.f);
        for (float r = dz + 0.002f; r <= 1.f; r += 0.01f) {
            stick::to_xinput(r * c, r * s, dz, x, y);
            const float want = (r - dz) / (1.f - dz);
            assert(std::fabs(game_filter(x, y) - want) < 1e-3f);
            assert((x * c + y * s) / std::hypot((float)x, (float)y) > 0.9999f);   // direction kept
        }
    }
    // Square-gated pads report diagonals past 1: full output, no SHORT overflow.
    stick::to_xinput(1.f, 1.f, dz, x, y);
    assert(game_filter(x, y) > 0.999f && x > 0 && y > 0);
    stick::to_xinput(-1.f, -1.f, dz, x, y);
    assert(game_filter(x, y) > 0.999f && x < 0 && y < 0);
    std::puts("stick_deadzone: ok");
}
#endif
