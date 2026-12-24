// Remote access without port forwarding: the bridge keeps an MQTT connection to a public broker and
// answers requests that apps publish there. Every message is AES-256-GCM encrypted with a key that only
// the bridge and paired apps have (handed out over the LAN), so the broker sees only noise, and a stale
// or replayed request is refused. A request is replayed against the bridge's own web API, so all the
// usual tokens and checks apply unchanged.
#pragma once
#include <PubSubClient.h>
#include <mbedtls/gcm.h>
#include <mbedtls/base64.h>

namespace relay {

// Two free public brokers. The bridge uses one at a time and moves to the other after two failed
// connects or a dropped connection; Keystone asks through both at once, so it finds the bridge on either.
static const char *BROKERS[] = {"broker.emqx.io", "broker.hivemq.com"};
static const char *BROKER_NAMES[] = {"EMQX", "HiveMQ"};
static const int BROKER_PORT = 1883;
static const char *BROKER_WSS = "wss://broker.emqx.io:8084/mqtt";   // what older Keystone builds use
static int bi = 0;            // which broker
static int fails = 0;         // connect failures on it in a row
static bool wasUp = false;    // to notice a dropped connection


static WiFiClient net;
static PubSubClient mq(net);
static void nextBroker() {
  bi ^= 1; fails = 0;
  mq.setServer(BROKERS[bi], BROKER_PORT);
}
static bool on = true;
static String id;            // 16 hex, random per bridge
static uint8_t key[32];
static String keyHex;
static String tReq, tRes;
static SemaphoreHandle_t qlock;
static std::vector<String> inbox;
static std::vector<String> seen;   // recent request ids, against replays
static volatile bool connected = false;
static uint32_t lastTry = 0;
static String lastError;
static uint32_t served = 0;
static uint32_t heard = 0, badKey = 0, stale = 0, tooBig = 0;   // diagnostics for Keystone
static uint32_t lastReplyBytes = 0, lastReplyMs = 0;            // the last answer: size, and time from heard to sent
// Empirically this ESP32 can have just 29 KB free after HomeSpan. The previous
// 20 KB MQTT connection threshold allowed TLS/JSON/MQTT buffers to drive the
// heap to 4 KB during relay startup. Protect HomeKit's Wi-Fi and main worker
// rather than exhausting the heap for remote access.
static constexpr uint32_t RELAY_CONNECT_MIN_FREE = 64u * 1024u;
static uint32_t pausedSince = 0;   // when the connect-time memory pause began
static constexpr uint32_t RELAY_CONNECT_MIN_BLOCK = 36u * 1024u;
static constexpr uint32_t RELAY_ACTIVE_MIN_FREE = 40u * 1024u;
static constexpr uint32_t RELAY_ACTIVE_MIN_BLOCK = 22u * 1024u;
static uint32_t pausedLowMemory = 0;
static bool memoryPaused = false;
static uint32_t memoryFreeAtPause = 0, memoryBlockAtPause = 0;
static uint32_t lastActiveHeapCheck = 0;

static String hex(const uint8_t *b, size_t n) {
  String s;
  char t[3];
  for (size_t i = 0; i < n; i++) { snprintf(t, 3, "%02x", b[i]); s += t; }
  return s;
}

static void unhex(const String &h, uint8_t *out, size_t n) {
  for (size_t i = 0; i < n && 2 * i + 1 < h.length(); i++) out[i] = strtol(h.substring(2 * i, 2 * i + 2).c_str(), nullptr, 16);
}

static void makeIdentity() {
  uint8_t r[8];
  esp_fill_random(r, 8);
  id = hex(r, 8);
  esp_fill_random(key, 32);
  keyHex = hex(key, 32);
  prefs.putString("rl_id", id);
  prefs.putString("rl_key", keyHex);
}

static void topics() {
  tReq = "keystone/" + id + "/req";
  tRes = "keystone/" + id + "/res";
}

// base64(iv12 | ciphertext | tag16)
static String seal(const String &plain) {
  uint8_t iv[12];
  esp_fill_random(iv, 12);
  std::vector<uint8_t> buf(12 + plain.length() + 16);
  memcpy(buf.data(), iv, 12);
  mbedtls_gcm_context g;
  mbedtls_gcm_init(&g);
  mbedtls_gcm_setkey(&g, MBEDTLS_CIPHER_ID_AES, key, 256);
  mbedtls_gcm_crypt_and_tag(&g, MBEDTLS_GCM_ENCRYPT, plain.length(), iv, 12, nullptr, 0,
                            (const uint8_t *)plain.c_str(), buf.data() + 12, 16, buf.data() + 12 + plain.length());
  mbedtls_gcm_free(&g);
  size_t olen = 0;
  mbedtls_base64_encode(nullptr, 0, &olen, buf.data(), buf.size());
  std::vector<uint8_t> b64(olen + 1);
  mbedtls_base64_encode(b64.data(), b64.size(), &olen, buf.data(), buf.size());
  return String((const char *)b64.data()).substring(0, olen);
}

static bool open(const String &b64, String &plain) {
  size_t n = 0;
  mbedtls_base64_decode(nullptr, 0, &n, (const uint8_t *)b64.c_str(), b64.length());
  if (n < 29 || n > 12000) return false;
  std::vector<uint8_t> raw(n);
  if (mbedtls_base64_decode(raw.data(), n, &n, (const uint8_t *)b64.c_str(), b64.length())) return false;
  size_t clen = n - 28;
  std::vector<uint8_t> out(clen + 1, 0);
  mbedtls_gcm_context g;
  mbedtls_gcm_init(&g);
  mbedtls_gcm_setkey(&g, MBEDTLS_CIPHER_ID_AES, key, 256);
  int r = mbedtls_gcm_auth_decrypt(&g, clen, raw.data(), 12, nullptr, 0, raw.data() + 12 + clen, 16, raw.data() + 12, out.data());
  mbedtls_gcm_free(&g);
  if (r) return false;
  plain = String((const char *)out.data());
  return true;
}

static void onMessage(char *, byte *payload, unsigned int len) {
  // PubSubClient callbacks share the HomeKit heap. Never accumulate six
  // 4-KB encrypted messages (24 KB plus allocations) while the worker is busy.
  if (len > 4000 || ESP.getFreeHeap() < RELAY_ACTIVE_MIN_FREE + len + 8192u) {
    ++tooBig;
    return;
  }
  String s;
  if (!s.reserve(len)) { ++tooBig; return; }
  for (unsigned int i = 0; i < len; i++) s += (char)payload[i];
  xSemaphoreTake(qlock, portMAX_DELAY);
  if (inbox.size() < 2) inbox.push_back(s);
  else ++tooBig;
  xSemaphoreGive(qlock);
}

// Replays one request against the local web API.
static void handle(const String &sealed) {
  String plain;
  uint32_t t0 = millis();
  heard++;
  if (!open(sealed, plain)) { badKey++; lastError = "a request with the wrong key (phone has an old key?)"; return; }
  JsonDocument d;
  if (deserializeJson(d, plain)) return;
  String rid = d["i"] | "";
  long ts = d["t"] | 0L;
  long now = (long)time(nullptr);
  if (!rid.length() || (now > 1700000000 && labs(now - ts) > 300)) { stale++; lastError = "a request with the wrong time"; return; }
  for (auto &x : seen) if (x == rid) return;                                 // replay
  seen.push_back(rid);
  if (seen.size() > 40) seen.erase(seen.begin());

  String method = d["m"] | "GET", path = d["p"] | "/api/info", body = d["b"] | "";
  JsonDocument r;
  r["i"] = rid;
  if (!path.startsWith("/api/") || path.startsWith("/api/update")) {
    r["c"] = 403; r["b"] = "{\"error\":\"not over the relay\"}";
  } else if (path.startsWith("/api/info") || path.startsWith("/api/control") || path.startsWith("/api/display") ||
             path.startsWith("/api/admin") || path.startsWith("/api/identify") || path.startsWith("/api/ks/lights") ||
             path.startsWith("/api/tuya/seen") || path == "/api/ota/remote") {
    // Answered in place (no loopback through the web server, which could fail or be busy). Settings work
    // here too, so a change still lands when the phone's direct Wi-Fi request times out and falls back.
    relayTask = xTaskGetCurrentTaskHandle(); relayFlag = true; relayCode = 500; relayOut = "{\"error\":\"no answer\"}";
    relayTok = d["h"]["X-Device-Token"] | ""; relayBody = body; relayMethod = method;
    if (path.startsWith("/api/info")) handleInfo();
    else if (path.startsWith("/api/control")) control::handle();
    else if (path.startsWith("/api/display")) screen::handleDisplay();
    else if (path.startsWith("/api/admin")) screen::handleAdmin();
    else if (path.startsWith("/api/identify")) screen::handleIdentify();
    else if (path.startsWith("/api/ks/lights")) handleKsLights();
    else if (path == "/api/ota/remote") remoteota::handle();
    else handleTuyaSeen();
    relayFlag = false;
    r["c"] = relayCode; r["b"] = relayOut;
    relayOut = ""; relayBody = "";
  } else {
    // Everything else would have to loop back through the web server, which runs on this same task
    // (worker), so it could never answer. Refuse straight away instead of hanging for 9 s.
    r["c"] = 403; r["b"] = "{\"error\":\"only status and controls work away from home\"}";
  }
  String out;
  serializeJson(r, out);
  String sealedOut = seal(out);
  size_t need = sealedOut.length() + tRes.length() + 16;
  bool grew = need > mq.getBufferSize() && mq.setBufferSize(need + 64);   // a big status: grow just for this reply
  lastReplyBytes = sealedOut.length();
  if (mq.publish(tRes.c_str(), sealedOut.c_str())) { served++; lastReplyMs = millis() - t0; if (lastError.startsWith("a reply")) lastError = ""; }
  else { tooBig++; lastError = "a reply too big to send (" + String(sealedOut.length()) + " bytes)"; }
  if (grew) mq.setBufferSize(5120);
}

// One pass, called from the worker (no task of its own: saves 10 KB of stack). The AC and camera calls run
// on the same task and drop the relay through relayLetGo when they need its memory. The broker keeps a
// persistent session (fixed client id, clean session off, QoS 1), so a request sent while the relay is
// reconnecting waits at the broker and arrives a moment later instead of being lost.
static void letGo() {
  wasUp = false;   // stepping aside on purpose is not the broker's fault
  if (mq.connected()) mq.disconnect();
  net.stop();
  if (relayHolding) { mq.setBufferSize(16); relayHolding = false; }   // hand the 5 KB buffer back
  connected = false;
}

static void poll() {
  if (!on || otaActive || safeMode || setupOnly || acNetBusy || (enGovee && govee::inHome && govee::radioOn) ||
      WiFi.status() != WL_CONNECTED || millis() < 20000UL) {
    letGo();
    if (acNetBusy || (enGovee && govee::inHome && govee::radioOn)) lastTry = 0;   // reconnect after memory-intensive work
    return;
  }
  if (!mq.connected()) {
    connected = false;
    if (wasUp) { wasUp = false; lastError = String(BROKER_NAMES[bi]) + " dropped the connection (state " + String(mq.state()) + ")"; nextBroker(); }
    // No expensive heap walk on the hot (40 ms) worker loop.
    if (lastTry && millis() - lastTry < 15000UL) return;
    lastTry = millis();
    const uint32_t freeNow = ESP.getFreeHeap();
    const uint32_t blockNow = ESP.getMaxAllocHeap();
    if (freeNow < RELAY_CONNECT_MIN_FREE || blockNow < RELAY_CONNECT_MIN_BLOCK) {
      // This is an intentional safety pause, not an MQTT authentication fault.
      // Retain relay identity and keys; reconnect as soon as real headroom returns.
      if (!memoryPaused) { ++pausedLowMemory; pausedSince = millis(); }
      memoryPaused = true;
      // Memory this fragmented rarely comes back on its own. After 20 minutes paused, restart once
      // (never within 6 hours of the last start, so a bridge that boots short of memory can't loop).
      if (pausedSince && millis() - pausedSince > 20UL * 60UL * 1000UL && millis() > 6UL * 3600UL * 1000UL) {
        logEvent("Relay paused 20 min for memory, restarting to free it");
        screen::pendingAction = 1;
      }
      memoryFreeAtPause = freeNow;
      memoryBlockAtPause = blockNow;
      lastError = "paused: low bridge memory; local control and Apple Home protected";
      letGo();
      return;
    }
    memoryPaused = false;
    pausedSince = 0;
    String cid = "ks-" + id;   // fixed, so the broker keeps this bridge's session and queued requests
    if (!relayHolding) {
      if (!mq.setBufferSize(5120)) {
        lastError = "paused: MQTT buffer allocation failed"; ++pausedLowMemory;
        memoryPaused = true;
        return;
      }
      relayHolding = true;
    }
    if (mq.connect(cid.c_str(), nullptr, nullptr, nullptr, 0, false, nullptr, false)) {
      // Account for socket/buffer allocations made during connect. Do not
      // subscribe or process remote requests with the ESP32 near OOM.
      if (ESP.getFreeHeap() < RELAY_ACTIVE_MIN_FREE ||
          ESP.getMaxAllocHeap() < RELAY_ACTIVE_MIN_BLOCK) {
        ++pausedLowMemory;
        memoryPaused = true;
        memoryFreeAtPause = ESP.getFreeHeap();
        memoryBlockAtPause = ESP.getMaxAllocHeap();
        lastError = "paused: insufficient heap after relay connected";
        letGo();
        return;
      }
      connected = true; wasUp = true; fails = 0; memoryPaused = false;
      if (!mq.subscribe(tReq.c_str(), 1)) {
        lastError = "couldn't subscribe to its channel";
        letGo();  // release the MQTT buffer instead of retaining it on failure
      } else lastError = "";
    } else {
      lastError = String(BROKER_NAMES[bi]) + ": broker state " + String(mq.state());
      letGo();    // a failed broker attempt must not pin 5 KB of heap
      if (++fails >= 2) nextBroker();
    }
    return;
  }
  // Cheap O(1) check on every pass, with the costly fragmentation check only
  // every 5 seconds. Do not decrypt JSON or allocate replies under pressure.
  const uint32_t activeFree = ESP.getFreeHeap();
  if (activeFree < RELAY_ACTIVE_MIN_FREE ||
      (!lastActiveHeapCheck || millis() - lastActiveHeapCheck >= 5000UL) &&
       ESP.getMaxAllocHeap() < RELAY_ACTIVE_MIN_BLOCK) {
    lastActiveHeapCheck = millis();
    if (!memoryPaused) ++pausedLowMemory;
    memoryPaused = true;
    memoryFreeAtPause = activeFree;
    memoryBlockAtPause = ESP.getMaxAllocHeap();
    lastError = "paused: low heap during relay session";
    letGo();
    lastTry = millis();
    return;
  }
  if (!lastActiveHeapCheck || millis() - lastActiveHeapCheck >= 5000UL) lastActiveHeapCheck = millis();
  mq.loop();
  String job;
  xSemaphoreTake(qlock, portMAX_DELAY);
  if (!inbox.empty()) { job = inbox.front(); inbox.erase(inbox.begin()); }
  xSemaphoreGive(qlock);
  if (job.length()) {
    // Parsing/decrypting the request and encrypting the response require
    // additional transient allocations beyond the MQTT buffer itself.
    if (ESP.getFreeHeap() < RELAY_ACTIVE_MIN_FREE + 8192u) {
      if (!memoryPaused) ++pausedLowMemory;
      memoryPaused = true;
      memoryFreeAtPause = ESP.getFreeHeap();
      memoryBlockAtPause = ESP.getMaxAllocHeap();
      lastError = "paused: insufficient memory to decrypt/answer relay request";
      letGo();
      lastTry = millis();
      return;
    }
    handle(job);
  }
}

static void begin() {
  qlock = xSemaphoreCreateMutex();
  on = prefs.getBool("rl_on", true);
  id = prefs.getString("rl_id", "");
  keyHex = prefs.getString("rl_key", "");
  if (id.length() != 16 || keyHex.length() != 64) makeIdentity();
  else unhex(keyHex, key, 32);
  topics();
  mq.setServer(BROKERS[bi], BROKER_PORT);
  mq.setCallback(onMessage);
  mq.setBufferSize(16);   // the real buffer is taken when connecting
  relayLetGo = [] { letGo(); lastTry = 0; };
  mq.setKeepAlive(45);
  mq.setSocketTimeout(4);
}

// GET: the relay details for a paired app (only over the LAN, it's the key). POST {"on":bool} / {"rotate":true}.
static void handleApi() {
  bool ok = screen::adminOK() || (barToken.length() && server.header("X-Subwave-Token") == barToken);
  String t = server.header("X-Device-Token");
  for (const char *app : {"exhale", "redshift", "equinox"}) if (!ok && devTokenOK(app, t)) ok = true;
  if (!ok) {
    server.send(401, "application/json", "{\"error\":\"unauthorized\"}");
    return;
  }
  // Never hand the key out through the relay itself.
  if (server.client().remoteIP() == WiFi.localIP()) { server.send(403, "application/json", "{\"error\":\"LAN only\"}"); return; }
  if (server.method() == HTTP_POST) {
    JsonDocument d;
    deserializeJson(d, server.arg("plain"));
    if (!d["on"].isNull()) { on = d["on"]; prefs.putBool("rl_on", on); }
    if (d["rotate"] | false) { makeIdentity(); topics(); if (mq.connected()) mq.disconnect(); lastTry = 0; }
  }
  JsonDocument r;
  r["on"] = on; r["connected"] = (bool)connected;
  r["broker"] = BROKER_WSS; r["id"] = id; r["key"] = keyHex;
  String out;
  serializeJson(r, out);
  server.send(200, "application/json", out);
}

static void info(JsonDocument &d) {
  JsonObject o = d["remote"].to<JsonObject>();
  o["on"] = on;
  o["connected"] = (bool)connected;
  o["served"] = served;
  o["heard"] = heard; o["badKey"] = badKey; o["stale"] = stale; o["tooBig"] = tooBig;
  o["replyBytes"] = lastReplyBytes; o["replyMs"] = lastReplyMs;
  o["broker"] = BROKER_NAMES[bi];
  o["memoryPaused"] = memoryPaused;
  o["lowMemoryPauses"] = pausedLowMemory;
  if (memoryPaused) {
    o["pausedFree"] = memoryFreeAtPause;
    o["pausedBlock"] = memoryBlockAtPause;
  }
  o["id"] = id;   // not secret (the key is): lets a phone notice the bridge was reset and fetch the new key
  if (lastError.length()) o["error"] = lastError;
}

}  // namespace relay
