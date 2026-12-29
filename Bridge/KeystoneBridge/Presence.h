// Wi-Fi presence: arrive/leave scenes that don't depend on the phone's GPS or on iOS waking an app.
// The bridge asks the router (the Switchyard plugin's "clients" list) whether this phone is connected.
// Plain rules: joining = arrived; gone for 3 minutes = left (short drops while the phone sleeps don't count).
// Room rules (minSignal set): arrived = the phone's signal at the router is at least minSignal on two
// samples in a row; left = signal 8 dB under that, or off Wi-Fi, for 5 minutes. A reading only counts
// when the router heard the phone in the last 15 s, so a sleeping phone keeps its last state.
// The phone is the one Afterglow last sent its lights from: its IP is matched to a MAC on the router.
// iPhones use a fixed private Wi-Fi address per network unless "Rotate" is chosen for that network.
#pragma once

namespace presence {

static String phoneIp, phoneMac;
static int8_t state = -1;            // -1 unknown, 0 away, 1 home
static uint32_t lastSeen = 0, nextPoll = 0, changedAt = 0;
static int lastSignal = 0;
static int32_t lastAge = -1;         // ms since the router last heard the phone
static String lastError;

static void begin() { phoneMac = prefs.getString("pr_mac", ""); }

static void notePhone(const String &ip) {
  if (ip.length() && ip != phoneIp) { phoneIp = ip; }
}

static bool isPresenceRule(const sceneauto::RuleEntry &r) { return r.event == "wifiArrive" || r.event == "wifiLeave"; }

static bool wanted() {
  for (auto &r : sceneauto::lightRules) if (isPresenceRule(r)) return true;
  return false;
}

static bool roomRules() {
  for (auto &r : sceneauto::lightRules) if (isPresenceRule(r) && r.minSignal) return true;
  return false;
}

static void runRule(sceneauto::RuleEntry &r, const String &why) {
  if (!sceneauto::conditions(r)) { logEvent(why + ": " + r.name + " skipped (conditions)"); return; }
  logEvent(why + ": " + r.name);
  sceneauto::run(r);
}

static void fire(const char *event) {
  for (auto &r : sceneauto::lightRules) {
    if (r.event != event || r.minSignal) continue;
    runRule(r, event[4] == 'A' ? "Arrived home (Wi-Fi)" : "Left home (Wi-Fi)");
  }
}

static void roomStep(bool here, bool fresh, int sig) {
  for (auto &r : sceneauto::lightRules) {
    if (!isPresenceRule(r) || !r.minSignal) continue;
    bool strong = here && fresh && sig >= r.minSignal;
    bool weak = !here || (fresh && sig < r.minSignal - 8);
    if (r.roomIn == -1) {                       // first reading after boot or a rule change: no firing
      if (strong) r.roomIn = 1; else if (weak) r.roomIn = 0;
      r.roomCount = 0; r.weakSince = 0;
      continue;
    }
    if (r.roomIn == 0) {
      r.roomCount = strong ? r.roomCount + 1 : 0;
      if (r.roomCount >= 2) {
        r.roomIn = 1; r.roomCount = 0; r.weakSince = 0;
        if (r.event == "wifiArrive") runRule(r, "Entered room (Wi-Fi " + String(sig) + " dBm)");
      }
    } else {
      if (!weak) { r.weakSince = 0; continue; }
      if (!r.weakSince) r.weakSince = millis() | 1;
      if (millis() - r.weakSince >= 5UL * 60UL * 1000UL) {
        r.roomIn = 0; r.weakSince = 0;
        if (r.event == "wifiLeave") runRule(r, "Left room (Wi-Fi)");
      }
    }
  }
}

static bool stationOk = true;          // router plugin v34+ has the cheap "station" lookup
static uint32_t stationRetryAt = 0;

static void poll() {
  if (!router::configured() || !wanted()) return;
  if ((int32_t)(millis() - nextPoll) < 0) return;
  if (!stationOk && (int32_t)(millis() - stationRetryAt) >= 0) stationOk = true;   // plugin may have been updated
  bool fast = roomRules() && phoneMac.length() && stationOk;
  nextPoll = millis() + (fast ? 10000UL : 30000UL);
  if (ESP.getMaxAllocHeap() < 20000) { lastError = "low memory"; return; }
  bool here = false, fresh = false;
  int sig = 0;
  String out;
  if (phoneMac.length() && stationOk) {
    // One device, one iwinfo call on the router: well under a second, tiny reply.
    if (router::call("station", "{\"mac\":\"" + phoneMac + "\"}", out, 2500) != 200) {
      if (router::lastError == "plugin isn't on the router") {
        stationOk = false; stationRetryAt = millis() + 30UL * 60UL * 1000UL;
        logEvent("Wi-Fi presence: router plugin is older than v34, using the slow client list every 30 s");
      } else lastError = router::lastError;
      return;
    }
    JsonDocument d;
    if (deserializeJson(d, out)) { lastError = "bad router reply"; return; }
    if (d["error"].is<const char *>()) { lastError = d["error"].as<String>(); return; }
    here = d["here"] | false;
    if (here) {
      sig = d["s"] | 0;
      lastAge = d["a"].is<int>() ? d["a"].as<int>() : -1;
      fresh = sig != 0 && (lastAge < 0 || lastAge <= 15000);
      if (sig) lastSignal = sig;
    }
  } else {
    if (router::call("clients", "{}", out, 5000) != 200) { lastError = router::lastError; return; }
    JsonDocument filter;
    filter["c"][0]["m"] = true; filter["c"][0]["i"] = true; filter["c"][0]["evidence"] = true;
    filter["c"][0]["s"] = true; filter["c"][0]["a"] = true;
    JsonDocument d;
    if (deserializeJson(d, out, DeserializationOption::Filter(filter))) { lastError = "bad router reply"; return; }
    out = String();
    for (JsonObject c : d["c"].as<JsonArray>()) {
      String m = c["m"] | "", ip = c["i"] | "", ev = c["evidence"] | "";
      if (!phoneMac.length() && phoneIp.length() && ip == phoneIp) {   // learn which device is the phone
        phoneMac = m; prefs.putString("pr_mac", phoneMac);
        logEvent("Wi-Fi presence: this phone is " + m);
      }
      if (phoneMac.length() && m == phoneMac && (ev == "associated" || ev == "driver")) {
        here = true;
        sig = c["s"] | 0;
        lastAge = c["a"].is<int>() ? c["a"].as<int>() : -1;
        fresh = sig != 0 && (lastAge < 0 || lastAge <= 15000);
        if (sig) lastSignal = sig;
      }
    }
  }
  lastError = phoneMac.length() ? (stationOk || !roomRules() ? "" : "update the router plugin for the room trigger")
                                : "phone not identified yet (open Afterglow at home)";
  if (!phoneMac.length()) return;
  if (here) lastSeen = millis(); else lastAge = -1;
  roomStep(here, fresh, sig);
  if (state == -1) { state = here ? 1 : 0; changedAt = millis(); return; }
  if (here && state == 0) { state = 1; changedAt = millis(); fire("wifiArrive"); }
  else if (!here && state == 1 && millis() - lastSeen >= 3UL * 60UL * 1000UL) { state = 0; changedAt = millis(); fire("wifiLeave"); }
}

static void info(JsonDocument &d) {
  if (!wanted() && !phoneMac.length()) return;
  JsonObject o = d["presence"].to<JsonObject>();
  o["phone"] = phoneMac;
  o["state"] = state == 1 ? "home" : state == 0 ? "away" : "unknown";
  if (lastSignal) o["signal"] = lastSignal;
  if (lastAge >= 0) o["heardMs"] = lastAge;
  int8_t room = -1;
  for (auto &r : sceneauto::lightRules) if (isPresenceRule(r) && r.minSignal && r.roomIn != -1) { room = r.roomIn; break; }
  if (room != -1) o["room"] = room == 1;
  double e = sceneauto::sunElevation();
  if (isfinite(e)) o["sun"] = round(e * 10) / 10.0;
  o["dark"] = sceneauto::isDark();
  if (lastError.length()) o["error"] = lastError;
}

static void forget() { phoneMac = ""; prefs.remove("pr_mac"); state = -1; stationOk = true; }

}  // namespace presence
