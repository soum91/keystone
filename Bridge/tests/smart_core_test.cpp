// g++ -std=c++17 -Wall -Wextra Bridge/tests/smart_core_test.cpp -o /tmp/t && /tmp/t
// Runs Smart against a simulated Hisense unit: a room that warms and cools, Turbo that moves the unit's own
// set temperature, and a cloud that can drop commands or fail outright.
#include "../KeystoneBridge/SmartCore.h"
#include <cstdio>
#include <cstdlib>
#include <functional>

using namespace smart;

static int failures = 0;
#define CHECK(c, ...) do { if (!(c)) { failures++; printf("FAIL %s:%d ", __func__, __LINE__); printf(__VA_ARGS__); printf("\n"); } } while (0)

struct AC {
  bool on = true, turbo = false;
  int mode = COOL, temp = 20, saved = 20;
  int tempsSent = 0, modesSent = 0;
  int pin = 30;                             // where Turbo puts the set temperature in heat
  bool flagLate = false;                    // the cloud reports Turbo's temperature but not (yet) Turbo itself
  void apply(const Plan &p) {
    if (p.turbo == 0 && turbo) { turbo = false; temp = saved; }
    if (p.fan >= 0 && turbo) { turbo = false; temp = saved; }
    if (p.temp >= 0) { turbo = false; temp = saved = p.temp; tempsSent++; }
    if (p.mode >= 0) { if (turbo) { turbo = false; temp = saved; } mode = p.mode; modesSent++; }
    if (p.turbo == 1) { saved = temp; turbo = true; temp = mode == HEAT ? pin : 16; }
  }
  Obs obs() const { Obs o; o.online = true; o.on = on; o.turboSupported = true; o.turbo = turbo && !flagLate; o.mode = mode; o.target = temp; return o; }
};

struct Sim {
  AC ac; Mem m; Cfg c; float room = 21; uint32_t now = 1000000; bool smartOn = true;
  float outside = 20;                       // what the room drifts toward
  std::function<bool()> cloudOK = [] { return true; };    // the call succeeds
  std::function<bool()> acTakes = [] { return true; };    // the AC carries it out
  int flips = 0, events = 0; bool person = false;
  void tick() {                             // one minute
    now += MIN;
    if (ac.on) {
      float k = ac.turbo ? 0.25f : 0.12f;
      if (ac.mode == COOL && room > ac.temp) room -= k;
      if (ac.mode == HEAT && room < ac.temp) room += k;
    }
    room += (outside - room) * 0.004f;
    Event e = observe(m, ac.obs(), smartOn, c.heat, now);
    if (e == ADOPTED) { c.set = ac.temp; events++; person = true; }
    if (e == OTHER_MODE) { smartOn = false; events++; }
    if (!smartOn || !ac.on) return;
    Plan p = decide(m, c, room, person, now);
    person = false;
    if (!p.any()) return;
    if (!cloudOK()) return;
    sent(m, p, now);
    if (!acTakes()) return;
    int before = ac.mode;
    ac.apply(p);
    if (ac.mode != before) flips++;
  }
  void run(int minutes) { while (minutes-- > 0) tick(); }
};

