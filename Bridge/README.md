# Keystone Bridge (Apple Home)

ESP32 firmware that puts your Tuya lights in Apple Home and runs the TV automations, with no HomePod, Apple TV, cloud or phone involved.

In Home you get:

- **Lights** from Afterglow: on, brightness, white temperature, colour, plus a **Lights Follow TV** switch.
- **Sony TV** tile (from Afterglow's TV settings): power, inputs, volume, and the Control Center remote (Bravia REST + IRCC; needs IP control with a pre-shared key).
- **Air purifier** from Exhale (Settings › Apple Home bridge): purifier tile with speed and auto/manual, PM2.5 air quality sensor, filter life, child lock, display switch. With Keep display off on in Exhale, the bridge turns the display back off whenever it comes on by itself.
- **IR remotes** from Redshift (Settings › Apple Home bridge): power as a switch, other buttons as one-tap buttons. IR can't report back, so the switch shows what was last sent.
- **Vizio sound bar** from Subwave.
- **Govee thermometer** (H5102 and similar) over Bluetooth, like a Govee gateway: temperature, humidity, battery. On first boot it picks the strongest Govee sensor it hears within 30 s; `@G` on the serial console picks again.
- **Vicohome camera** from Nightjar (Settings › Apple Home bridge): a Motion sensor, a Person sensor and the battery, from Vicohome's cloud every ~20 s, so expect 10 to 30 s of lag. Optional rule the bridge runs itself (no home hub needed): a person on camera turns chosen lights on, and they go off after a few quiet minutes. It can also push **ntfy alerts** (the ntfy iOS app shows the snapshot in the notification; tap opens Nightjar) when the camera sees a person, optionally checked by Claude first (flags someone right at the lens, touching or covering the camera, or at the food).

Firmware updates go over Wi-Fi from Afterglow › Settings › Apple Home bridge › Firmware, after the first USB flash.

## What you need

- An ESP32 (WROOM-32) dev board with USB, like the ideaspark one with the built-in OLED, on a USB charger. CI builds only plain ESP32 firmware; S3/C3 builds can be re-enabled in .github/workflows/bridge.yml
- A computer with Chrome or Edge, once, for flashing
- 2.4 GHz Wi-Fi, same network as the lights

## 1. Flash

Easiest: on a **computer** (Chrome or Edge on Windows, Mac, Linux or ChromeOS; phones can't do USB flashing) open **https://soum91.github.io/keystone/**, plug the board in, click **Connect and install**, pick the port, tick Erase on the first install. It picks the right firmware for your chip.

No port in the list:
- Swap the cable. Charge-only micro-USB cables are the number one cause.
- Boards with a CH340 USB chip (ideaspark and most cheap ESP32s) need the WCH driver on Windows ([CH341SER.EXE](https://www.wch-ic.com/downloads/CH341SER_EXE.html)); macOS mostly has it built in, otherwise [WCH's Mac driver](https://www.wch-ic.com/downloads/CH34XSER_MAC_ZIP.html).
- Stuck on "Connecting": hold BOOT, tap EN/RST, release BOOT, retry.

By hand: files are on [Releases](https://github.com/soum91/keystone/releases/tag/firmware-latest). `-full.bin` at `0x0` for a first install, `-app.bin` at `0x10000` to update without losing Wi-Fi and the Home pairing, using https://espressif.github.io/esptool-js/.

Boards with a built-in 0.96" OLED (like the ideaspark ESP32) show setup steps, the bridge's IP and live status on the screen.

## 2. Wi-Fi

Join the open network **Keystone-Setup** (the setup page pops up), or use the web installer's **Connect to Wi-Fi** over USB. Pick your 2.4 GHz Wi-Fi; the Apple Home code is `466-37-726` unless you set one.

### Recover Wi-Fi without a computer (firmware 1.11.15+)

With the bridge powered and running, hold **BOOT** (GPIO0, right of USB on the ideaspark ESP32) for five seconds, until the OLED says **Release BOOT**, then release. Do not press EN or hold BOOT while applying power. A short press still wakes the OLED; releasing before five seconds cancels recovery. The gesture is ignored during firmware updates and on an already unconfigured boot.

The bridge clears only stored Wi-Fi credentials using HomeSpan's Wi-Fi-only reset and restarts into the open **Keystone-Setup** hotspot. Join it on the iPhone, open http://192.168.4.1 if the portal does not appear, and select the new 2.4 GHz network/password. Leave the optional Apple Home code blank. HomeKit identity, companion-app pairings, device settings, and automations are retained. The old BOOT gesture that cleared companion-app pairings is removed; individual pairing resets remain in Keystone.

For the one-time upgrade from older offline firmware, restore the old SSID/password temporarily to allow OTA, or send uppercase `X` via USB serial at 115200 and reconnect before updating. Do not erase flash.

### Recover local devices (firmware 1.11.16+)

Use **Recover local device connections** in Keystone to refresh keys, verify addresses via a local handshake, and merge only verified devices. Offline accessories are retained. The purifier is repaired separately and is not removed if verification fails. The bridge starts a short discovery window on association/address change. Matter-only devices and Sony/Vizio discovery are not covered. Bridge acknowledgment is not proof of downstream control.

## 3. Pair with Afterglow

Afterglow › Settings › Apple Home bridge. It finds the bridge on the network, pairs, and sends your lights (local keys and IPs stay on your Wi-Fi). Run **Find lights on Wi-Fi** first; only lights with a Wi-Fi address can be bridged. Whenever lights, scenes or automations change, the app resends on its own next time you open it.

## 4. Add to Home

Home app › + › Add Accessory › More options › **Keystone Bridge** › Add Anyway › setup code.

## Scene automations

In Equinox or Afterglow, long-press a scene to configure an additional trigger. Keystone executes
fixed-time, sunset, civil-dusk ("last light"), room-temperature, outdoor-temperature, and cloudy-weather
triggers even while the iPhone app is closed. Each scene can require a time window, a cloud-cover
threshold, and one additional temperature condition. Location arrival/departure triggers remain on
the iPhone, where Core Location detects crossing a selected geofence.

- Solar and outdoor conditions use the Home coordinate saved in the app. Weather is provided by
  [Open-Meteo](https://open-meteo.com/) and refreshed approximately every 15 minutes; if the data is
  stale, weather-dependent conditions do not run. Last light means civil dusk (solar center 6° below
  the horizon).
- Room-temperature rules use the fresh Govee bridge sensor when available, otherwise the AC reading.
  Temperature thresholds are in Celsius, with a small re-arm hysteresis and a 30-minute cooldown.
- Dimmable Tuya lights can fade over 10 seconds to 30 minutes. Keystone handles bridge schedules and
  app handoffs independently of the phone; manual light control cancels an active ramp.
- Time and weather rules require a paired Keystone with the latest firmware and network access.
  Only lights configured for local control can be run by the bridge. Background geofences require
  Always Location permission; iOS controls when a location event is delivered.

The solar schedule uses the UTC offset last sent by an app. Reopen Afterglow or Equinox after a daylight
saving time change to synchronize the offset.

Smart switches between cool and heat right away when the set temperature is changed and the room is at least
1°C on the other side of it, and by itself once the room has been past the band for 5 minutes (at least 10
minutes after the previous switch). A switch counts only once the AC reports the new mode; until then it is
sent again. The decisions are in `KeystoneBridge/SmartCore.h`, tested by `tests/smart_core_test.cpp`.

When Smart is turned on or the AC powers on with Smart enabled, Keystone also starts Turbo once if the room is
at least 1°C away from the set temperature in the direction it is running, ConnectLife reports Turbo support and
Sleep is off. Turbo makes the AC move its own set temperature (16°C in cool); Smart ignores that number, turns
Turbo off half a band past its own set temperature (at most 3°C) and puts the set temperature back. Turbo never runs
longer than 60 minutes under Smart. A reported 30°C or more in heat is never taken as a set temperature.
This applies only to Equinox's Smart mode. The AC's native Auto mode never starts the boost,
and leaving Smart does not force the next mode's fan speed.

## TV automations

Set in Afterglow › Settings › TV & automations, run on the bridge:

- **TV off**: a scene (default all off), optionally only between two times, after a fixed delay or one it learns. Learning: when you switch a rule light off yourself within 20 min of the TV going off, that gap is recorded (last 9 kept); the delay is the median, 60 s until there are two. If you turn a light back on within 3 min of the bridge switching it off, it records that it should have waited longer. Turning the TV back on cancels the countdown.
- **TV on**: optional scene.
- **Late-night sweep**: all off at a set time unless the TV is on.

TV state comes from the Bravia REST API every 4 s; two "standby" answers (or three timeouts) in a row count as off.

## Sound bar (Subwave)

Since firmware 1.1 the bridge also switches a Vizio sound bar with the TV, set up from the [Subwave](https://github.com/soum91/subwave) app (Follow the TV). Subwave pairs on its own token, so it doesn't touch Afterglow's pairing.

- **TV off**: sound bar off after a delay you set (default 5 s), optionally only between two times. Turning the TV back on before then cancels it.
- **TV on**: optional, sound bar on.
- Over Wi-Fi it uses SmartCast's discrete power off/on (`/key_command/`, codeset 11), so it's safe even if the bar already followed the TV over HDMI-CEC. If the bar doesn't answer on Wi-Fi it's in deep standby, which counts as off.
- Over IR (through the Tuya blaster) the remote only has a power toggle, so a TV rule only presses it when Wi-Fi says the bar is in the wrong state, or, for bars not on Wi-Fi, when you turn on "Use IR power toggle" (only if the bar does not follow the TV by itself).
- In Home you get a **Sound Bar** switch and a **Sound Bar Follows TV** switch. Both appear after Subwave sends its first config (the bridge restarts once).
- If Afterglow has no TV set, the bridge uses the TV address from Subwave.

## Serial console (115200)

- `@i` lights, TV, learned delay, sound bar, recent events
- `@R` forget the paired phone (to pair a different one)
- `@G` forget the Govee thermometer and pick again
- `@B` forget the phone paired from Subwave
- `?` HomeSpan commands (Wi-Fi reset, unpair, factory reset)

## Notes

- Many bulbs accept only one local connection. The bridge never holds one open (connect, send, close), and polls each light every 15 s, so the app and Smart Life still work.
- Adding or removing lights restarts the bridge (about 20 s) so Home sees the change. Accessory IDs come from the Tuya device ID, so rooms you assigned in Home stick.

## Govee iOS sensor feeds (Keystone is the only bridge firmware)

Equinox and DewPoint are iPhone apps, not extra ESP32 firmware. Both can forward
**actual Govee Bluetooth observations** to Keystone over the trusted local Wi-Fi
using UDP port `8092`. Equinox is the **preferred** feed because it also uses the
sensor for the AC's Smart temperature control. DewPoint remains a backup and
keeps its own history/widgets. Keystone still manages the ESP32 firmware, pairing,
devices and Apple Home.

Source priority:
1. **Equinox** (`EQG2`) while its latest packet is fresh (up to 90 seconds).
2. **DewPoint** (`DPG2`) if Equinox has stopped supplying new readings.
3. **Keystone local NimBLE** when no iOS feed is fresh; the existing memory safety
   checks remain active. Smart AC control can still use the AC's sensor if its
   configured Govee measurement is unavailable.

Both feed packets carry `type,name,tempC,humidity,battery,ageMs,sequence`,
with the exact original advertised Govee name, not an iOS device UUID.
Keystone refuses a different sensor when one is already pinned for HomeKit.
The Keystone iOS Room card displays which source supplied the last valid reading:
Equinox, DewPoint, or Keystone Bluetooth. The `/api/info` Govee diagnostics also
expose source, packet counts, rejected packets and deferred secondary packets.

Equinox must already be paired with Keystone and its Govee linked to the AC;
it uses that existing bridge host instead of adding another setup flow.
DewPoint continues to discover Keystone over Bonjour or use its saved address.

**iOS does not guarantee continuous BLE advertisement delivery while suspended.**
The feed only runs when iOS supplies fresh observations; the ESP32 must remain
independent for unattended Apple Home and AC control. This change does not
create a persistent Bluetooth connection or any DewPoint firmware.

The UDP feed is restricted to Keystone's subnet but has no cryptographic
authentication. Use a trusted LAN only; **never forward UDP 8092 to the internet**.
A new/unpinned sensor may cause a single settings-preserving restart to register
its HomeKit accessory, but existing HomeKit identities and settings are retained.

## HomeKit bridge-wide "No Response" recovery

Keystone is one ESP32 bridge; only the Keystone iOS app manages its firmware.
HomeSpan 2.1.8 reports HS_CONNECTED when the bridge has one or more secure
HomeKit client sessions, or HS_PAIRED when it has Wi-Fi and a Home pairing but
no active secure sessions. HomeKit accessories can all show "No Response"
when this state persists. A HomePod/router outage may also cause that state.

Firmware 1.11.8 exposes homekit.status, homekit.statusSeconds,
homekit.connected, homekit.recoveries, homekit.lastRecovery,
homekit.wifiDrops, and homekit.wifiReconnects in /api/info, which the
Keystone iOS app displays under Bridge > Apple Home connection.

The Wi-Fi radio disables modem sleep after association for more responsive
local TCP/mDNS. If the bridge has had stable Wi-Fi for at least 3 minutes
but HomeSpan reports HS_PAIRED for at least 10 minutes (and bridge uptime
exceeds 15 minutes), Keystone attempts **one** settings-preserving restart
per prolonged outage, rather than restarting endlessly when a HomePod is off.
After 5 minutes in HS_CONNECTED, recovery is armed again for a new outage.

This does not erase NVS, Wi-Fi credentials, HomeKit pairings or device IDs.
If the issue recurs, inspect Bridge > Health, Bridge > Network, and
Bridge > Apple Home connection for the actual reason. Also check whether
Keystone itself reaches the ESP32 when Apple Home cannot.

## Remote OTA via Keystone's encrypted relay (firmware 1.11.9+)

Keystone iOS remains the only app managing ESP32 firmware. Existing local
OTA is unchanged. Install this capability ONCE through home Wi-Fi; thereafter,
updates can be initiated from anywhere using the existing AES-256-GCM MQTT relay.

- Keystone iOS checks the GitHub firmware release and sends a small authenticated
  POST /api/ota/remote request with the approved build number. Only the paired
  Keystone device token can authorize the action; it cannot specify an
  arbitrary firmware URL, payload, or rollback version.
- The ESP32 acknowledges the request, stores the target build in NVS and
  restarts once into update mode. The update boot uses minimal network
  workloads and fetches the fixed build.txt URL from GitHub Pages over
  certificate-validated HTTPS. It requires an exact build number match.
- It downloads KeystoneBridge-esp32-app.bin from a fixed HTTPS URL and
  requires a matching SHA-256 checksum sidecar published by GitHub Actions.
  Missing or mismatched checksums fail the update; no unverified firmware is
  installed. The inactive OTA app partition is used, leaving NVS, Wi-Fi,
  HomeKit pairing, device pairing and Tuya settings intact.
- If there is insufficient internal RAM for TLS, the update is refused rather
  than risking a partial flash. At most two update-boot attempts are permitted.
- The ESP32 reports remoteOta.state, targetBuild, installedBuild, attempt and
  error through the existing /api/info endpoint; Keystone iOS displays status
  under Bridge > Firmware. A queued acknowledgment is not evidence the
  firmware installed; verify the new build after the bridge reconnects.
- Remote OTA requires the bridge to be powered on, connected to home Wi-Fi,
  and reachable through its MQTT relay when the command is sent. It cannot
  revive a frozen or offline ESP32. No port forwarding or second ESP32 needed.
- Remote flash installation is not hardware-verified until tested on a board.

The existing direct multipart /api/update LAN upload remains blocked over the
relay. Remote OTA uses a separate restricted command and HTTPS pull instead.
