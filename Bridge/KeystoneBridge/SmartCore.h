// Smart's decisions, with no Arduino, network or Home code in here, so they can be compiled and run on a
// computer against a simulated AC (Bridge/tests/smart_core_test.cpp, run by CI before every firmware build).
// AC.h feeds it what ConnectLife reports and sends what it asks for. Temperatures are in the AC's own unit.
//
// What a Hisense unit does that this has to live with:
//  - Turbo (t_super) moves the unit's own set temperature (16 in cool, 30 or so in heat). That number is not
//    something a person picked, so it must never become Smart's set temperature.
//  - Changing mode, fan or temperature cancels Turbo, so Turbo is always sent on its own, last.
//  - The cloud can accept a command the AC never carries out, so a mode change counts only once the AC
//    reports it. Until then it is sent again.
#pragma once
#include <math.h>
#include <stdint.h>

namespace smart {

static const uint32_t MIN = 60UL * 1000UL;
static const uint32_t HOLD = 5 * MIN;          // the room must ask for the other mode this long
static const uint32_t DWELL = 10 * MIN;        // minimum between automatic switches
static const uint32_t RESEND = 75UL * 1000UL;  // the AC hasn't reported the new mode: send it again
static const uint32_t RESEND_SLOW = 10 * MIN;  // after three tries
static const uint32_t TURBO_MAX = 60 * MIN;    // Turbo never runs longer than this under Smart, whatever the readings say
static const uint32_t PIN_WAIT = 4 * MIN;      // a reported 16 (cool) has to stay without Turbo this long to count

enum { FAN = 0, HEAT = 1, COOL = 2 };

struct Obs {
  bool online = false, on = false, fahrenheit = false, turboSupported = false, turbo = false, sleep = false;
  int mode = COOL, target = 22;
};

struct Cfg {
  int set = 21;        // in the AC's unit
  float band = 3;      // in the AC's unit
  bool heat = true;    // the unit can heat
};

enum Event { NONE, ADOPTED, OTHER_MODE };

struct Plan {
  int mode = -1, turbo = -1, temp = -1, fan = -1;   // -1: leave alone
  int wanted = COOL;
  uint32_t waitMs = 0;                              // > 0: wants to switch, waiting this long
  bool any() const { return mode >= 0 || turbo >= 0 || temp >= 0 || fan >= 0; }
};

struct Mem {
  // As last reported by the AC.
  bool known = false, online = false, on = false, fahrenheit = false, sleep = false;
  int mode = COOL, target = 22;
  // Turbo.
  bool turboSupported = false, turboActive = false, turboArmed = false, turboSeenOn = false, turboStartup = false;
  int turboMode = -1, turboPin = -1;
  uint32_t turboSentAt = 0, turboEndedAt = 0, turboSince = 0;
  bool turboEnded = false;
  // Switching.
  int pendingMode = -1;
  uint32_t pendingSince = 0, lastSwitch = 0;
  bool switched = false;
  int lastSentMode = -1, lastSentTarget = -1;
  int expectMode = -1, tries = 0;                   // sent, not yet reported back
  uint32_t expectAt = 0, confirmedAt = 0;
  bool confirmed = false, tempSeen = true;           // tempSeen: the AC has reported the temperature sent with the switch
  bool force = false, directed = false;             // a person's change that hasn't been carried out yet
  int lastSet = -1;
  bool lastSetF = false;
  // Set temperature.
  int baseTarget = -1, tempTries = 0;
  uint32_t tempSentAt = 0;
  int heldTarget = -1;                              // reported, but it may be Turbo's: see turboLike()
  uint32_t heldSince = 0;
};

static inline float gapOf(bool f) { return f ? 2.0f : 1.0f; }

/// How far past the set temperature Turbo may run: up to 3 C, but never more than halfway to the point where
/// Smart would switch to the opposite mode (3 C past with a 3 C band used to trigger that switch every time).
static inline float turboPast(const Cfg &c, bool f) { return fminf(f ? 5.4f : 3.0f, c.band / 2); }

/// A number Turbo puts on the AC. The cloud can show it before it shows Turbo itself, and it was then taken for
/// the set temperature: Smart at 20 became Smart at 32, with Turbo on to get there.
static inline bool turboLike(int mode, int t, bool f) { return mode == HEAT ? t >= (f ? 86 : 30) : t <= (f ? 64 : 18); }

/// The mode to reason with: what was just sent, until the AC has had time to report it.
static inline int effectiveMode(const Mem &m) { return m.expectMode >= 0 ? m.expectMode : m.mode; }

/// Take in a fresh report from the AC.
static inline Event observe(Mem &m, const Obs &o, bool smartOn, bool heat, uint32_t now) {
  const bool wasKnown = m.known, wasOn = m.on, hadExpect = m.expectMode >= 0;
  const int prevMode = m.mode;
  m.known = true;
  m.online = o.online; m.on = o.on; m.fahrenheit = o.fahrenheit; m.sleep = o.sleep;
  m.mode = o.mode; m.target = o.target; m.turboSupported = o.turboSupported;

  if (m.expectMode >= 0 && m.mode == m.expectMode) {
    m.expectMode = -1; m.tries = 0;
    m.confirmed = true; m.confirmedAt = now;
  }

  if (!o.on) {
    m.turboArmed = m.turboActive = m.turboSeenOn = m.turboStartup = false;
    m.turboMode = -1; m.expectMode = -1; m.tries = 0; m.pendingMode = -1;
    return NONE;
  }
  if (wasKnown && !wasOn && smartOn) m.turboArmed = true;

  const bool turbo = o.turboSupported && o.turbo;
  if (turbo) {
    m.turboPin = o.target;
    if (!m.turboActive && smartOn) {     // switched on from an app, the remote or the panel
      m.turboActive = true; m.turboStartup = false; m.turboMode = o.mode; m.turboSince = now;
    }
    m.turboSeenOn = m.turboActive;
  } else {
    if (m.turboActive && m.turboSeenOn) {  // ended, by a person or by the unit
      m.turboActive = m.turboSeenOn = m.turboStartup = m.turboArmed = false;
      m.turboMode = -1;
      m.turboEnded = true; m.turboEndedAt = now;
    } else if (m.turboActive && now - m.turboSentAt > 3 * MIN) {  // never took
      m.turboActive = m.turboStartup = false;
      m.turboMode = -1;
    }
  }

  // Changes made outside the bridge: Equinox away from home Wi-Fi, the remote, the panel.
  Event ev = NONE;
  const int idle = heat ? HEAT : FAN;
  if (!turbo) {
    // Right after a switch made here the unit may show its own number for the new mode. Once it has shown ours,
    // or when the mode was changed by someone else along with the temperature (Equinox does that), it's a request.
    if (o.target == m.lastSentTarget) m.tempSeen = true;
    const bool afterSwitch = hadExpect || (!m.tempSeen && m.confirmed && now - m.confirmedAt < 3 * MIN);
    const bool turboLeftover = m.turboEnded && now - m.turboEndedAt < 5 * MIN && o.target == m.turboPin;
    bool hold = false;
    if (wasKnown && wasOn && smartOn && !afterSwitch && !turboLeftover && (o.mode == COOL || o.mode == HEAT) &&
        m.baseTarget >= 0 && o.target != m.baseTarget && o.target != m.lastSentTarget) {
      bool take = true;
      if (turboLike(o.mode, o.target, o.fahrenheit)) {
        if (m.heldTarget != o.target) { m.heldTarget = o.target; m.heldSince = now; }
        // Cooling to 16 is something people do ask for, so it counts once it stays. Heating to 30 never does.
        take = o.mode == COOL && now - m.heldSince >= PIN_WAIT;
        hold = !take && o.mode == COOL;
      }
      if (take) { m.lastSentTarget = o.target; ev = ADOPTED; }
    }
    if (!hold) m.heldTarget = -1;
    if (!turboLeftover && !hold) m.baseTarget = o.target;
  } else {
    m.heldTarget = -1;
  }
  if (wasKnown && wasOn && smartOn && !hadExpect && o.mode != prevMode && o.mode != COOL && o.mode != idle &&
      o.mode != m.lastSentMode)
    ev = OTHER_MODE;   // dry, fan or the unit's own Auto picked by hand
  return ev;
}

/// What to send now. `person` is true when someone just acted (any change, not only the set temperature).
/// Call only with Smart on. `room` may be NAN.
static inline Plan decide(Mem &m, const Cfg &c, float room, bool person, uint32_t now) {
  Plan p;
  const bool f = m.fahrenheit;
  const int idle = c.heat ? HEAT : FAN;

  // A new set temperature is a person's request, and stays one until the AC has carried it out. It used to
  // live for a single attempt: one failed call and the change sat behind the 30 minute timer.
  if (m.lastSet >= 0 && m.lastSetF == f && m.lastSet != c.set) {
    m.force = m.directed = true;
    m.tries = 0; m.tempTries = 0;
  }
  m.lastSet = c.set; m.lastSetF = f;
  if (person) { m.force = true; m.tries = 0; m.tempTries = 0; }

  const int cur = effectiveMode(m);
  const bool inSmart = cur == COOL || cur == idle;
  const bool haveRoom = isfinite(room);
  int wanted = inSmart ? cur : COOL;
  if (haveRoom) {
    const float d = room - c.set;
    if ((m.turboArmed || m.directed) && fabsf(d) >= gapOf(f)) wanted = d > 0 ? COOL : idle;
    else if (d >= c.band) wanted = COOL;
    else if (d <= -c.band) wanted = idle;
    else if (!inSmart) wanted = d >= 0 ? COOL : idle;
  }
  p.wanted = wanted;

  if (wanted != m.mode) {
    if (m.expectMode == wanted) {
      if (now - m.expectAt >= (m.tries < 3 ? RESEND : RESEND_SLOW)) p.mode = wanted;
    } else if (m.force || !inSmart || (m.turboArmed && haveRoom)) {
      p.mode = wanted;
    } else {
      if (m.pendingMode != wanted) { m.pendingMode = wanted; m.pendingSince = now; }
      uint32_t held = now - m.pendingSince, since = now - m.lastSwitch;
      uint32_t w1 = held >= HOLD ? 0 : HOLD - held;
      uint32_t w2 = !m.switched || since >= DWELL ? 0 : DWELL - since;
      p.waitMs = w1 > w2 ? w1 : w2;
      if (!p.waitMs) p.mode = wanted;
    }
  } else {
    m.pendingMode = -1;
    if (m.expectMode >= 0 && m.expectMode != wanted) m.expectMode = -1;
    if (haveRoom) m.force = m.directed = false;     // the AC reports what was asked for
  }

  const int final = p.mode >= 0 ? p.mode : cur;
  const bool heatOrCool = final == COOL || final == HEAT;

  // Turbo off: a little past the set temperature, or when the mode changes under it.
  if (m.turboActive) {
    const float past = turboPast(c, f);
    const bool reached = haveRoom && ((m.turboMode == COOL && room <= c.set - past) || (m.turboMode == HEAT && room >= c.set + past));
    if (reached || now - m.turboSince >= TURBO_MAX || final != m.turboMode || !heatOrCool) {
      p.turbo = 0;
      if (m.turboStartup) p.fan = 0;
      if (heatOrCool) p.temp = c.set;               // the unit may have left its Turbo temperature behind
    }
  }

  // Set temperature. Left alone while Turbo runs: that would cancel it, and the reported number isn't ours.
  if (heatOrCool && p.temp < 0 && m.target != c.set && !m.turboActive && m.heldTarget < 0) {
    const bool again = now - m.tempSentAt >= 3 * MIN && m.tempTries < 3;
    if (p.mode >= 0 || m.lastSentTarget != c.set || again) p.temp = c.set;
  }

  // Startup Turbo: one per activation, only once the AC is in the right mode at the right temperature.
  if (m.turboArmed && haveRoom) {
    const float d = room - c.set;
    const bool useful = m.turboSupported && !m.sleep && ((wanted == COOL && d >= gapOf(f)) || (wanted == HEAT && d <= -gapOf(f)));
    if (!useful || m.turboActive) m.turboArmed = false;
    else if (!p.any() && m.mode == wanted && m.expectMode < 0 && m.target == c.set) p.turbo = 1;
  }
  return p;
}

/// The cloud accepted the plan. Not called when sending failed, so everything in it is tried again.
static inline void sent(Mem &m, const Plan &p, uint32_t now) {
  if (p.mode >= 0) {
    m.expectMode = p.mode; m.expectAt = now; m.tries++;
    m.tempSeen = false;
    m.lastSentMode = p.mode; m.pendingMode = -1;
    m.lastSwitch = now; m.switched = true;
  }
  if (p.temp >= 0) {
    m.tempTries = m.lastSentTarget == p.temp ? m.tempTries + 1 : 1;
    m.lastSentTarget = p.temp; m.tempSentAt = now;
  }
  if (p.turbo == 1) {
    m.turboArmed = false; m.turboActive = true; m.turboSeenOn = false; m.turboStartup = true;
    m.turboMode = p.wanted; m.turboSentAt = m.turboSince = now;
  } else if (p.turbo == 0) {
    m.turboActive = m.turboSeenOn = m.turboStartup = false;
    m.turboMode = -1;
    m.turboEnded = true; m.turboEndedAt = now;
  }
}

/// Forget Turbo (Smart turned off, or a scene or Home took over).
static inline void dropTurbo(Mem &m) {
  m.turboArmed = m.turboActive = m.turboSeenOn = m.turboStartup = false;
  m.turboMode = -1;
}

}  // namespace smart