// Dec 27: Smart at 16, room 20.5, set raised to 24. Must heat at once.
static void raiseSetSwitchesToHeat() {
  Sim s; s.c.set = 16; s.ac.temp = s.ac.saved = 16; s.room = 20.5; s.run(60);
  s.room = 20.5; s.c.set = 24; s.tick();
  CHECK(s.ac.mode == HEAT && s.ac.temp == 24, "mode %d temp %d", s.ac.mode, s.ac.temp);
}
// Same, right after an automatic switch and with the first calls failing: the request must survive.
static void requestSurvivesFailedCalls() {
  for (int fails = 1; fails <= 5; fails++) {
    Sim s; s.c.set = 16; s.ac.temp = s.ac.saved = 16; s.room = 20.5; s.run(3);
    s.m.switched = true; s.m.lastSwitch = s.now;
    int left = fails; s.cloudOK = [&] { return left-- <= 0; };
    s.c.set = 24; s.run(fails + 1);
    CHECK(s.ac.mode == HEAT, "%d failed calls: mode %d", fails, s.ac.mode);
  }
}
// The cloud says OK but the AC does nothing, twice.
static void ignoredCommandIsSentAgain() {
  Sim s; s.c.set = 16; s.ac.temp = s.ac.saved = 16; s.room = 20.5; s.run(3);
  int left = 2; s.acTakes = [&] { return left-- <= 0; };
  s.c.set = 24; s.run(6);
  CHECK(s.ac.mode == HEAT, "mode %d", s.ac.mode);
}
// Dec 25: 18 -> 23 heats, and must not flip to cool on arrival, Turbo or not.
static void reachingSetDoesNotReverse() {
  for (bool turbo : {false, true}) {
    Sim s; s.c.set = 18; s.ac.temp = s.ac.saved = 18; s.room = 18; s.outside = 18; s.run(30);
    s.c.set = 23; if (turbo) s.m.turboArmed = true;
    s.run(12 * 60);
    CHECK(s.ac.mode == HEAT && s.flips == 1, "turbo %d: mode %d flips %d room %.1f", turbo, s.ac.mode, s.flips, s.room);
    CHECK(fabsf(s.room - 23) < 2, "turbo %d: room %.1f", turbo, s.room);
  }
}
// Turbo moves the unit to 16 (or 30). Smart's own set temperature must not follow it, whoever started Turbo.
static void turboTemperatureIsNotAdopted() {
  for (bool byHand : {false, true}) for (bool heat : {false, true}) {
    Sim s; s.c.set = 21; s.ac.temp = s.ac.saved = 21; s.outside = heat ? 10 : 32; s.ac.mode = heat ? HEAT : COOL;
    s.room = heat ? 15 : 27; s.run(2);
    if (byHand) { s.ac.saved = s.ac.temp; s.ac.turbo = true; s.ac.temp = heat ? 30 : 16; } else s.m.turboArmed = true;
    bool saw = false;
    for (int i = 0; i < 300; i++) { s.tick(); saw |= s.ac.turbo; }
    CHECK(saw, "hand %d heat %d: Turbo never ran", byHand, heat);
    CHECK(s.c.set == 21 && s.events == 0, "hand %d heat %d: set became %d", byHand, heat, s.c.set);
    CHECK(!s.ac.turbo && s.ac.temp == 21, "hand %d heat %d: turbo %d, unit left at %d", byHand, heat, s.ac.turbo, s.ac.temp);
    CHECK(s.flips == 0, "hand %d heat %d: flipped", byHand, heat);
  }
}
// A unit that keeps 16 after Turbo ends gets put back.
static void leftoverTurboTemperatureIsCorrected() {
  Sim s; s.c.set = 21; s.ac.temp = s.ac.saved = 21; s.outside = 30; s.room = 26; s.run(2);
  s.ac.turbo = true; s.ac.temp = 16; s.run(3);
  s.ac.turbo = false; s.ac.temp = 16; s.run(4);
  CHECK(s.c.set == 21 && s.ac.temp == 21, "set %d unit %d", s.c.set, s.ac.temp);
}
// A temperature picked on the remote or by Equinox away from home is followed.
static void outsideTemperatureIsAdopted() {
  Sim s; s.c.set = 18; s.ac.temp = s.ac.saved = 18; s.room = 19; s.run(10);
  s.ac.temp = s.ac.saved = 24; s.run(2);
  CHECK(s.c.set == 24 && s.ac.mode == HEAT, "set %d mode %d", s.c.set, s.ac.mode);
}
// Equinox sends mode and temperature together. The bridge must take both, not put its old temperature back.
static void outsideModeAndTemperatureAreAdopted() {
  Sim s; s.c.set = 16; s.ac.temp = s.ac.saved = 16; s.room = 17; s.outside = 17; s.run(10);
  s.ac.mode = HEAT; s.ac.temp = s.ac.saved = 23; int sentBefore = s.ac.tempsSent + s.ac.modesSent;
  s.run(60);
  CHECK(s.c.set == 23 && s.ac.mode == HEAT && s.ac.temp == 23, "set %d mode %d temp %d", s.c.set, s.ac.mode, s.ac.temp);
  CHECK(s.ac.tempsSent + s.ac.modesSent == sentBefore, "%d needless commands", s.ac.tempsSent + s.ac.modesSent - sentBefore);
}
// A change made elsewhere right after the bridge switched modes counts too.
static void outsideChangeSoonAfterSwitch() {
  Sim s; s.c.set = 16; s.ac.temp = s.ac.saved = 16; s.room = 20; s.outside = 20; s.run(10);
  s.c.set = 23; s.run(2);
  s.ac.temp = s.ac.saved = 25; s.run(3);
  CHECK(s.c.set == 25 && s.ac.temp == 25, "set %d temp %d", s.c.set, s.ac.temp);
}
static void otherModeTurnsSmartOff() {
  Sim s; s.run(5); s.ac.mode = 3; s.tick();
  CHECK(!s.smartOn && s.ac.mode == 3, "smart %d mode %d", s.smartOn, s.ac.mode);
}
// More than the band away with nobody touching anything: switches within 15 minutes, both ways.
static void driftSwitchesByItself() {
  Sim s; s.c.set = 22; s.ac.temp = s.ac.saved = 22; s.room = 21; s.outside = 21; s.run(30);
  s.room = 18.5; s.outside = 15;
  int t = 0; while (s.ac.mode != HEAT && t < 60) { s.tick(); t++; }
  CHECK(t <= 15, "cool to heat took %d min", t);
  s.room = 25.5; s.outside = 35; t = 0;
  while (s.ac.mode != COOL && t < 60) { s.tick(); t++; }
  CHECK(t <= 15, "heat to cool took %d min", t);
}
// A day in a room that wants one direction: no needless switching or repeated commands.
static void quietDay() {
  for (float out : {12.f, 22.f, 33.f}) {
    Sim s; s.c.set = 22; s.ac.temp = s.ac.saved = 22; s.room = 22; s.outside = out; s.run(24 * 60);
    CHECK(s.flips <= 1, "outside %.0f: %d flips", out, s.flips);
    CHECK(s.ac.tempsSent + s.ac.modesSent <= 3, "outside %.0f: %d commands", out, s.ac.tempsSent + s.ac.modesSent);
  }
}
// Jan 1 2027: set 20, Turbo on in heat, two hours later the room was past 25 (31 at the AC) and it was still
// going. The cloud shows Turbo's own 32 a poll before it shows Turbo, and 32 was taken for the set temperature.
static void turboTemperatureReportedBeforeTurbo() {
  for (int late : {1, 2, 3}) for (bool heat : {true, false}) {
    Sim s; s.c.set = 20; s.ac.pin = 32; s.ac.temp = s.ac.saved = 20; s.ac.mode = heat ? HEAT : COOL;
    s.room = heat ? 17 : 24; s.outside = heat ? 15 : 30; s.run(5);
    s.ac.turbo = true; s.ac.temp = heat ? 32 : 16; s.ac.flagLate = true; s.run(late);
    s.ac.flagLate = false;
    float worst = s.room;
    for (int i = 0; i < 120; i++) { s.tick(); worst = heat ? fmaxf(worst, s.room) : fminf(worst, s.room); }
    CHECK(s.c.set == 20, "late %d heat %d: set became %d", late, heat, s.c.set);
    CHECK(!s.ac.turbo && fabsf(worst - 20) < 2.5, "late %d heat %d: turbo %d, room reached %.1f", late, heat, s.ac.turbo, worst);
  }
}
// Never longer than an hour, even with a room reading that doesn't move.
static void turboHasATimeLimit() {
  for (int mode : {HEAT, COOL}) {
    Sim s; s.c.set = 21; s.ac.temp = s.ac.saved = 21; s.ac.mode = mode; s.run(2);
    s.ac.saved = 21; s.ac.turbo = true; s.ac.temp = mode == HEAT ? 32 : 16;
    int t = 0;
    while (s.ac.turbo && t < 300) { s.room = mode == HEAT ? 19 : 23; s.tick(); t++; }
    CHECK(t <= 62, "mode %d: %d min", mode, t);
    CHECK(s.ac.temp == 21, "mode %d: left at %d", mode, s.ac.temp);
  }
}
// 32 in heat is never a request, 16 in cool is one when it stays.
static void outsideSixteenStillWorks() {
  Sim s; s.run(5); s.ac.temp = s.ac.saved = 16; s.run(6);
  CHECK(s.c.set == 16 && s.ac.temp == 16, "set %d temp %d", s.c.set, s.ac.temp);
  Sim h; h.ac.mode = HEAT; h.room = h.outside = 20; h.run(5); h.ac.temp = h.ac.saved = 32; h.run(8);
  CHECK(h.c.set == 21 && h.ac.temp == 21, "heat: set %d temp %d", h.c.set, h.ac.temp);
}
static void noTurboWithSleep() {
  Mem m; Cfg c; c.set = 20; Obs o; o.online = o.on = o.turboSupported = o.sleep = true; o.target = 20;
  observe(m, o, true, true, 1000); m.turboArmed = true;
  CHECK(decide(m, c, 25, true, 2000).turbo != 1, "Turbo started with Sleep on");
}

int main() {
  turboTemperatureReportedBeforeTurbo(); turboHasATimeLimit(); outsideSixteenStillWorks();
  raiseSetSwitchesToHeat(); requestSurvivesFailedCalls(); ignoredCommandIsSentAgain(); reachingSetDoesNotReverse();
  turboTemperatureIsNotAdopted(); leftoverTurboTemperatureIsCorrected(); outsideTemperatureIsAdopted();
  outsideModeAndTemperatureAreAdopted(); outsideChangeSoonAfterSwitch();
  otherModeTurnsSmartOff(); driftSwitchesByItself(); quietDay(); noTurboWithSleep();
  printf(failures ? "%d check(s) failed\n" : "Smart core: all checks passed\n", failures);
  return failures ? 1 : 0;
}
