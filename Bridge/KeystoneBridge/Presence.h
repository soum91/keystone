// Wi-Fi presence: arrive/leave scenes that don't depend on the phone's GPS or on iOS waking an app.
// The bridge asks the router (the Switchyard plugin's "clients" list) every 30 s whether this phone is
// connected. Joining = arrived; gone for 3 minutes = left (short drops while the phone sleeps don't count).
// The phone is the one Afterglow last sent its lights from: its IP is matched to a MAC on the router.
// iPhones use a fixed private Wi-Fi address per network unless "Rotate" is chosen for that network.
#pragma once

namespace presence {

static String phoneIp, phoneMac;
static int8_t state = -1;            // -1 unknown, 0 away, 1 home
static uint32_t lastSeen = 0, nextPoll = 0, changedAt = 0;
static int lastSignal = 0;
static String lastError;

static void begin() { phoneMac = prefs.getString("pr_mac", ""); }

static void notePhone(const String &ip) {
  if (ip.length() && ip != phoneIp) { phoneIp = ip; }
}

static bool wanted() {
  for (auto &r : sceneauto::lightRules) if (r.event == "wifiArrive" || r.event == "wifiLeave") return true;
  return false;
}

static void fire(const char *event) {
  for (auto &r : sceneauto::lightRules) {
    if (r.event != event) continue;
    if (!sceneauto::conditions(r)) continue;
    logEvent(String(event[4] == 'A' ? "Arrived home" : "Left home") + " (Wi-Fi): " + r.name);
    sceneauto::run(r);
  }
}

static void poll() {
  if (!router::configured() || !wanted()) return;
  if ((int32_t)(millis() - nextPoll) < 0) return;
  nextPoll = millis() + 30000UL;
  if (ESP.getMaxAllocHeap() < 20000) { lastError = "low memory"; return; }
  String out;
  if (router::call("clients", "{}", out, 5000) != 200) { lastError = router::lastError; return; }
  JsonDocument filter;
  filter["c"][0]["m"] = true; filter["c"][0]["i"] = true; filter["c"][0]["evidence"] = true; filter["c"][0]["s"] = true;
  JsonDocument d;
  if (deserializeJson(d, out, DeserializationOption::Filter(filter))) { lastError = "bad router reply"; return; }
  out = String();
  bool here = false;
  for (JsonObject c : d["c"].as<JsonArray>()) {
    String m = c["m"] | "", ip = c["i"] | "", ev = c["evidence"] | "";
    if (!phoneMac.length() && phoneIp.length() && ip == phoneIp) {   // learn which device is the phone
      phoneMac = m; prefs.putString("pr_mac", phoneMac);
      logEvent("Wi-Fi presence: this phone is " + m);
    }
    if (phoneMac.length() && m == phoneMac && (ev == "associated" || ev == "driver")) {
      here = true; lastSignal = c["s"] | 0;
    }
  }
  lastError = phoneMac.length() ? "" : "phone not identified yet (open Afterglow at home)";
  if (!phoneMac.length()) return;
  if (here) lastSeen = millis();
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
  if (lastError.length()) o["error"] = lastError;
}

static void forget() { phoneMac = ""; prefs.remove("pr_mac"); state = -1; }

}  // namespace presence
