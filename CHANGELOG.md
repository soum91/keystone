# Changelog

## [firmware-build-209] - 2027-01-02

## Verified changes since firmware-build-208

- Bridge 1.11.30: stop taking Turbo's own 30 to 32 C for Smart's set temperature, which kept Turbo heating far past it ([`64a2e943`](https://github.com/soum91/keystone/commit/64a2e9432e7a5ae419576aa05f8c82ff82f3be92); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/SmartCore.h`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-208...firmware-build-209)

## [firmware-build-208] - 2027-01-01

## Verified changes since firmware-build-207

- Bridge 1.11.29: accept a mode and set temperature sent to the AC together by Equinox, instead of putting the old set temperature back ([`f59abe07`](https://github.com/soum91/keystone/commit/f59abe078113aa7cbc845e5be81932bba5a7e25e); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/SmartCore.h`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-207...firmware-build-208)

## [firmware-build-207] - 2027-01-01

## Verified changes since firmware-build-206

- Bridge 1.11.28: Smart keeps a changed set temperature until the AC reports the matching mode, resending cool/heat every 75 s instead of trying once ([`6af9ace1`](https://github.com/soum91/keystone/commit/6af9ace110aa5767d187a1e81e295475c64c85ed); `.github/workflows/bridge.yml`, `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/Automation.h`, and 4 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-206...firmware-build-207)

## [firmware-build-206] - 2026-12-29

## Verified changes since firmware-build-205

- Bridge 1.11.27: room trigger polls the router's cheap per-device 'station' lookup every 10 s instead of the full client list every 8 s, which was blocking the bridge; falls back to the client list every 30 s on older router plugins ([`e1f9cbcc`](https://github.com/soum91/keystone/commit/e1f9cbcc42f4466999ca341cf11738fe4c269092); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Presence.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-205...firmware-build-206)

## [firmware-build-205] - 2026-12-29

## Verified changes since firmware-build-204

- Bridge 1.11.26: room-level Wi-Fi trigger from phone signal strength, and 'only when dark' condition from the real sun position ([`49638e53`](https://github.com/soum91/keystone/commit/49638e53f318175c27278cf7e4a97d417d58588f); `Bridge/KeystoneBridge/Automation.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Presence.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-204...firmware-build-205)

## [firmware-build-204] - 2026-12-29

## Verified changes since firmware-build-203

- Bridge 1.11.25: Wi-Fi presence trigger (arrive/leave scenes from the router's client list) ([`b7dcf4f7`](https://github.com/soum91/keystone/commit/b7dcf4f79c9a1ca0ee27e6fae9ed19a8bc4b0cd8); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Presence.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-203...firmware-build-204)

## [firmware-build-203] - 2026-12-27

## Verified changes since firmware-build-202

- Bridge 1.11.25: report when Smart Auto last ran and what it decided ([`c5d67052`](https://github.com/soum91/keystone/commit/c5d67052b00c8cda33732500a3a02dae10c6e060); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-202...firmware-build-203)

## [firmware-build-202] - 2026-12-25

## Verified changes since firmware-build-201

- Bridge 1.11.24: answer requests between device steps so one dead device can't starve Wi-Fi and relay ([`27b51544`](https://github.com/soum91/keystone/commit/27b515444d2398bfb26ebffa686b1d571ff62a4c); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-201...firmware-build-202)

## [build-130] - 2026-12-25

## Verified changes since build-129

- Bridge 1.11.24: answer requests between device steps so one dead device can't starve Wi-Fi and relay ([`27b51544`](https://github.com/soum91/keystone/commit/27b515444d2398bfb26ebffa686b1d571ff62a4c); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 1 more)
- Bridge 1.11.23: Smart Auto follows outside set-temp changes instead of fighting them ([`82d26585`](https://github.com/soum91/keystone/commit/82d265852eae5673ce26e3080812e50595a498e8); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Bridge 1.11.22: Restart Bridge switch in Apple Home; auto-restart after 20 min of relay memory pause ([`4af67a6c`](https://github.com/soum91/keystone/commit/4af67a6cfb52ba65b09c00069292d02954cc7401); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Bridge/KeystoneBridge/Screen.h`)
- Bridge 1.11.21: log every Apple Home / Siri light command in Activity ([`3b282a1c`](https://github.com/soum91/keystone/commit/3b282a1cac72d158ad394d04127fbd1fc20d6a7c); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-129...build-130)

## [firmware-build-201] - 2026-12-25

## Verified changes since firmware-build-200

- Bridge 1.11.23: Smart Auto follows outside set-temp changes instead of fighting them ([`82d26585`](https://github.com/soum91/keystone/commit/82d265852eae5673ce26e3080812e50595a498e8); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-200...firmware-build-201)

## [firmware-build-200] - 2026-12-24

## Verified changes since firmware-build-199

- Bridge 1.11.22: Restart Bridge switch in Apple Home; auto-restart after 20 min of relay memory pause ([`4af67a6c`](https://github.com/soum91/keystone/commit/4af67a6cfb52ba65b09c00069292d02954cc7401); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Bridge/KeystoneBridge/Screen.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-199...firmware-build-200)

## [firmware-build-199] - 2026-12-13

## Verified changes since firmware-build-198

- Bridge 1.11.21: log every Apple Home / Siri light command in Activity ([`3b282a1c`](https://github.com/soum91/keystone/commit/3b282a1cac72d158ad394d04127fbd1fc20d6a7c); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Fix build: brightness parameter ([`cef200d9`](https://github.com/soum91/keystone/commit/cef200d9ff93a408fcc1eabe0126b388c42af73b); `Keystone/App/Intents.swift`)
- Keystone: Siri and Shortcuts control the lights through the bridge ([`43c681e3`](https://github.com/soum91/keystone/commit/43c681e3d44df3e13667a93b90367aa4fd0ba56c); `Keystone/App/Intents.swift`, `Keystone/App/Store.swift`)
- Surge: rebuild only when Surge changes, and label rebuilds honestly ([`b57e4f6b`](https://github.com/soum91/keystone/commit/b57e4f6bd4f9a3204c4ad601c949869161c3fb40); `.github/workflows/socket-app.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-198...firmware-build-199)

## [build-129] - 2026-12-13

## Verified changes since build-127

- Fix build: brightness parameter ([`cef200d9`](https://github.com/soum91/keystone/commit/cef200d9ff93a408fcc1eabe0126b388c42af73b); `Keystone/App/Intents.swift`)
- Keystone: Siri and Shortcuts control the lights through the bridge ([`43c681e3`](https://github.com/soum91/keystone/commit/43c681e3d44df3e13667a93b90367aa4fd0ba56c); `Keystone/App/Intents.swift`, `Keystone/App/Store.swift`)
- Surge: rebuild only when Surge changes, and label rebuilds honestly ([`b57e4f6b`](https://github.com/soum91/keystone/commit/b57e4f6bd4f9a3204c4ad601c949869161c3fb40); `.github/workflows/socket-app.yml`)
- Bridge 1.11.20: recover the purifier after a Wi-Fi/router change ([`8adb7654`](https://github.com/soum91/keystone/commit/8adb765402fabf9090aa671476464d706d93f36e); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Align bridge Smart Turbo with directional 3°C overshoot and cold-start demand ([`8d8c345f`](https://github.com/soum91/keystone/commit/8d8c345f8ec8aca7ccc689fc05fdbb3c36631817); `Bridge/KeystoneBridge/AC.h`)
- Protect Keystone bridge from relay-induced low-heap crashes (firmware 1.11.19) ([`5a3d16d3`](https://github.com/soum91/keystone/commit/5a3d16d3abfcbc8bda4bc2c781924205d037dc25); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/Camera.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, and 1 more)
- Keystone firmware 1.11.18: verify native HomePod LightBulb command outcomes ([`17925841`](https://github.com/soum91/keystone/commit/17925841dfc57625aa6b0b25a6f425181641d489); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-127...build-129)

## [socket-build-14] - 2026-12-11

## Verified changes since socket-build-13

- Bridge 1.11.20: recover the purifier after a Wi-Fi/router change ([`8adb7654`](https://github.com/soum91/keystone/commit/8adb765402fabf9090aa671476464d706d93f36e); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Align bridge Smart Turbo with directional 3°C overshoot and cold-start demand ([`8d8c345f`](https://github.com/soum91/keystone/commit/8d8c345f8ec8aca7ccc689fc05fdbb3c36631817); `Bridge/KeystoneBridge/AC.h`)
- Protect Keystone bridge from relay-induced low-heap crashes (firmware 1.11.19) ([`5a3d16d3`](https://github.com/soum91/keystone/commit/5a3d16d3abfcbc8bda4bc2c781924205d037dc25); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/Camera.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, and 1 more)
- Keystone firmware 1.11.18: verify native HomePod LightBulb command outcomes ([`17925841`](https://github.com/soum91/keystone/commit/17925841dfc57625aa6b0b25a6f425181641d489); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Prioritize explicit LAN controls on Home tiles and put Tuya cloud behind manual backup menu ([`dba7cf7b`](https://github.com/soum91/keystone/commit/dba7cf7b06396f379700c3507d6672c70fa8e497); `Keystone/Views/DashboardView.swift`)
- Add authenticated Tuya local-first power controls with state confirmation and no implicit cloud fallback ([`a4aec964`](https://github.com/soum91/keystone/commit/a4aec964b1acbb1b66840581913664d2ba0464df); `Keystone/Tuya/HomeDevices.swift`)
- Accept STATUS replies to Tuya 3.3 LAN queries instead of incorrectly timing out ([`d744cfbc`](https://github.com/soum91/keystone/commit/d744cfbca453a0bdbd4a736771f62e46c91879ad); `Keystone/Tuya/TuyaLocal.swift`)
- Keep Tuya cloud backup tiles visible even if bridge has stale local online status ([`08f94cba`](https://github.com/soum91/keystone/commit/08f94cba57f9d4a09cc5297aab696ebf483fae3f); `Keystone/Views/DashboardView.swift`)
- Preserve fresh Tuya DHCP discovery and LAN failure counters across repeated Afterglow syncs (1.11.17) ([`9cad108d`](https://github.com/soum91/keystone/commit/9cad108d085b62fb21a4dba646dee5a31fe9b6c7); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Use tuple-safe mapping for cloud switch channel identifiers in Keystone Home ([`473c6577`](https://github.com/soum91/keystone/commit/473c6577980e3c9d25d0c0d97f6478a10aca9472); `Keystone/Views/DashboardView.swift`)
- Add actual Tuya cloud light, outlet, and wall switch controls to customizable Keystone Home dashboard ([`b2fe8db9`](https://github.com/soum91/keystone/commit/b2fe8db91ecf3553ee3551067aa064445551fd39); `Keystone/Views/DashboardView.swift`)
- Add configurable Tuya cloud device Home card and preserve existing layout order ([`f75185e5`](https://github.com/soum91/keystone/commit/f75185e59bd4dfaaad8dd81b1843170bd7a25dc7); `Keystone/Views/HomeEditor.swift`)
- Refresh rotated Tuya local keys from device details and maintain separate cloud status for Home controls ([`47be8ad8`](https://github.com/soum91/keystone/commit/47be8ad84250df6d1a240374f5c8fccccfb11d5b); `Keystone/Tuya/HomeDevices.swift`)
- Make individual accessory updates independent and distinguish bridge response from cloud control ([`60d40381`](https://github.com/soum91/keystone/commit/60d403814c4a6f3d74f4a650821ed390f314a16a); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)
- Repair verified Tuya configurations independently and rediscover after Wi-Fi changes (1.11.16) ([`a0b97522`](https://github.com/soum91/keystone/commit/a0b97522d266dd6a497845f93e0bd6b437cfd3e1); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaDiscover.h`, `Bridge/README.md`, and 2 more)
- Retain OLED Wi-Fi join and wrong-password feedback during physical recovery ([`832af815`](https://github.com/soum91/keystone/commit/832af8157fed21ca1c1478fbd212245c29306100); `Bridge/KeystoneBridge/Screen.h`)
- Add physical BOOT hold-and-release Wi-Fi recovery without clearing pairings (firmware 1.11.15) ([`4be6fd69`](https://github.com/soum91/keystone/commit/4be6fd692484ef0fefa68eea0c0f7c6799867939); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Screen.h`, `Bridge/README.md`, and 1 more)
- Prevent late OTA transfer callbacks from overwriting verified reboot and retry state ([`b4d8451e`](https://github.com/soum91/keystone/commit/b4d8451e4eb8fe8a51a40ca09fe45cb58f64794d); `Keystone/App/Store.swift`)
- Read retained OTA binary after download delegate callback completes ([`2dfee548`](https://github.com/soum91/keystone/commit/2dfee548bc5fd8019b39a03ddffa523165342d0d); `Keystone/App/Store.swift`)
- Retain OTA download file before URLSession download delegate returns ([`97eb836e`](https://github.com/soum91/keystone/commit/97eb836ed72b765ae498df6bd9e55a5b575f158e); `Keystone/App/FirmwareProgress.swift`)
- Show live overall OTA progress, download and upload bars in Keystone Bridge firmware section ([`8b1f4445`](https://github.com/soum91/keystone/commit/8b1f444556b57dba2a8f24d8d905644adf52d674); `Keystone/Views/BridgeView.swift`)
- Add overall OTA progress bars for real transfer bytes and explicitly indeterminate remote updates ([`7522e039`](https://github.com/soum91/keystone/commit/7522e039cd8cdc680aa5484525bece0fa39fe7ab); `Keystone/Views/FirmwareProgressView.swift`)
- Report true download/upload bytes and milestone-weighted OTA progress using URLSession delegates ([`859084fd`](https://github.com/soum91/keystone/commit/859084fd4b3c6c72c64a4dd8c943d23cd85ad61c); `Keystone/App/Store.swift`)
- Publish overall OTA milestone progress and show indeterminate status for remote updates ([`948146a1`](https://github.com/soum91/keystone/commit/948146a1b29aa13c53b6cdb4e1d968f8d746d320); `Keystone/App/Store.swift`)
- Model milestone-weighted overall OTA progress with real URLSession download/upload byte observers ([`19c6ae32`](https://github.com/soum91/keystone/commit/19c6ae32a6e45c6adaea3474e8be9d5d1a7b0b57); `Keystone/App/FirmwareProgress.swift`)
- Expose selected wall switches as native HomeKit lights and verify bridge service type ([`9b2b17a7`](https://github.com/soum91/keystone/commit/9b2b17a75bc4a5aa9421d335d0d61811dbd48ad2); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`, and 1 more)
- Fix AppIntent widget builder by placing Overview configuration in its timeline entry ([`7077bcfb`](https://github.com/soum91/keystone/commit/7077bcfb7f27921e81eb8937c2b84ce4a8619e3a); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Refresh AC, strip and overview widget timelines on actual device changes with rate limits ([`935c317c`](https://github.com/soum91/keystone/commit/935c317c26915f0c776f4cbeb4e417e8c3399c12); `Keystone/App/Store.swift`)
- Document integrated AC, strip and configurable Keystone widgets and safety constraints ([`08abe680`](https://github.com/soum91/keystone/commit/08abe68029728320f029dd1cdec7fcd609c8b547); `README.md`)
- Expose AC Climate, Power Strip and configurable Overview in Keystone widget gallery ([`8b7d86d3`](https://github.com/soum91/keystone/commit/8b7d86d307833b14a99904ac4cded4dfab9c4bf5); `KeystoneWidget/KeystoneWidget.swift`)
- Add Climate, Power Strip and configurable Overview widgets with verified device-state presentation ([`a8ff35be`](https://github.com/soum91/keystone/commit/a8ff35bef8cbf9f2ae9d107e411b1f0616a8fceb); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Add authenticated App Intents for verified AC and local power-strip widget controls ([`b8d2f10f`](https://github.com/soum91/keystone/commit/b8d2f10ff866d5b211d9564e6e89e378b73b0c2a); `KeystoneWidget/KeystoneControls.swift`)
- Document Bridge Health widget freshness, sizes and diagnostics ([`8c5c4894`](https://github.com/soum91/keystone/commit/8c5c4894ca1516fbb855266a0a1e9947ee83f0e4); `README.md`)
- Open Bridge diagnostics when tapping the health widget ([`b1841b06`](https://github.com/soum91/keystone/commit/b1841b06808aeed3b1bd423b1d75576017542c88); `Keystone/App/KeystoneApp.swift`)
- Refresh Bridge Health widget when connectivity changes and at measured intervals ([`a2c72760`](https://github.com/soum91/keystone/commit/a2c727603f90d602a8fc5aef70d5d157dbc13dd0); `Keystone/App/Store.swift`)
- Register Bridge Health alongside existing Room widget ([`5fd9a945`](https://github.com/soum91/keystone/commit/5fd9a9450338e0510dcfce8039b3b5a7dc451cd8); `KeystoneWidget/KeystoneWidget.swift`)
- Add Bridge Health WidgetKit views with verified status, RAM, HomeKit, relay and Govee diagnostics ([`2556831e`](https://github.com/soum91/keystone/commit/2556831efd5cec3e12a0e67466fca48c7d63bfb5); `KeystoneWidget/BridgeHealthWidget.swift`)
- Rebind Keystone HTTP API on Wi-Fi recovery or DHCP changes without disturbing HomeKit ([`f4c0b63b`](https://github.com/soum91/keystone/commit/f4c0b63bf83658d2264b55f0f7f8a629e2fb52e9); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Show one-tap authenticated Wi-Fi recovery when HomeKit works but Keystone times out ([`c321b73f`](https://github.com/soum91/keystone/commit/c321b73fb46a2a4fdbd3e9c0e1dea0a3c0d06787); `Keystone/Views/DashboardView.swift`)
- Offer manual authenticated Wi-Fi bridge rediscovery without re-pairing ([`52a395b9`](https://github.com/soum91/keystone/commit/52a395b9c911461651893025ac2545e7f6228225); `Keystone/App/Store.swift`)
- Automatically find changed Keystone DHCP IP by Bonjour and verify existing paired token ([`8e4f9958`](https://github.com/soum91/keystone/commit/8e4f995803f15e8f0ca798533723f1fb23215f09); `Keystone/App/Store.swift`)
- Ignore empty MQTT responses and discard stale WebSocket data on reconnect ([`9b764edd`](https://github.com/soum91/keystone/commit/9b764edd83c0cbb74f048fc258116951dc2a58c4); `Shared/Relay.swift`)
- Honor Afterglow lighting type when merging duplicate Keystone smart switch ([`b25f9fb0`](https://github.com/soum91/keystone/commit/b25f9fb0220ec78f0615ba4e6f14680231b478d0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-13...socket-build-14)

## [firmware-build-198] - 2026-12-11

## Verified changes since firmware-build-197

- Bridge 1.11.20: recover the purifier after a Wi-Fi/router change ([`8adb7654`](https://github.com/soum91/keystone/commit/8adb765402fabf9090aa671476464d706d93f36e); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-197...firmware-build-198)

## [firmware-build-197] - 2026-12-06

## Verified changes since firmware-build-196

- Align bridge Smart Turbo with directional 3°C overshoot and cold-start demand ([`8d8c345f`](https://github.com/soum91/keystone/commit/8d8c345f8ec8aca7ccc689fc05fdbb3c36631817); `Bridge/KeystoneBridge/AC.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-196...firmware-build-197)

## [firmware-build-196] - 2026-12-06

## Verified changes since firmware-build-195

- Protect Keystone bridge from relay-induced low-heap crashes (firmware 1.11.19) ([`5a3d16d3`](https://github.com/soum91/keystone/commit/5a3d16d3abfcbc8bda4bc2c781924205d037dc25); `Bridge/KeystoneBridge/AC.h`, `Bridge/KeystoneBridge/Camera.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-195...firmware-build-196)

## [Unreleased] - 2026-12-06 — ESP32 memory-pressure crash stabilization (1.11.19)

- Stop starting the public MQTT relay on an ESP32 with only 20 KB free: require 64 KB total free and a 36 KB contiguous block before connecting, and disconnect if an active relay session consumes the memory reserve.
- Report `remote.memoryPaused`, `remote.lowMemoryPauses`, and the free heap / largest block recorded when remote relay work is deferred; leave encrypted relay identity and pairing credentials untouched.
- Bound the remote request queue to two encrypted messages with a free-heap reservation, prevent large decrypt/JSON reply allocations under memory pressure, and promptly free the MQTT buffer after failed subscriptions/connections.
- Defer AC and camera HTTPS requests when total heap is insufficient for a TLS handshake. Their existing HomeKit accessory identities, saved device settings, and local functionality remain unchanged.
- Preserve all HomeSpan accessory IDs, Apple Home pairings, NVS data, Wi-Fi configuration, and local bridge API. Remote access may intentionally be unavailable on a low-RAM configuration; it can reconnect when sufficient memory is available.
- Root-cause evidence: the 2026-12-06 bridge diagnostics recorded 29 KB free heap, 20 KB largest free block, a 4 KB boot low-water mark, and the previous crash in the relay worker 20 seconds after boot.

## [firmware-build-195] - 2026-12-03

## Verified changes since firmware-build-194

- Keystone firmware 1.11.18: verify native HomePod LightBulb command outcomes ([`17925841`](https://github.com/soum91/keystone/commit/17925841dfc57625aa6b0b25a6f425181641d489); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Prioritize explicit LAN controls on Home tiles and put Tuya cloud behind manual backup menu ([`dba7cf7b`](https://github.com/soum91/keystone/commit/dba7cf7b06396f379700c3507d6672c70fa8e497); `Keystone/Views/DashboardView.swift`)
- Add authenticated Tuya local-first power controls with state confirmation and no implicit cloud fallback ([`a4aec964`](https://github.com/soum91/keystone/commit/a4aec964b1acbb1b66840581913664d2ba0464df); `Keystone/Tuya/HomeDevices.swift`)
- Accept STATUS replies to Tuya 3.3 LAN queries instead of incorrectly timing out ([`d744cfbc`](https://github.com/soum91/keystone/commit/d744cfbca453a0bdbd4a736771f62e46c91879ad); `Keystone/Tuya/TuyaLocal.swift`)
- Keep Tuya cloud backup tiles visible even if bridge has stale local online status ([`08f94cba`](https://github.com/soum91/keystone/commit/08f94cba57f9d4a09cc5297aab696ebf483fae3f); `Keystone/Views/DashboardView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-194...firmware-build-195)

## [build-127] - 2026-11-29

## Verified changes since build-124

- Prioritize explicit LAN controls on Home tiles and put Tuya cloud behind manual backup menu ([`dba7cf7b`](https://github.com/soum91/keystone/commit/dba7cf7b06396f379700c3507d6672c70fa8e497); `Keystone/Views/DashboardView.swift`)
- Add authenticated Tuya local-first power controls with state confirmation and no implicit cloud fallback ([`a4aec964`](https://github.com/soum91/keystone/commit/a4aec964b1acbb1b66840581913664d2ba0464df); `Keystone/Tuya/HomeDevices.swift`)
- Accept STATUS replies to Tuya 3.3 LAN queries instead of incorrectly timing out ([`d744cfbc`](https://github.com/soum91/keystone/commit/d744cfbca453a0bdbd4a736771f62e46c91879ad); `Keystone/Tuya/TuyaLocal.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-124...build-127)

## [firmware-build-194] - 2026-11-29

## Verified changes since firmware-build-193

- Preserve fresh Tuya DHCP discovery and LAN failure counters across repeated Afterglow syncs (1.11.17) ([`9cad108d`](https://github.com/soum91/keystone/commit/9cad108d085b62fb21a4dba646dee5a31fe9b6c7); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Use tuple-safe mapping for cloud switch channel identifiers in Keystone Home ([`473c6577`](https://github.com/soum91/keystone/commit/473c6577980e3c9d25d0c0d97f6478a10aca9472); `Keystone/Views/DashboardView.swift`)
- Add actual Tuya cloud light, outlet, and wall switch controls to customizable Keystone Home dashboard ([`b2fe8db9`](https://github.com/soum91/keystone/commit/b2fe8db91ecf3553ee3551067aa064445551fd39); `Keystone/Views/DashboardView.swift`)
- Add configurable Tuya cloud device Home card and preserve existing layout order ([`f75185e5`](https://github.com/soum91/keystone/commit/f75185e59bd4dfaaad8dd81b1843170bd7a25dc7); `Keystone/Views/HomeEditor.swift`)
- Refresh rotated Tuya local keys from device details and maintain separate cloud status for Home controls ([`47be8ad8`](https://github.com/soum91/keystone/commit/47be8ad84250df6d1a240374f5c8fccccfb11d5b); `Keystone/Tuya/HomeDevices.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-193...firmware-build-194)

## [build-124] - 2026-11-29

## Verified changes since build-123

- Keep Tuya cloud backup tiles visible even if bridge has stale local online status ([`08f94cba`](https://github.com/soum91/keystone/commit/08f94cba57f9d4a09cc5297aab696ebf483fae3f); `Keystone/Views/DashboardView.swift`)
- Preserve fresh Tuya DHCP discovery and LAN failure counters across repeated Afterglow syncs (1.11.17) ([`9cad108d`](https://github.com/soum91/keystone/commit/9cad108d085b62fb21a4dba646dee5a31fe9b6c7); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-123...build-124)

## [build-123] - 2026-11-29

## Verified changes since build-119

- Use tuple-safe mapping for cloud switch channel identifiers in Keystone Home ([`473c6577`](https://github.com/soum91/keystone/commit/473c6577980e3c9d25d0c0d97f6478a10aca9472); `Keystone/Views/DashboardView.swift`)
- Add actual Tuya cloud light, outlet, and wall switch controls to customizable Keystone Home dashboard ([`b2fe8db9`](https://github.com/soum91/keystone/commit/b2fe8db91ecf3553ee3551067aa064445551fd39); `Keystone/Views/DashboardView.swift`)
- Add configurable Tuya cloud device Home card and preserve existing layout order ([`f75185e5`](https://github.com/soum91/keystone/commit/f75185e59bd4dfaaad8dd81b1843170bd7a25dc7); `Keystone/Views/HomeEditor.swift`)
- Refresh rotated Tuya local keys from device details and maintain separate cloud status for Home controls ([`47be8ad8`](https://github.com/soum91/keystone/commit/47be8ad84250df6d1a240374f5c8fccccfb11d5b); `Keystone/Tuya/HomeDevices.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-119...build-123)

## [firmware-build-193] - 2026-11-29

## Verified changes since firmware-build-191

- Make individual accessory updates independent and distinguish bridge response from cloud control ([`60d40381`](https://github.com/soum91/keystone/commit/60d403814c4a6f3d74f4a650821ed390f314a16a); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)
- Repair verified Tuya configurations independently and rediscover after Wi-Fi changes (1.11.16) ([`a0b97522`](https://github.com/soum91/keystone/commit/a0b97522d266dd6a497845f93e0bd6b437cfd3e1); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaDiscover.h`, `Bridge/README.md`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-191...firmware-build-193)

## [build-119] - 2026-11-29

## Verified changes since build-117

- Make individual accessory updates independent and distinguish bridge response from cloud control ([`60d40381`](https://github.com/soum91/keystone/commit/60d403814c4a6f3d74f4a650821ed390f314a16a); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)
- Repair verified Tuya configurations independently and rediscover after Wi-Fi changes (1.11.16) ([`a0b97522`](https://github.com/soum91/keystone/commit/a0b97522d266dd6a497845f93e0bd6b437cfd3e1); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaDiscover.h`, `Bridge/README.md`, and 2 more)
- Retain OLED Wi-Fi join and wrong-password feedback during physical recovery ([`832af815`](https://github.com/soum91/keystone/commit/832af8157fed21ca1c1478fbd212245c29306100); `Bridge/KeystoneBridge/Screen.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-117...build-119)

## [firmware-build-191] - 2026-11-29

## Verified changes since firmware-build-189

- Retain OLED Wi-Fi join and wrong-password feedback during physical recovery ([`832af815`](https://github.com/soum91/keystone/commit/832af8157fed21ca1c1478fbd212245c29306100); `Bridge/KeystoneBridge/Screen.h`)
- Add physical BOOT hold-and-release Wi-Fi recovery without clearing pairings (firmware 1.11.15) ([`4be6fd69`](https://github.com/soum91/keystone/commit/4be6fd692484ef0fefa68eea0c0f7c6799867939); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Screen.h`, `Bridge/README.md`, and 1 more)
- Prevent late OTA transfer callbacks from overwriting verified reboot and retry state ([`b4d8451e`](https://github.com/soum91/keystone/commit/b4d8451e4eb8fe8a51a40ca09fe45cb58f64794d); `Keystone/App/Store.swift`)
- Read retained OTA binary after download delegate callback completes ([`2dfee548`](https://github.com/soum91/keystone/commit/2dfee548bc5fd8019b39a03ddffa523165342d0d); `Keystone/App/Store.swift`)
- Retain OTA download file before URLSession download delegate returns ([`97eb836e`](https://github.com/soum91/keystone/commit/97eb836ed72b765ae498df6bd9e55a5b575f158e); `Keystone/App/FirmwareProgress.swift`)
- Show live overall OTA progress, download and upload bars in Keystone Bridge firmware section ([`8b1f4445`](https://github.com/soum91/keystone/commit/8b1f444556b57dba2a8f24d8d905644adf52d674); `Keystone/Views/BridgeView.swift`)
- Add overall OTA progress bars for real transfer bytes and explicitly indeterminate remote updates ([`7522e039`](https://github.com/soum91/keystone/commit/7522e039cd8cdc680aa5484525bece0fa39fe7ab); `Keystone/Views/FirmwareProgressView.swift`)
- Report true download/upload bytes and milestone-weighted OTA progress using URLSession delegates ([`859084fd`](https://github.com/soum91/keystone/commit/859084fd4b3c6c72c64a4dd8c943d23cd85ad61c); `Keystone/App/Store.swift`)
- Publish overall OTA milestone progress and show indeterminate status for remote updates ([`948146a1`](https://github.com/soum91/keystone/commit/948146a1b29aa13c53b6cdb4e1d968f8d746d320); `Keystone/App/Store.swift`)
- Model milestone-weighted overall OTA progress with real URLSession download/upload byte observers ([`19c6ae32`](https://github.com/soum91/keystone/commit/19c6ae32a6e45c6adaea3474e8be9d5d1a7b0b57); `Keystone/App/FirmwareProgress.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-189...firmware-build-191)

## [build-117] - 2026-11-29

## Verified changes since build-116

- Add physical BOOT hold-and-release Wi-Fi recovery without clearing pairings (firmware 1.11.15) ([`4be6fd69`](https://github.com/soum91/keystone/commit/4be6fd692484ef0fefa68eea0c0f7c6799867939); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Screen.h`, `Bridge/README.md`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-116...build-117)

## [build-116] - 2026-11-27

## Verified changes since build-108

- Prevent late OTA transfer callbacks from overwriting verified reboot and retry state ([`b4d8451e`](https://github.com/soum91/keystone/commit/b4d8451e4eb8fe8a51a40ca09fe45cb58f64794d); `Keystone/App/Store.swift`)
- Read retained OTA binary after download delegate callback completes ([`2dfee548`](https://github.com/soum91/keystone/commit/2dfee548bc5fd8019b39a03ddffa523165342d0d); `Keystone/App/Store.swift`)
- Retain OTA download file before URLSession download delegate returns ([`97eb836e`](https://github.com/soum91/keystone/commit/97eb836ed72b765ae498df6bd9e55a5b575f158e); `Keystone/App/FirmwareProgress.swift`)
- Show live overall OTA progress, download and upload bars in Keystone Bridge firmware section ([`8b1f4445`](https://github.com/soum91/keystone/commit/8b1f444556b57dba2a8f24d8d905644adf52d674); `Keystone/Views/BridgeView.swift`)
- Add overall OTA progress bars for real transfer bytes and explicitly indeterminate remote updates ([`7522e039`](https://github.com/soum91/keystone/commit/7522e039cd8cdc680aa5484525bece0fa39fe7ab); `Keystone/Views/FirmwareProgressView.swift`)
- Report true download/upload bytes and milestone-weighted OTA progress using URLSession delegates ([`859084fd`](https://github.com/soum91/keystone/commit/859084fd4b3c6c72c64a4dd8c943d23cd85ad61c); `Keystone/App/Store.swift`)
- Publish overall OTA milestone progress and show indeterminate status for remote updates ([`948146a1`](https://github.com/soum91/keystone/commit/948146a1b29aa13c53b6cdb4e1d968f8d746d320); `Keystone/App/Store.swift`)
- Model milestone-weighted overall OTA progress with real URLSession download/upload byte observers ([`19c6ae32`](https://github.com/soum91/keystone/commit/19c6ae32a6e45c6adaea3474e8be9d5d1a7b0b57); `Keystone/App/FirmwareProgress.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-108...build-116)

## [firmware-build-189] - 2026-11-27

## Verified changes since firmware-build-188

- Expose selected wall switches as native HomeKit lights and verify bridge service type ([`9b2b17a7`](https://github.com/soum91/keystone/commit/9b2b17a75bc4a5aa9421d335d0d61811dbd48ad2); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`, and 1 more)
- Fix AppIntent widget builder by placing Overview configuration in its timeline entry ([`7077bcfb`](https://github.com/soum91/keystone/commit/7077bcfb7f27921e81eb8937c2b84ce4a8619e3a); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Refresh AC, strip and overview widget timelines on actual device changes with rate limits ([`935c317c`](https://github.com/soum91/keystone/commit/935c317c26915f0c776f4cbeb4e417e8c3399c12); `Keystone/App/Store.swift`)
- Document integrated AC, strip and configurable Keystone widgets and safety constraints ([`08abe680`](https://github.com/soum91/keystone/commit/08abe68029728320f029dd1cdec7fcd609c8b547); `README.md`)
- Expose AC Climate, Power Strip and configurable Overview in Keystone widget gallery ([`8b7d86d3`](https://github.com/soum91/keystone/commit/8b7d86d307833b14a99904ac4cded4dfab9c4bf5); `KeystoneWidget/KeystoneWidget.swift`)
- Add Climate, Power Strip and configurable Overview widgets with verified device-state presentation ([`a8ff35be`](https://github.com/soum91/keystone/commit/a8ff35bef8cbf9f2ae9d107e411b1f0616a8fceb); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Add authenticated App Intents for verified AC and local power-strip widget controls ([`b8d2f10f`](https://github.com/soum91/keystone/commit/b8d2f10ff866d5b211d9564e6e89e378b73b0c2a); `KeystoneWidget/KeystoneControls.swift`)
- Document Bridge Health widget freshness, sizes and diagnostics ([`8c5c4894`](https://github.com/soum91/keystone/commit/8c5c4894ca1516fbb855266a0a1e9947ee83f0e4); `README.md`)
- Open Bridge diagnostics when tapping the health widget ([`b1841b06`](https://github.com/soum91/keystone/commit/b1841b06808aeed3b1bd423b1d75576017542c88); `Keystone/App/KeystoneApp.swift`)
- Refresh Bridge Health widget when connectivity changes and at measured intervals ([`a2c72760`](https://github.com/soum91/keystone/commit/a2c727603f90d602a8fc5aef70d5d157dbc13dd0); `Keystone/App/Store.swift`)
- Register Bridge Health alongside existing Room widget ([`5fd9a945`](https://github.com/soum91/keystone/commit/5fd9a9450338e0510dcfce8039b3b5a7dc451cd8); `KeystoneWidget/KeystoneWidget.swift`)
- Add Bridge Health WidgetKit views with verified status, RAM, HomeKit, relay and Govee diagnostics ([`2556831e`](https://github.com/soum91/keystone/commit/2556831efd5cec3e12a0e67466fca48c7d63bfb5); `KeystoneWidget/BridgeHealthWidget.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-188...firmware-build-189)

## [build-108] - 2026-11-27

## Verified changes since build-102

- Expose selected wall switches as native HomeKit lights and verify bridge service type ([`9b2b17a7`](https://github.com/soum91/keystone/commit/9b2b17a75bc4a5aa9421d335d0d61811dbd48ad2); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`, and 1 more)
- Fix AppIntent widget builder by placing Overview configuration in its timeline entry ([`7077bcfb`](https://github.com/soum91/keystone/commit/7077bcfb7f27921e81eb8937c2b84ce4a8619e3a); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Refresh AC, strip and overview widget timelines on actual device changes with rate limits ([`935c317c`](https://github.com/soum91/keystone/commit/935c317c26915f0c776f4cbeb4e417e8c3399c12); `Keystone/App/Store.swift`)
- Document integrated AC, strip and configurable Keystone widgets and safety constraints ([`08abe680`](https://github.com/soum91/keystone/commit/08abe68029728320f029dd1cdec7fcd609c8b547); `README.md`)
- Expose AC Climate, Power Strip and configurable Overview in Keystone widget gallery ([`8b7d86d3`](https://github.com/soum91/keystone/commit/8b7d86d307833b14a99904ac4cded4dfab9c4bf5); `KeystoneWidget/KeystoneWidget.swift`)
- Add Climate, Power Strip and configurable Overview widgets with verified device-state presentation ([`a8ff35be`](https://github.com/soum91/keystone/commit/a8ff35bef8cbf9f2ae9d107e411b1f0616a8fceb); `KeystoneWidget/KeystoneExtraWidgets.swift`)
- Add authenticated App Intents for verified AC and local power-strip widget controls ([`b8d2f10f`](https://github.com/soum91/keystone/commit/b8d2f10ff866d5b211d9564e6e89e378b73b0c2a); `KeystoneWidget/KeystoneControls.swift`)
- Document Bridge Health widget freshness, sizes and diagnostics ([`8c5c4894`](https://github.com/soum91/keystone/commit/8c5c4894ca1516fbb855266a0a1e9947ee83f0e4); `README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-102...build-108)

## [build-102] - 2026-11-27

## Verified changes since build-98

- Open Bridge diagnostics when tapping the health widget ([`b1841b06`](https://github.com/soum91/keystone/commit/b1841b06808aeed3b1bd423b1d75576017542c88); `Keystone/App/KeystoneApp.swift`)
- Refresh Bridge Health widget when connectivity changes and at measured intervals ([`a2c72760`](https://github.com/soum91/keystone/commit/a2c727603f90d602a8fc5aef70d5d157dbc13dd0); `Keystone/App/Store.swift`)
- Register Bridge Health alongside existing Room widget ([`5fd9a945`](https://github.com/soum91/keystone/commit/5fd9a9450338e0510dcfce8039b3b5a7dc451cd8); `KeystoneWidget/KeystoneWidget.swift`)
- Add Bridge Health WidgetKit views with verified status, RAM, HomeKit, relay and Govee diagnostics ([`2556831e`](https://github.com/soum91/keystone/commit/2556831efd5cec3e12a0e67466fca48c7d63bfb5); `KeystoneWidget/BridgeHealthWidget.swift`)
- Rebind Keystone HTTP API on Wi-Fi recovery or DHCP changes without disturbing HomeKit ([`f4c0b63b`](https://github.com/soum91/keystone/commit/f4c0b63bf83658d2264b55f0f7f8a629e2fb52e9); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-98...build-102)

## [firmware-build-188] - 2026-11-25

## Verified changes since firmware-build-186

- Rebind Keystone HTTP API on Wi-Fi recovery or DHCP changes without disturbing HomeKit ([`f4c0b63b`](https://github.com/soum91/keystone/commit/f4c0b63bf83658d2264b55f0f7f8a629e2fb52e9); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Show one-tap authenticated Wi-Fi recovery when HomeKit works but Keystone times out ([`c321b73f`](https://github.com/soum91/keystone/commit/c321b73fb46a2a4fdbd3e9c0e1dea0a3c0d06787); `Keystone/Views/DashboardView.swift`)
- Offer manual authenticated Wi-Fi bridge rediscovery without re-pairing ([`52a395b9`](https://github.com/soum91/keystone/commit/52a395b9c911461651893025ac2545e7f6228225); `Keystone/App/Store.swift`)
- Automatically find changed Keystone DHCP IP by Bonjour and verify existing paired token ([`8e4f9958`](https://github.com/soum91/keystone/commit/8e4f995803f15e8f0ca798533723f1fb23215f09); `Keystone/App/Store.swift`)
- Ignore empty MQTT responses and discard stale WebSocket data on reconnect ([`9b764edd`](https://github.com/soum91/keystone/commit/9b764edd83c0cbb74f048fc258116951dc2a58c4); `Shared/Relay.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-186...firmware-build-188)

## [build-98] - 2026-11-25

## Verified changes since build-93

- Show one-tap authenticated Wi-Fi recovery when HomeKit works but Keystone times out ([`c321b73f`](https://github.com/soum91/keystone/commit/c321b73fb46a2a4fdbd3e9c0e1dea0a3c0d06787); `Keystone/Views/DashboardView.swift`)
- Offer manual authenticated Wi-Fi bridge rediscovery without re-pairing ([`52a395b9`](https://github.com/soum91/keystone/commit/52a395b9c911461651893025ac2545e7f6228225); `Keystone/App/Store.swift`)
- Automatically find changed Keystone DHCP IP by Bonjour and verify existing paired token ([`8e4f9958`](https://github.com/soum91/keystone/commit/8e4f995803f15e8f0ca798533723f1fb23215f09); `Keystone/App/Store.swift`)
- Ignore empty MQTT responses and discard stale WebSocket data on reconnect ([`9b764edd`](https://github.com/soum91/keystone/commit/9b764edd83c0cbb74f048fc258116951dc2a58c4); `Shared/Relay.swift`)
- Honor Afterglow lighting type when merging duplicate Keystone smart switch ([`b25f9fb0`](https://github.com/soum91/keystone/commit/b25f9fb0220ec78f0615ba4e6f14680231b478d0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Register surge:// app link for Afterglow native Home integration panel ([`67b6b961`](https://github.com/soum91/keystone/commit/67b6b96165ac80bb42df2542ee78d3f756b0ca76); `SocketApp/project.yml`)
- Prevent stale Surge releases overwriting FlareStore and verify published source ([`dbea04af`](https://github.com/soum91/keystone/commit/dbea04af05f201bc7b30e0ee37ff76566031f0bd); `.github/scripts/update-socket-source.py`, `.github/workflows/socket-app.yml`)
- Preserve unknown Tuya outlet statuses and show bridge-side LAN diagnostics in Surge ([`15ce3a6e`](https://github.com/soum91/keystone/commit/15ce3a6eed7223f1b1c7a6ed297ad83a2237ff92); `SocketApp/Sources/SocketApp.swift`, `SocketApp/Sources/SurgeCloudStore.swift`)
- Add Surge Tuya Smart cloud fallback, real outlet codes and Keystone DHCP rediscovery ([`3c05588e`](https://github.com/soum91/keystone/commit/3c05588e188e5ba01fcf803d1dc2421d22d5ddf1); `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, `SocketApp/Sources/SocketApp.swift`, and 3 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-93...build-98)

## [firmware-build-186] - 2026-11-25

## Verified changes since firmware-build-185

- Honor Afterglow lighting type when merging duplicate Keystone smart switch ([`b25f9fb0`](https://github.com/soum91/keystone/commit/b25f9fb0220ec78f0615ba4e6f14680231b478d0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Register surge:// app link for Afterglow native Home integration panel ([`67b6b961`](https://github.com/soum91/keystone/commit/67b6b96165ac80bb42df2542ee78d3f756b0ca76); `SocketApp/project.yml`)
- Prevent stale Surge releases overwriting FlareStore and verify published source ([`dbea04af`](https://github.com/soum91/keystone/commit/dbea04af05f201bc7b30e0ee37ff76566031f0bd); `.github/scripts/update-socket-source.py`, `.github/workflows/socket-app.yml`)
- Preserve unknown Tuya outlet statuses and show bridge-side LAN diagnostics in Surge ([`15ce3a6e`](https://github.com/soum91/keystone/commit/15ce3a6eed7223f1b1c7a6ed297ad83a2237ff92); `SocketApp/Sources/SocketApp.swift`, `SocketApp/Sources/SurgeCloudStore.swift`)
- Add Surge Tuya Smart cloud fallback, real outlet codes and Keystone DHCP rediscovery ([`3c05588e`](https://github.com/soum91/keystone/commit/3c05588e188e5ba01fcf803d1dc2421d22d5ddf1); `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, `SocketApp/Sources/SocketApp.swift`, and 3 more)
- Treat relay OTA ACK timeout as uncertain; verify fresh bridge status before reporting failure ([`90703e60`](https://github.com/soum91/keystone/commit/90703e6005ebe24f98659cd7deb44cf4983837fa); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-185...firmware-build-186)

## [socket-build-13] - 2026-11-23

## Verified changes since socket-build-10

- Register surge:// app link for Afterglow native Home integration panel ([`67b6b961`](https://github.com/soum91/keystone/commit/67b6b96165ac80bb42df2542ee78d3f756b0ca76); `SocketApp/project.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-10...socket-build-13)

## [socket-build-11] - 2026-11-23

## Verified changes since socket-build-9

- Prevent stale Surge releases overwriting FlareStore and verify published source ([`dbea04af`](https://github.com/soum91/keystone/commit/dbea04af05f201bc7b30e0ee37ff76566031f0bd); `.github/scripts/update-socket-source.py`, `.github/workflows/socket-app.yml`)
- Preserve unknown Tuya outlet statuses and show bridge-side LAN diagnostics in Surge ([`15ce3a6e`](https://github.com/soum91/keystone/commit/15ce3a6eed7223f1b1c7a6ed297ad83a2237ff92); `SocketApp/Sources/SocketApp.swift`, `SocketApp/Sources/SurgeCloudStore.swift`)
- Add Surge Tuya Smart cloud fallback, real outlet codes and Keystone DHCP rediscovery ([`3c05588e`](https://github.com/soum91/keystone/commit/3c05588e188e5ba01fcf803d1dc2421d22d5ddf1); `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, `SocketApp/Sources/SocketApp.swift`, and 3 more)
- Treat relay OTA ACK timeout as uncertain; verify fresh bridge status before reporting failure ([`90703e60`](https://github.com/soum91/keystone/commit/90703e6005ebe24f98659cd7deb44cf4983837fa); `Keystone/App/Store.swift`)
- Clear legacy persisted OTA error on first boot into new firmware too ([`e43d6ebd`](https://github.com/soum91/keystone/commit/e43d6ebdd03ac2100d5de14521c17f75d915203b); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Clear stale HTTPS OTA error when firmware was updated through another path ([`0ed6b5b8`](https://github.com/soum91/keystone/commit/0ed6b5b8079b811885e01f392a9552e66f783fb6); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Prefer isolated local OTA preparation and verify upload server readiness before sending firmware ([`458705d7`](https://github.com/soum91/keystone/commit/458705d7403bd47a4d2b39112ec69b6f5c121321); `Keystone/App/Store.swift`)
- Wire isolated local OTA server into early boot; bump firmware 1.11.12 ([`38e90f18`](https://github.com/soum91/keystone/commit/38e90f18b07f32189c51d9851bcf760c665b6e6c); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Add minimal Wi-Fi-only authenticated local OTA upload boot with automatic recovery ([`3fbe3982`](https://github.com/soum91/keystone/commit/3fbe398267887ee0bec13a2778b8b8e344d1a1c7); `Bridge/KeystoneBridge/LocalOTA.h`)
- Add authenticated local-only request to reboot into isolated firmware-upload mode ([`90a4998f`](https://github.com/soum91/keystone/commit/90a4998ff617cacbf3fa0d556c21ed084fedcb0b); `Bridge/KeystoneBridge/Screen.h`)
- Add direct Tuya-cloud on/off controls for cloud-only outlets and switches in Keystone ([`9fc81a90`](https://github.com/soum91/keystone/commit/9fc81a90632a845074e884ed42d444e65167bbc3); `Keystone/Views/HomeDevicesView.swift`)
- Track Tuya cloud switch states and confirm cloud commands using existing QR session ([`0b9aa900`](https://github.com/soum91/keystone/commit/0b9aa900b3b466ba400e7481faf42f47465fe7a0); `Keystone/Tuya/HomeDevices.swift`)
- Expose actual Tuya cloud switch channels, including cloud-only power strips ([`735948fb`](https://github.com/soum91/keystone/commit/735948fb45f5eb0da442eb02d435e4d39e38ef9d); `Keystone/Tuya/HomeDevices.swift`)
- Support QR-authorized Tuya cloud power commands without a local device connection ([`6a1d0185`](https://github.com/soum91/keystone/commit/6a1d0185860910d5fb948211c59f30618fe347ff); `Keystone/Strip/TuyaCloud.swift`)
- Preserve Tuya Smart QR sessions and allow reauthorization without clearing home device setup ([`c01210cc`](https://github.com/soum91/keystone/commit/c01210ccb2560113d9552b751c1f750fd11f8946); `Keystone/Strip/TuyaCloud.swift`, `Keystone/Views/HomeDevicesView.swift`, `Keystone/Views/StripSetupView.swift`)
- Use valid three-part Keystone app versions and verify FlareStore feed after publishing ([`97f6886c`](https://github.com/soum91/keystone/commit/97f6886c8f1db1cf18e55361251cd10d67365072); `.github/workflows/build.yml`)
- Auto-test Tuya LAN protocol in strip detector, refresh key, and require local bridge for setup ([`a8d672e1`](https://github.com/soum91/keystone/commit/a8d672e1cd87f20894c8aa524373389490d43c7d); `Keystone/Views/StripManualView.swift`, `Keystone/Views/StripSetupView.swift`)
- Add Tuya Smart launch and safe guided outlet DP verification for Surge ([`160b038d`](https://github.com/soum91/keystone/commit/160b038daa903b332253beb296c0113ae56dc93d); `Bridge/KeystoneBridge/Strip.h`, `Keystone/Tuya/TuyaSmartApp.swift`, `Keystone/Views/HomeDevicesView.swift`, and 2 more)
- Diagnose true Tuya strip LAN connectivity and show per-outlet setup failures inline ([`97c8b5f0`](https://github.com/soum91/keystone/commit/97c8b5f0e6802b9641ad0e71fbde29c8636c06c6); `Keystone/Views/HomeDevicesView.swift`)
- Parse Tuya strip data point mappings robustly and reuse known device DP codes ([`2f558a02`](https://github.com/soum91/keystone/commit/2f558a029203b7944aa659c14c3faf3c84783449); `Keystone/Strip/TuyaCloud.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-9...socket-build-11)

## [build-93] - 2026-11-23

## Verified changes since build-87

- Treat relay OTA ACK timeout as uncertain; verify fresh bridge status before reporting failure ([`90703e60`](https://github.com/soum91/keystone/commit/90703e6005ebe24f98659cd7deb44cf4983837fa); `Keystone/App/Store.swift`)
- Clear legacy persisted OTA error on first boot into new firmware too ([`e43d6ebd`](https://github.com/soum91/keystone/commit/e43d6ebdd03ac2100d5de14521c17f75d915203b); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Clear stale HTTPS OTA error when firmware was updated through another path ([`0ed6b5b8`](https://github.com/soum91/keystone/commit/0ed6b5b8079b811885e01f392a9552e66f783fb6); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Prefer isolated local OTA preparation and verify upload server readiness before sending firmware ([`458705d7`](https://github.com/soum91/keystone/commit/458705d7403bd47a4d2b39112ec69b6f5c121321); `Keystone/App/Store.swift`)
- Wire isolated local OTA server into early boot; bump firmware 1.11.12 ([`38e90f18`](https://github.com/soum91/keystone/commit/38e90f18b07f32189c51d9851bcf760c665b6e6c); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Add minimal Wi-Fi-only authenticated local OTA upload boot with automatic recovery ([`3fbe3982`](https://github.com/soum91/keystone/commit/3fbe398267887ee0bec13a2778b8b8e344d1a1c7); `Bridge/KeystoneBridge/LocalOTA.h`)
- Add authenticated local-only request to reboot into isolated firmware-upload mode ([`90a4998f`](https://github.com/soum91/keystone/commit/90a4998ff617cacbf3fa0d556c21ed084fedcb0b); `Bridge/KeystoneBridge/Screen.h`)
- Add direct Tuya-cloud on/off controls for cloud-only outlets and switches in Keystone ([`9fc81a90`](https://github.com/soum91/keystone/commit/9fc81a90632a845074e884ed42d444e65167bbc3); `Keystone/Views/HomeDevicesView.swift`)
- Track Tuya cloud switch states and confirm cloud commands using existing QR session ([`0b9aa900`](https://github.com/soum91/keystone/commit/0b9aa900b3b466ba400e7481faf42f47465fe7a0); `Keystone/Tuya/HomeDevices.swift`)
- Expose actual Tuya cloud switch channels, including cloud-only power strips ([`735948fb`](https://github.com/soum91/keystone/commit/735948fb45f5eb0da442eb02d435e4d39e38ef9d); `Keystone/Tuya/HomeDevices.swift`)
- Support QR-authorized Tuya cloud power commands without a local device connection ([`6a1d0185`](https://github.com/soum91/keystone/commit/6a1d0185860910d5fb948211c59f30618fe347ff); `Keystone/Strip/TuyaCloud.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-87...build-93)

## [firmware-build-185] - 2026-11-23

## Verified changes since firmware-build-180

- Clear legacy persisted OTA error on first boot into new firmware too ([`e43d6ebd`](https://github.com/soum91/keystone/commit/e43d6ebdd03ac2100d5de14521c17f75d915203b); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Clear stale HTTPS OTA error when firmware was updated through another path ([`0ed6b5b8`](https://github.com/soum91/keystone/commit/0ed6b5b8079b811885e01f392a9552e66f783fb6); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Prefer isolated local OTA preparation and verify upload server readiness before sending firmware ([`458705d7`](https://github.com/soum91/keystone/commit/458705d7403bd47a4d2b39112ec69b6f5c121321); `Keystone/App/Store.swift`)
- Wire isolated local OTA server into early boot; bump firmware 1.11.12 ([`38e90f18`](https://github.com/soum91/keystone/commit/38e90f18b07f32189c51d9851bcf760c665b6e6c); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Add minimal Wi-Fi-only authenticated local OTA upload boot with automatic recovery ([`3fbe3982`](https://github.com/soum91/keystone/commit/3fbe398267887ee0bec13a2778b8b8e344d1a1c7); `Bridge/KeystoneBridge/LocalOTA.h`)
- Add authenticated local-only request to reboot into isolated firmware-upload mode ([`90a4998f`](https://github.com/soum91/keystone/commit/90a4998ff617cacbf3fa0d556c21ed084fedcb0b); `Bridge/KeystoneBridge/Screen.h`)
- Add direct Tuya-cloud on/off controls for cloud-only outlets and switches in Keystone ([`9fc81a90`](https://github.com/soum91/keystone/commit/9fc81a90632a845074e884ed42d444e65167bbc3); `Keystone/Views/HomeDevicesView.swift`)
- Track Tuya cloud switch states and confirm cloud commands using existing QR session ([`0b9aa900`](https://github.com/soum91/keystone/commit/0b9aa900b3b466ba400e7481faf42f47465fe7a0); `Keystone/Tuya/HomeDevices.swift`)
- Expose actual Tuya cloud switch channels, including cloud-only power strips ([`735948fb`](https://github.com/soum91/keystone/commit/735948fb45f5eb0da442eb02d435e4d39e38ef9d); `Keystone/Tuya/HomeDevices.swift`)
- Support QR-authorized Tuya cloud power commands without a local device connection ([`6a1d0185`](https://github.com/soum91/keystone/commit/6a1d0185860910d5fb948211c59f30618fe347ff); `Keystone/Strip/TuyaCloud.swift`)
- Preserve Tuya Smart QR sessions and allow reauthorization without clearing home device setup ([`c01210cc`](https://github.com/soum91/keystone/commit/c01210ccb2560113d9552b751c1f750fd11f8946); `Keystone/Strip/TuyaCloud.swift`, `Keystone/Views/HomeDevicesView.swift`, `Keystone/Views/StripSetupView.swift`)
- Use valid three-part Keystone app versions and verify FlareStore feed after publishing ([`97f6886c`](https://github.com/soum91/keystone/commit/97f6886c8f1db1cf18e55361251cd10d67365072); `.github/workflows/build.yml`)
- Auto-test Tuya LAN protocol in strip detector, refresh key, and require local bridge for setup ([`a8d672e1`](https://github.com/soum91/keystone/commit/a8d672e1cd87f20894c8aa524373389490d43c7d); `Keystone/Views/StripManualView.swift`, `Keystone/Views/StripSetupView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-180...firmware-build-185)

## [build-87] - 2026-11-23

## Verified changes since build-85

- Preserve Tuya Smart QR sessions and allow reauthorization without clearing home device setup ([`c01210cc`](https://github.com/soum91/keystone/commit/c01210ccb2560113d9552b751c1f750fd11f8946); `Keystone/Strip/TuyaCloud.swift`, `Keystone/Views/HomeDevicesView.swift`, `Keystone/Views/StripSetupView.swift`)
- Use valid three-part Keystone app versions and verify FlareStore feed after publishing ([`97f6886c`](https://github.com/soum91/keystone/commit/97f6886c8f1db1cf18e55361251cd10d67365072); `.github/workflows/build.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-85...build-87)

## [build-85] - 2026-11-23

## Verified changes since build-81

- Auto-test Tuya LAN protocol in strip detector, refresh key, and require local bridge for setup ([`a8d672e1`](https://github.com/soum91/keystone/commit/a8d672e1cd87f20894c8aa524373389490d43c7d); `Keystone/Views/StripManualView.swift`, `Keystone/Views/StripSetupView.swift`)
- Add Tuya Smart launch and safe guided outlet DP verification for Surge ([`160b038d`](https://github.com/soum91/keystone/commit/160b038daa903b332253beb296c0113ae56dc93d); `Bridge/KeystoneBridge/Strip.h`, `Keystone/Tuya/TuyaSmartApp.swift`, `Keystone/Views/HomeDevicesView.swift`, and 2 more)
- Diagnose true Tuya strip LAN connectivity and show per-outlet setup failures inline ([`97c8b5f0`](https://github.com/soum91/keystone/commit/97c8b5f0e6802b9641ad0e71fbde29c8636c06c6); `Keystone/Views/HomeDevicesView.swift`)
- Parse Tuya strip data point mappings robustly and reuse known device DP codes ([`2f558a02`](https://github.com/soum91/keystone/commit/2f558a029203b7944aa659c14c3faf3c84783449); `Keystone/Strip/TuyaCloud.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-81...build-85)

## [firmware-build-180] - 2026-11-23

## Verified changes since firmware-build-179

- Add Tuya Smart launch and safe guided outlet DP verification for Surge ([`160b038d`](https://github.com/soum91/keystone/commit/160b038daa903b332253beb296c0113ae56dc93d); `Bridge/KeystoneBridge/Strip.h`, `Keystone/Tuya/TuyaSmartApp.swift`, `Keystone/Views/HomeDevicesView.swift`, and 2 more)
- Diagnose true Tuya strip LAN connectivity and show per-outlet setup failures inline ([`97c8b5f0`](https://github.com/soum91/keystone/commit/97c8b5f0e6802b9641ad0e71fbde29c8636c06c6); `Keystone/Views/HomeDevicesView.swift`)
- Parse Tuya strip data point mappings robustly and reuse known device DP codes ([`2f558a02`](https://github.com/soum91/keystone/commit/2f558a029203b7944aa659c14c3faf3c84783449); `Keystone/Strip/TuyaCloud.swift`)
- Explain memory-blocked Govee and phone-feed fallback on Home dashboard ([`b0e2d792`](https://github.com/soum91/keystone/commit/b0e2d792bb4521a0edd09cb246b234756731265a); `Keystone/Views/DashboardView.swift`)
- Decode deferred DewPoint Govee packet telemetry in Keystone ([`8d8488a4`](https://github.com/soum91/keystone/commit/8d8488a45765b81445016cc1d13091d58a60f018); `Shared/Bridge.swift`)
- Show Equinox/DewPoint Govee feed diagnostics and correct stale source label ([`641193e3`](https://github.com/soum91/keystone/commit/641193e31373435ae00f0a1ee623fe2f1db8c898); `Keystone/Views/BridgeView.swift`)
- Avoid treating Tuya master switch as an extra strip outlet when individual relays exist ([`129a5bc7`](https://github.com/soum91/keystone/commit/129a5bc7a29038f35cfe5b080bce186f0ddd1f92); `Keystone/Strip/TuyaCloud.swift`)
- Let Keystone promote existing Smart Life plugs to Surge multi-outlet controls; deep-link setup ([`4f15be72`](https://github.com/soum91/keystone/commit/4f15be726cfd453cdbc19665d7563fe68804e61e); `Keystone/App/KeystoneApp.swift`, `Keystone/Views/BridgeView.swift`, `Keystone/Views/HomeDevicesView.swift`, and 4 more)
- Restore original neon Surge icon as app and FlareStore artwork ([`85e16745`](https://github.com/soum91/keystone/commit/85e16745e1b3bb3d78fb0f83e2810a89f196a53f); `SocketApp/Art/surge-neon-original.webp`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-179...firmware-build-180)

## [socket-build-9] - 2026-11-23

## Verified changes since socket-build-8

- Explain memory-blocked Govee and phone-feed fallback on Home dashboard ([`b0e2d792`](https://github.com/soum91/keystone/commit/b0e2d792bb4521a0edd09cb246b234756731265a); `Keystone/Views/DashboardView.swift`)
- Decode deferred DewPoint Govee packet telemetry in Keystone ([`8d8488a4`](https://github.com/soum91/keystone/commit/8d8488a45765b81445016cc1d13091d58a60f018); `Shared/Bridge.swift`)
- Show Equinox/DewPoint Govee feed diagnostics and correct stale source label ([`641193e3`](https://github.com/soum91/keystone/commit/641193e31373435ae00f0a1ee623fe2f1db8c898); `Keystone/Views/BridgeView.swift`)
- Avoid treating Tuya master switch as an extra strip outlet when individual relays exist ([`129a5bc7`](https://github.com/soum91/keystone/commit/129a5bc7a29038f35cfe5b080bce186f0ddd1f92); `Keystone/Strip/TuyaCloud.swift`)
- Let Keystone promote existing Smart Life plugs to Surge multi-outlet controls; deep-link setup ([`4f15be72`](https://github.com/soum91/keystone/commit/4f15be726cfd453cdbc19665d7563fe68804e61e); `Keystone/App/KeystoneApp.swift`, `Keystone/Views/BridgeView.swift`, `Keystone/Views/HomeDevicesView.swift`, and 4 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-8...socket-build-9)

## [build-81] - 2026-11-23

## Verified changes since build-78

- Explain memory-blocked Govee and phone-feed fallback on Home dashboard ([`b0e2d792`](https://github.com/soum91/keystone/commit/b0e2d792bb4521a0edd09cb246b234756731265a); `Keystone/Views/DashboardView.swift`)
- Decode deferred DewPoint Govee packet telemetry in Keystone ([`8d8488a4`](https://github.com/soum91/keystone/commit/8d8488a45765b81445016cc1d13091d58a60f018); `Shared/Bridge.swift`)
- Show Equinox/DewPoint Govee feed diagnostics and correct stale source label ([`641193e3`](https://github.com/soum91/keystone/commit/641193e31373435ae00f0a1ee623fe2f1db8c898); `Keystone/Views/BridgeView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-78...build-81)

## [build-78] - 2026-11-23

## Verified changes since build-76

- Avoid treating Tuya master switch as an extra strip outlet when individual relays exist ([`129a5bc7`](https://github.com/soum91/keystone/commit/129a5bc7a29038f35cfe5b080bce186f0ddd1f92); `Keystone/Strip/TuyaCloud.swift`)
- Let Keystone promote existing Smart Life plugs to Surge multi-outlet controls; deep-link setup ([`4f15be72`](https://github.com/soum91/keystone/commit/4f15be726cfd453cdbc19665d7563fe68804e61e); `Keystone/App/KeystoneApp.swift`, `Keystone/Views/BridgeView.swift`, `Keystone/Views/HomeDevicesView.swift`, and 4 more)
- Restore original neon Surge icon as app and FlareStore artwork ([`85e16745`](https://github.com/soum91/keystone/commit/85e16745e1b3bb3d78fb0f83e2810a89f196a53f); `SocketApp/Art/surge-neon-original.webp`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 1 more)
- Correct isolated OTA serial diagnostic newline ([`68aa98bb`](https://github.com/soum91/keystone/commit/68aa98bbde8307b0c3d95cecd497338e7d5c7a42); `Bridge/KeystoneBridge/RemoteOTA.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-76...build-78)

## [build-76] - 2026-11-23

## Verified changes since build-75

- Show actual remote OTA failure instead of assuming low memory ([`7de28302`](https://github.com/soum91/keystone/commit/7de28302612f9bc0e2ec28ed069f896954768aac); `Keystone/App/Store.swift`)
- Run firmware maintenance OTA before normal ESP32/HomeKit initialization ([`818a1f31`](https://github.com/soum91/keystone/commit/818a1f31919c4488f6c837556ef197bb292869e0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Boot into isolated Wi-Fi-only internet OTA before HomeSpan to free TLS memory ([`ee6ecdc1`](https://github.com/soum91/keystone/commit/ee6ecdc172f7034733f83528fdea45f0156c8275); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Generate branded Surge iOS icon, package release artwork and enforce compiled app icon ([`381e04f8`](https://github.com/soum91/keystone/commit/381e04f8d6dfe592e370836ef6297bc053988702); `.github/workflows/socket-app.yml`, `SocketApp/README.md`, `SocketApp/scripts/make_surge_icon.py`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-75...build-76)

## [socket-build-8] - 2026-11-23

## Verified changes since socket-build-7

- Restore original neon Surge icon as app and FlareStore artwork ([`85e16745`](https://github.com/soum91/keystone/commit/85e16745e1b3bb3d78fb0f83e2810a89f196a53f); `SocketApp/Art/surge-neon-original.webp`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 1 more)
- Correct isolated OTA serial diagnostic newline ([`68aa98bb`](https://github.com/soum91/keystone/commit/68aa98bbde8307b0c3d95cecd497338e7d5c7a42); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Show actual remote OTA failure instead of assuming low memory ([`7de28302`](https://github.com/soum91/keystone/commit/7de28302612f9bc0e2ec28ed069f896954768aac); `Keystone/App/Store.swift`)
- Run firmware maintenance OTA before normal ESP32/HomeKit initialization ([`818a1f31`](https://github.com/soum91/keystone/commit/818a1f31919c4488f6c837556ef197bb292869e0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Boot into isolated Wi-Fi-only internet OTA before HomeSpan to free TLS memory ([`ee6ecdc1`](https://github.com/soum91/keystone/commit/ee6ecdc172f7034733f83528fdea45f0156c8275); `Bridge/KeystoneBridge/RemoteOTA.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-7...socket-build-8)

## [firmware-build-179] - 2026-11-23

## Verified changes since firmware-build-175

- Correct isolated OTA serial diagnostic newline ([`68aa98bb`](https://github.com/soum91/keystone/commit/68aa98bbde8307b0c3d95cecd497338e7d5c7a42); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Show actual remote OTA failure instead of assuming low memory ([`7de28302`](https://github.com/soum91/keystone/commit/7de28302612f9bc0e2ec28ed069f896954768aac); `Keystone/App/Store.swift`)
- Run firmware maintenance OTA before normal ESP32/HomeKit initialization ([`818a1f31`](https://github.com/soum91/keystone/commit/818a1f31919c4488f6c837556ef197bb292869e0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Boot into isolated Wi-Fi-only internet OTA before HomeSpan to free TLS memory ([`ee6ecdc1`](https://github.com/soum91/keystone/commit/ee6ecdc172f7034733f83528fdea45f0156c8275); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Generate branded Surge iOS icon, package release artwork and enforce compiled app icon ([`381e04f8`](https://github.com/soum91/keystone/commit/381e04f8d6dfe592e370836ef6297bc053988702); `.github/workflows/socket-app.yml`, `SocketApp/README.md`, `SocketApp/scripts/make_surge_icon.py`)
- Rename Socket UI to Surge, discover Keystone via Bonjour and explain firmware pairing failures ([`4edcfcda`](https://github.com/soum91/keystone/commit/4edcfcda05b03b8112b66defb23cdd8435d4051c); `.github/scripts/update-socket-source.py`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 7 more)
- Publish Socket IPA in shared FlareStore feed and preserve multi-app source entries ([`e3d09369`](https://github.com/soum91/keystone/commit/e3d0936927e03050f527cfba8460fdadf960ab7e); `.github/scripts/update-socket-source.py`, `.github/scripts/update-source.py`, `.github/workflows/socket-app.yml`)
- Avoid redundant Keystone IPA builds for standalone Socket changes ([`ef469920`](https://github.com/soum91/keystone/commit/ef469920cc6815cdd9da7ed758dcd39245027222); `.github/workflows/build.yml`)
- Separate AppShortcutsBuilder expressions without array comma ([`ecf64602`](https://github.com/soum91/keystone/commit/ecf646025c12d564a3cefed252c446405a6ad22c); `SocketApp/Sources/SocketIntents.swift`)
- Fix AppShortcutsBuilder syntax for Socket iOS compilation ([`c329f0c2`](https://github.com/soum91/keystone/commit/c329f0c2307524ba206094d90d60b84e6ee95254); `SocketApp/Sources/SocketIntents.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-175...firmware-build-179)

## [socket-build-7] - 2026-11-23

## Verified changes since socket-build-6

- Generate branded Surge iOS icon, package release artwork and enforce compiled app icon ([`381e04f8`](https://github.com/soum91/keystone/commit/381e04f8d6dfe592e370836ef6297bc053988702); `.github/workflows/socket-app.yml`, `SocketApp/README.md`, `SocketApp/scripts/make_surge_icon.py`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-6...socket-build-7)

## [socket-build-6] - 2026-11-23

## Verified changes since socket-build-5

- Rename Socket UI to Surge, discover Keystone via Bonjour and explain firmware pairing failures ([`4edcfcda`](https://github.com/soum91/keystone/commit/4edcfcda05b03b8112b66defb23cdd8435d4051c); `.github/scripts/update-socket-source.py`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 7 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-5...socket-build-6)

## [build-75] - 2026-11-23

## Verified changes since build-74

- Rename Socket UI to Surge, discover Keystone via Bonjour and explain firmware pairing failures ([`4edcfcda`](https://github.com/soum91/keystone/commit/4edcfcda05b03b8112b66defb23cdd8435d4051c); `.github/scripts/update-socket-source.py`, `SocketApp/CHANGELOG.md`, `SocketApp/README.md`, and 7 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-74...build-75)

## [socket-build-5] - 2026-11-23

## Verified changes since socket-build-4

- Publish Socket IPA in shared FlareStore feed and preserve multi-app source entries ([`e3d09369`](https://github.com/soum91/keystone/commit/e3d0936927e03050f527cfba8460fdadf960ab7e); `.github/scripts/update-socket-source.py`, `.github/scripts/update-source.py`, `.github/workflows/socket-app.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/socket-build-4...socket-build-5)

## [build-74] - 2026-11-23

## Verified changes since build-73

- Publish Socket IPA in shared FlareStore feed and preserve multi-app source entries ([`e3d09369`](https://github.com/soum91/keystone/commit/e3d0936927e03050f527cfba8460fdadf960ab7e); `.github/scripts/update-socket-source.py`, `.github/scripts/update-source.py`, `.github/workflows/socket-app.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-73...build-74)

## [build-73] - 2026-11-23

## Verified changes since build-67

- Avoid redundant Keystone IPA builds for standalone Socket changes ([`ef469920`](https://github.com/soum91/keystone/commit/ef469920cc6815cdd9da7ed758dcd39245027222); `.github/workflows/build.yml`)
- Separate AppShortcutsBuilder expressions without array comma ([`ecf64602`](https://github.com/soum91/keystone/commit/ecf646025c12d564a3cefed252c446405a6ad22c); `SocketApp/Sources/SocketIntents.swift`)
- Fix AppShortcutsBuilder syntax for Socket iOS compilation ([`c329f0c2`](https://github.com/soum91/keystone/commit/c329f0c2307524ba206094d90d60b84e6ee95254); `SocketApp/Sources/SocketIntents.swift`)
- Restrict Socket pairing to outlet control and display its pairing in Keystone ([`5ac7c0dc`](https://github.com/soum91/keystone/commit/5ac7c0dc305cc2bf03b2171959702fbb587d67bd); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/Screen.h`, `Keystone/Views/BridgeView.swift`, and 2 more)
- Complete Socket iPhone UI, App Intents, scoped bridge authentication and IPA CI ([`15e730cc`](https://github.com/soum91/keystone/commit/15e730ccf1101a8901f8c12ee8f65c7d15b01074); `.github/workflows/socket-app.yml`, `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, and 6 more)
- Start standalone Socket app project and Keystone client ([`3be5aacb`](https://github.com/soum91/keystone/commit/3be5aacb6aacec3382e1fcdc58a0290bcb0c5b14); `SocketApp/Sources/SocketCore.swift`, `SocketApp/project.yml`)
- Document Equinox-primary Govee feed and DewPoint/BLE fallback ([`ab78c1da`](https://github.com/soum91/keystone/commit/ab78c1da57d3bd916a5c96357826cf979cd76a27); `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-67...build-73)

## [firmware-build-175] - 2026-11-23

## Verified changes since firmware-build-173

- Restrict Socket pairing to outlet control and display its pairing in Keystone ([`5ac7c0dc`](https://github.com/soum91/keystone/commit/5ac7c0dc305cc2bf03b2171959702fbb587d67bd); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/Screen.h`, `Keystone/Views/BridgeView.swift`, and 2 more)
- Complete Socket iPhone UI, App Intents, scoped bridge authentication and IPA CI ([`15e730cc`](https://github.com/soum91/keystone/commit/15e730ccf1101a8901f8c12ee8f65c7d15b01074); `.github/workflows/socket-app.yml`, `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, and 6 more)
- Start standalone Socket app project and Keystone client ([`3be5aacb`](https://github.com/soum91/keystone/commit/3be5aacb6aacec3382e1fcdc58a0290bcb0c5b14); `SocketApp/Sources/SocketCore.swift`, `SocketApp/project.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-173...firmware-build-175)

## [socket-build-4] - 2026-11-23

## Verified changes since build-67

- Avoid redundant Keystone IPA builds for standalone Socket changes ([`ef469920`](https://github.com/soum91/keystone/commit/ef469920cc6815cdd9da7ed758dcd39245027222); `.github/workflows/build.yml`)
- Separate AppShortcutsBuilder expressions without array comma ([`ecf64602`](https://github.com/soum91/keystone/commit/ecf646025c12d564a3cefed252c446405a6ad22c); `SocketApp/Sources/SocketIntents.swift`)
- Fix AppShortcutsBuilder syntax for Socket iOS compilation ([`c329f0c2`](https://github.com/soum91/keystone/commit/c329f0c2307524ba206094d90d60b84e6ee95254); `SocketApp/Sources/SocketIntents.swift`)
- Restrict Socket pairing to outlet control and display its pairing in Keystone ([`5ac7c0dc`](https://github.com/soum91/keystone/commit/5ac7c0dc305cc2bf03b2171959702fbb587d67bd); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/Screen.h`, `Keystone/Views/BridgeView.swift`, and 2 more)
- Complete Socket iPhone UI, App Intents, scoped bridge authentication and IPA CI ([`15e730cc`](https://github.com/soum91/keystone/commit/15e730ccf1101a8901f8c12ee8f65c7d15b01074); `.github/workflows/socket-app.yml`, `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, and 6 more)
- Start standalone Socket app project and Keystone client ([`3be5aacb`](https://github.com/soum91/keystone/commit/3be5aacb6aacec3382e1fcdc58a0290bcb0c5b14); `SocketApp/Sources/SocketCore.swift`, `SocketApp/project.yml`)
- Document Equinox-primary Govee feed and DewPoint/BLE fallback ([`ab78c1da`](https://github.com/soum91/keystone/commit/ab78c1da57d3bd916a5c96357826cf979cd76a27); `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-67...socket-build-4)

## [build-67] - 2026-11-23

## Verified changes since build-66

- Display active Equinox, DewPoint, or bridge BLE Govee source in Keystone ([`c48ac8a8`](https://github.com/soum91/keystone/commit/c48ac8a8a37a87705610162105c11371ac6eab20); `Keystone/Views/DashboardView.swift`)
- Prefer Equinox Govee UDP feed over DewPoint with BLE fallback ([`baeabe99`](https://github.com/soum91/keystone/commit/baeabe99dbe7d3d888fbaa412e2addd8a0949aee); `Bridge/KeystoneBridge/Govee.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-66...build-67)

## [firmware-build-173] - 2026-11-23

## Verified changes since firmware-build-170

- Document Equinox-primary Govee feed and DewPoint/BLE fallback ([`ab78c1da`](https://github.com/soum91/keystone/commit/ab78c1da57d3bd916a5c96357826cf979cd76a27); `Bridge/README.md`)
- Display active Equinox, DewPoint, or bridge BLE Govee source in Keystone ([`c48ac8a8`](https://github.com/soum91/keystone/commit/c48ac8a8a37a87705610162105c11371ac6eab20); `Keystone/Views/DashboardView.swift`)
- Prefer Equinox Govee UDP feed over DewPoint with BLE fallback ([`baeabe99`](https://github.com/soum91/keystone/commit/baeabe99dbe7d3d888fbaa412e2addd8a0949aee); `Bridge/KeystoneBridge/Govee.h`)
- Serialize Keystone IPA build publishing to avoid CI log branch conflicts ([`1c6a379d`](https://github.com/soum91/keystone/commit/1c6a379d3b8d726f40f5f527cdd4ba3bb1fccceb); `.github/workflows/build.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-170...firmware-build-173)

## [firmware-build-170] - 2026-11-23

## Verified changes since firmware-build-169

- Serialize firmware publish jobs and block stale release/Pages downgrades ([`e7119724`](https://github.com/soum91/keystone/commit/e71197244478a0b2499a51249bfc16b76cb0b9e1); `.github/workflows/bridge.yml`)
- Select highest versioned firmware asset even when release jobs overlap ([`609f6b82`](https://github.com/soum91/keystone/commit/609f6b82f89a2598402daa5baed73a75bb80bb74); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-169...firmware-build-170)

## [build-66] - 2026-11-23

## Verified changes since build-65

- Serialize Keystone IPA build publishing to avoid CI log branch conflicts ([`1c6a379d`](https://github.com/soum91/keystone/commit/1c6a379d3b8d726f40f5f527cdd4ba3bb1fccceb); `.github/workflows/build.yml`)
- Serialize firmware publish jobs and block stale release/Pages downgrades ([`e7119724`](https://github.com/soum91/keystone/commit/e71197244478a0b2499a51249bfc16b76cb0b9e1); `.github/workflows/bridge.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-65...build-66)

## [build-65] - 2026-11-23

## Verified changes since build-64

- Select highest versioned firmware asset even when release jobs overlap ([`609f6b82`](https://github.com/soum91/keystone/commit/609f6b82f89a2598402daa5baed73a75bb80bb74); `Keystone/App/Store.swift`)
- Document safe verified internet OTA design and first local update requirement ([`9b1ae24f`](https://github.com/soum91/keystone/commit/9b1ae24f7f3fd1b2d295e5dd1c014160b3e3e132); `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-64...build-65)

## [firmware-build-169] - 2026-11-23

## Verified changes since firmware-build-166

- Document safe verified internet OTA design and first local update requirement ([`9b1ae24f`](https://github.com/soum91/keystone/commit/9b1ae24f7f3fd1b2d295e5dd1c014160b3e3e132); `Bridge/README.md`)
- Show remote OTA capability and update state in Keystone firmware settings ([`6210a682`](https://github.com/soum91/keystone/commit/6210a6827c23480b1a8fd415bee4aefe022c875a); `Keystone/Views/BridgeView.swift`)
- Allow internet firmware updates via encrypted relay; verify installed build after reboot ([`154b5923`](https://github.com/soum91/keystone/commit/154b5923cd919e316c1eda3b57f1c78f5a54ea93); `Keystone/App/Store.swift`)
- Decode bridge internet OTA status in Keystone iOS app ([`53906b81`](https://github.com/soum91/keystone/commit/53906b816a00f694c805c32f18f6be8602b1cd00); `Shared/Bridge.swift`)
- Allow only authenticated Keystone remote OTA command through encrypted MQTT relay ([`aeb95e78`](https://github.com/soum91/keystone/commit/aeb95e78a88d0e55c4f3a530a702d0609f37d7c3); `Bridge/KeystoneBridge/Relay.h`)
- Integrate internet OTA maintenance boot into Keystone worker and status ([`7a8f5b81`](https://github.com/soum91/keystone/commit/7a8f5b819d49e066d5296044fef8ff6fc84c40b0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-166...firmware-build-169)

## [firmware-build-168] - 2026-11-23

## Verified changes since firmware-build-167

- Allow only authenticated Keystone remote OTA command through encrypted MQTT relay ([`aeb95e78`](https://github.com/soum91/keystone/commit/aeb95e78a88d0e55c4f3a530a702d0609f37d7c3); `Bridge/KeystoneBridge/Relay.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-167...firmware-build-168)

## [firmware-build-166] - 2026-11-23

## Verified changes since firmware-build-165

- Introduce verified HTTPS pull OTA handler for remote bridge maintenance ([`891553f8`](https://github.com/soum91/keystone/commit/891553f85ce8fe84cb22864749e38cffca7d3152); `Bridge/KeystoneBridge/RemoteOTA.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-165...firmware-build-166)

## [firmware-build-167] - 2026-11-23

## Verified changes since firmware-build-165

- Integrate internet OTA maintenance boot into Keystone worker and status ([`7a8f5b81`](https://github.com/soum91/keystone/commit/7a8f5b819d49e066d5296044fef8ff6fc84c40b0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Introduce verified HTTPS pull OTA handler for remote bridge maintenance ([`891553f8`](https://github.com/soum91/keystone/commit/891553f85ce8fe84cb22864749e38cffca7d3152); `Bridge/KeystoneBridge/RemoteOTA.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-165...firmware-build-167)

## [build-64] - 2026-11-23

## Verified changes since build-62

- Show remote OTA capability and update state in Keystone firmware settings ([`6210a682`](https://github.com/soum91/keystone/commit/6210a6827c23480b1a8fd415bee4aefe022c875a); `Keystone/Views/BridgeView.swift`)
- Allow internet firmware updates via encrypted relay; verify installed build after reboot ([`154b5923`](https://github.com/soum91/keystone/commit/154b5923cd919e316c1eda3b57f1c78f5a54ea93); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-62...build-64)

## [firmware-build-165] - 2026-11-23

## Verified changes since firmware-build-163

- Publish build marker and SHA-256 sidecar for verified internet OTA ([`8a5ba7c1`](https://github.com/soum91/keystone/commit/8a5ba7c1393e4c9c7f40a81f1a93bf54bf45689a); `.github/workflows/bridge.yml`)
- Keystone app: display HomeKit secure-session state and recovery diagnostics ([`df063c7d`](https://github.com/soum91/keystone/commit/df063c7d1844db889c1a641bde89274a9b20400f); `Bridge/README.md`, `Keystone/Views/BridgeView.swift`, `Shared/Bridge.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-163...firmware-build-165)

## [build-62] - 2026-11-23

## Verified changes since build-61

- Decode bridge internet OTA status in Keystone iOS app ([`53906b81`](https://github.com/soum91/keystone/commit/53906b816a00f694c805c32f18f6be8602b1cd00); `Shared/Bridge.swift`)
- Allow only authenticated Keystone remote OTA command through encrypted MQTT relay ([`aeb95e78`](https://github.com/soum91/keystone/commit/aeb95e78a88d0e55c4f3a530a702d0609f37d7c3); `Bridge/KeystoneBridge/Relay.h`)
- Integrate internet OTA maintenance boot into Keystone worker and status ([`7a8f5b81`](https://github.com/soum91/keystone/commit/7a8f5b819d49e066d5296044fef8ff6fc84c40b0); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Introduce verified HTTPS pull OTA handler for remote bridge maintenance ([`891553f8`](https://github.com/soum91/keystone/commit/891553f85ce8fe84cb22864749e38cffca7d3152); `Bridge/KeystoneBridge/RemoteOTA.h`)
- Publish build marker and SHA-256 sidecar for verified internet OTA ([`8a5ba7c1`](https://github.com/soum91/keystone/commit/8a5ba7c1393e4c9c7f40a81f1a93bf54bf45689a); `.github/workflows/bridge.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-61...build-62)

## [firmware-build-164] - 2026-11-22

## Verified changes since firmware-build-162

- Keystone app: display HomeKit secure-session state and recovery diagnostics ([`df063c7d`](https://github.com/soum91/keystone/commit/df063c7d1844db889c1a641bde89274a9b20400f); `Bridge/README.md`, `Keystone/Views/BridgeView.swift`, `Shared/Bridge.swift`)
- HomeSpan: recover one prolonged HomeKit session loss; disable Wi-Fi modem sleep and expose diagnostics ([`f936543d`](https://github.com/soum91/keystone/commit/f936543ddf55eb5f9fc84236754bfe1e658e9a49); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-162...firmware-build-164)

## [firmware-build-163] - 2026-11-22

## Verified changes since firmware-build-162

- HomeSpan: recover one prolonged HomeKit session loss; disable Wi-Fi modem sleep and expose diagnostics ([`f936543d`](https://github.com/soum91/keystone/commit/f936543ddf55eb5f9fc84236754bfe1e658e9a49); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-162...firmware-build-163)

## [build-61] - 2026-11-22

## Verified changes since build-60

- Keystone app: display HomeKit secure-session state and recovery diagnostics ([`df063c7d`](https://github.com/soum91/keystone/commit/df063c7d1844db889c1a641bde89274a9b20400f); `Bridge/README.md`, `Keystone/Views/BridgeView.swift`, `Shared/Bridge.swift`)
- HomeSpan: recover one prolonged HomeKit session loss; disable Wi-Fi modem sleep and expose diagnostics ([`f936543d`](https://github.com/soum91/keystone/commit/f936543ddf55eb5f9fc84236754bfe1e658e9a49); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Govee fallback: remember named BLE address for iOS-pinned sensor ([`c34dd45b`](https://github.com/soum91/keystone/commit/c34dd45bc039f13e6bb0f137056ce16b5a0ec631); `Bridge/KeystoneBridge/Govee.h`)
- Fix DewPoint feed expiry: never reuse older local BLE validity for stale phone data ([`4d8aff44`](https://github.com/soum91/keystone/commit/4d8aff44476c485edd91c999eddfa9e420bf2904); `Bridge/KeystoneBridge/Govee.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-60...build-61)

## [firmware-build-162] - 2026-11-22

## Verified changes since firmware-build-161

- Govee fallback: remember named BLE address for iOS-pinned sensor ([`c34dd45b`](https://github.com/soum91/keystone/commit/c34dd45bc039f13e6bb0f137056ce16b5a0ec631); `Bridge/KeystoneBridge/Govee.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-161...firmware-build-162)

## [firmware-build-161] - 2026-11-22

## Verified changes since firmware-build-160

- Fix DewPoint feed expiry: never reuse older local BLE validity for stale phone data ([`4d8aff44`](https://github.com/soum91/keystone/commit/4d8aff44476c485edd91c999eddfa9e420bf2904); `Bridge/KeystoneBridge/Govee.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-160...firmware-build-161)

## [firmware-build-160] - 2026-11-22

## Verified changes since firmware-build-159

- Bridge + app: ingest DewPoint iOS Govee feed and show source in Keystone ([`3023cb7c`](https://github.com/soum91/keystone/commit/3023cb7c6555c6c6f27e4009b9b22cc17633bdda); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/README.md`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-159...firmware-build-160)

## [build-60] - 2026-11-22

## Verified changes since build-59

- Bridge + app: ingest DewPoint iOS Govee feed and show source in Keystone ([`3023cb7c`](https://github.com/soum91/keystone/commit/3023cb7c6555c6c6f27e4009b9b22cc17633bdda); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/README.md`, and 2 more)
- Delay local BLE while waiting for feed and preserve HomeKit accessory IDs ([`204c98f2`](https://github.com/soum91/keystone/commit/204c98f2151b9afb9151dd4d828d4950cab7b5d9); `Bridge/KeystoneBridge/Govee.h`, `Bridge/README.md`)
- Bridge: prefer DewPoint LAN Govee feed; fall back to memory-safe local BLE ([`25acaec0`](https://github.com/soum91/keystone/commit/25acaec0c295debabf366311ee30befaa76ddd7b); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-59...build-60)

## [firmware-build-159] - 2026-11-21

## Verified changes since firmware-build-158

- Delay local BLE while waiting for feed and preserve HomeKit accessory IDs ([`204c98f2`](https://github.com/soum91/keystone/commit/204c98f2151b9afb9151dd4d828d4950cab7b5d9); `Bridge/KeystoneBridge/Govee.h`, `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-158...firmware-build-159)

## [firmware-build-158] - 2026-11-21

## Verified changes since firmware-build-157

- Bridge: prefer DewPoint LAN Govee feed; fall back to memory-safe local BLE ([`25acaec0`](https://github.com/soum91/keystone/commit/25acaec0c295debabf366311ee30befaa76ddd7b); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/README.md`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-157...firmware-build-158)

## [firmware-build-157] - 2026-11-21

## Verified changes since firmware-build-156

- Fix Apple Home accessory sending: LAN-only acknowledgement, verify applied device list, prevent false success ([`fe3f1239`](https://github.com/soum91/keystone/commit/fe3f12390773789d06d017bb57cf600ef95505f8); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-156...firmware-build-157)

## [build-59] - 2026-11-21

## Verified changes since build-58

- Fix Apple Home accessory sending: LAN-only acknowledgement, verify applied device list, prevent false success ([`fe3f1239`](https://github.com/soum91/keystone/commit/fe3f12390773789d06d017bb57cf600ef95505f8); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-58...build-59)

## [firmware-build-156] - 2026-11-21

## Verified changes since firmware-build-155

- Bridge 1.11.5: reduce network starvation and preserve local HomeKit during DNS outages ([`725f0def`](https://github.com/soum91/keystone/commit/725f0def701404de227e3dc4ebe477dfa3e68d31); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-155...firmware-build-156)

## [build-58] - 2026-11-21

## Verified changes since build-57

- Bridge 1.11.5: reduce network starvation and preserve local HomeKit during DNS outages ([`725f0def`](https://github.com/soum91/keystone/commit/725f0def701404de227e3dc4ebe477dfa3e68d31); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-57...build-58)

## [firmware-build-155] - 2026-11-21

## Verified changes since firmware-build-154

- Bridge 1.11.4: recover memory for Govee, accept Tuya STATUS, fix relay response race ([`93683954`](https://github.com/soum91/keystone/commit/93683954f45cd80976da10ecb279e42dea72ef1f); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, and 3 more)
- Fix build: rename download status variable ([`80e6c1c8`](https://github.com/soum91/keystone/commit/80e6c1c80f50f564e78a0c58ad4c54ac04b13f51); `Keystone/App/Store.swift`)
- Keystone: re-check GitHub before every firmware update; clear errors for stale links ([`8acd472f`](https://github.com/soum91/keystone/commit/8acd472f67cdf1d19f0902bb46bc079d60a491ff); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-154...firmware-build-155)

## [build-57] - 2026-11-21

## Verified changes since build-56

- Bridge 1.11.4: recover memory for Govee, accept Tuya STATUS, fix relay response race ([`93683954`](https://github.com/soum91/keystone/commit/93683954f45cd80976da10ecb279e42dea72ef1f); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, and 3 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-56...build-57)

## [build-56] - 2026-11-18

## Verified changes since build-54

- Fix build: rename download status variable ([`80e6c1c8`](https://github.com/soum91/keystone/commit/80e6c1c80f50f564e78a0c58ad4c54ac04b13f51); `Keystone/App/Store.swift`)
- Keystone: re-check GitHub before every firmware update; clear errors for stale links ([`8acd472f`](https://github.com/soum91/keystone/commit/8acd472f67cdf1d19f0902bb46bc079d60a491ff); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-54...build-56)

## [build-54] - 2026-11-18

## Verified changes since build-53

- Bridge 1.11.3: listen for Tuya announcements only in short windows (fixes updates timing out and a sluggish bridge on 1.11.1) ([`e2b71f27`](https://github.com/soum91/keystone/commit/e2b71f2751e5e33f31239c0936d267d43365fdb1); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaApply.h`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-53...build-54)

## [firmware-build-154] - 2026-11-18

## Verified changes since firmware-build-153

- Bridge 1.11.3: listen for Tuya announcements only in short windows (fixes updates timing out and a sluggish bridge on 1.11.1) ([`e2b71f27`](https://github.com/soum91/keystone/commit/e2b71f2751e5e33f31239c0936d267d43365fdb1); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaApply.h`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-153...firmware-build-154)

## [firmware-build-153] - 2026-11-18

## Verified changes since firmware-build-152

- Bridge 1.11.2: settings work through the relay too (screen off now sticks); Keystone checks the screen change took ([`bfd653cf`](https://github.com/soum91/keystone/commit/bfd653cfd46bd3b46336cb54e5f50346891bd609); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Bridge/KeystoneBridge/Screen.h`, and 3 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-152...firmware-build-153)

## [build-53] - 2026-11-18

## Verified changes since build-52

- Bridge 1.11.2: settings work through the relay too (screen off now sticks); Keystone checks the screen change took ([`bfd653cf`](https://github.com/soum91/keystone/commit/bfd653cfd46bd3b46336cb54e5f50346891bd609); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Bridge/KeystoneBridge/Screen.h`, and 3 more)
- Fix build: move applySeen/handleTuyaSeen into TuyaApply.h (Arduino prototype order) ([`cc16b40c`](https://github.com/soum91/keystone/commit/cc16b40c1def495f962e0e3bce0f7f97ad4f40af); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaApply.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-52...build-53)

## [firmware-build-152] - 2026-11-18

## Verified changes since firmware-build-150

- Fix build: move applySeen/handleTuyaSeen into TuyaApply.h (Arduino prototype order) ([`cc16b40c`](https://github.com/soum91/keystone/commit/cc16b40c1def495f962e0e3bce0f7f97ad4f40af); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaApply.h`)
- Bridge 1.11.1 hears Tuya devices announce their address; Keystone uses it instead of scanning ([`330cf0c5`](https://github.com/soum91/keystone/commit/330cf0c58246ec8f7b134f39aab18569ffaf1088); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaDiscover.h`, `Keystone/Tuya/HomeDevices.swift`, and 1 more)
- Keystone: Put everything in Apple Home button (all Smart Life lights, switches, plugs and the purifier) ([`9be3c3d4`](https://github.com/soum91/keystone/commit/9be3c3d42f8c5d76d8485fc755b266f87091f4c7); `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)
- Keystone: air purifier to Apple Home from the Devices screen ([`ef1d8df4`](https://github.com/soum91/keystone/commit/ef1d8df4352cd9a33fc4e1dc395d630f77597f5f); `Keystone/Strip/TuyaCloud.swift`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-150...firmware-build-152)

## [build-52] - 2026-11-18

## Verified changes since build-51

- Bridge 1.11.1 hears Tuya devices announce their address; Keystone uses it instead of scanning ([`330cf0c5`](https://github.com/soum91/keystone/commit/330cf0c58246ec8f7b134f39aab18569ffaf1088); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/TuyaDiscover.h`, `Keystone/Tuya/HomeDevices.swift`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-51...build-52)

## [build-51] - 2026-11-18

## Verified changes since build-50

- Keystone: Put everything in Apple Home button (all Smart Life lights, switches, plugs and the purifier) ([`9be3c3d4`](https://github.com/soum91/keystone/commit/9be3c3d42f8c5d76d8485fc755b266f87091f4c7); `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-50...build-51)

## [build-50] - 2026-11-18

## Verified changes since build-49

- Keystone: air purifier to Apple Home from the Devices screen ([`ef1d8df4`](https://github.com/soum91/keystone/commit/ef1d8df4352cd9a33fc4e1dc395d630f77597f5f); `Keystone/Strip/TuyaCloud.swift`, `Keystone/Tuya/HomeDevices.swift`, `Keystone/Views/HomeDevicesView.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-49...build-50)

## [firmware-build-150] - 2026-11-18

## Verified changes since firmware-build-148

- Fix build: qrImage shadowing, screen::adminOK ([`93ec637f`](https://github.com/soum91/keystone/commit/93ec637fd0645256aa9e9f7b1e783d2f508866c1); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Views/HomeDevicesView.swift`)
- Keystone puts Smart Life lights, switches and plugs in Apple Home itself (bridge 1.11.0) ([`437cfef9`](https://github.com/soum91/keystone/commit/437cfef94cabab0d5e33ae0ee7381f88d917d4a4); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Strip/TuyaCloud.swift`, and 8 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-148...firmware-build-150)

## [build-49] - 2026-11-18

## Verified changes since build-47

- Fix build: qrImage shadowing, screen::adminOK ([`93ec637f`](https://github.com/soum91/keystone/commit/93ec637fd0645256aa9e9f7b1e783d2f508866c1); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Views/HomeDevicesView.swift`)
- Keystone puts Smart Life lights, switches and plugs in Apple Home itself (bridge 1.11.0) ([`437cfef9`](https://github.com/soum91/keystone/commit/437cfef94cabab0d5e33ae0ee7381f88d917d4a4); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Strip/TuyaCloud.swift`, and 8 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-47...build-49)

## [build-47] - 2026-11-17

## Verified changes since build-46

- Relay: second broker (HiveMQ) as fallback; bridge 1.10.13 switches brokers on failure, Keystone asks through both ([`b52bd874`](https://github.com/soum91/keystone/commit/b52bd8748b84bb9449f49a2268e37a32a33223da); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Keystone/Views/BridgeView.swift`, and 2 more)
- CI: pin ESP32 Arduino core to 3.3.12 (3.3.13 overflows IRAM by 1664 bytes) ([`da8bf239`](https://github.com/soum91/keystone/commit/da8bf23901867902cc7e71155671a7d79263b025); `.github/workflows/bridge.yml`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-46...build-47)

## [firmware-build-148] - 2026-11-17

## Verified changes since firmware-build-147

- Relay: second broker (HiveMQ) as fallback; bridge 1.10.13 switches brokers on failure, Keystone asks through both ([`b52bd874`](https://github.com/soum91/keystone/commit/b52bd8748b84bb9449f49a2268e37a32a33223da); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Keystone/Views/BridgeView.swift`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-147...firmware-build-148)

## [firmware-build-147] - 2026-11-17

## Verified changes since firmware-build-145

- CI: pin ESP32 Arduino core to 3.3.12 (3.3.13 overflows IRAM by 1664 bytes) ([`da8bf239`](https://github.com/soum91/keystone/commit/da8bf23901867902cc7e71155671a7d79263b025); `.github/workflows/bridge.yml`)
- Bridge 1.10.12: switch off any device (lights, TV, sound bar, purifier, IR, strip, router, Govee); relay diagnostics ([`f5be0514`](https://github.com/soum91/keystone/commit/f5be051422407ec5c15cdfce13f247213fdf3ae7); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, and 6 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-145...firmware-build-147)

## [build-46] - 2026-11-17

## Verified changes since build-45

- Bridge 1.10.12: switch off any device (lights, TV, sound bar, purifier, IR, strip, router, Govee); relay diagnostics ([`f5be0514`](https://github.com/soum91/keystone/commit/f5be051422407ec5c15cdfce13f247213fdf3ae7); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, and 6 more)
- Bridge 1.10.11: IR remotes show only their power switch in Apple Home (buttons stay in the apps) to save RAM ([`ebf43630`](https://github.com/soum91/keystone/commit/ebf436308c1add21baa423e2aacbac3d90245fdc); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-45...build-46)

## [firmware-build-145] - 2026-11-15

## Verified changes since firmware-build-144

- Bridge 1.10.11: IR remotes show only their power switch in Apple Home (buttons stay in the apps) to save RAM ([`ebf43630`](https://github.com/soum91/keystone/commit/ebf436308c1add21baa423e2aacbac3d90245fdc); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-144...firmware-build-145)

## [firmware-build-144] - 2026-11-15

## Verified changes since firmware-build-143

- Bridge 1.10.10: release the classic-Bluetooth RAM reserve at boot, relay waits for 16 KB block; Keystone shows Free before Apple Home and Freed at boot ([`a55e4eaf`](https://github.com/soum91/keystone/commit/a55e4eafcb7ef474a32ba6c5d08adb784282feb8); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Keystone/Views/BridgeView.swift`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-143...firmware-build-144)

## [build-45] - 2026-11-15

## Verified changes since build-44

- Bridge 1.10.10: release the classic-Bluetooth RAM reserve at boot, relay waits for 16 KB block; Keystone shows Free before Apple Home and Freed at boot ([`a55e4eaf`](https://github.com/soum91/keystone/commit/a55e4eafcb7ef474a32ba6c5d08adb784282feb8); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Relay.h`, `Keystone/Views/BridgeView.swift`, and 1 more)
- Bridge 1.10.9: sound bar secure link waits for memory instead of crashing the bridge (crash during bar poll at 7 KB free) ([`d5922e87`](https://github.com/soum91/keystone/commit/d5922e875c609e1cbfb0a0e91537e8392ed79c75); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Bridge 1.10.8: plain relays and plugs get a Switch tile in Apple Home (kind=switch from Afterglow) ([`f41b0325`](https://github.com/soum91/keystone/commit/f41b032591cae25b2e7ab97bd2057403fd46f0ed); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-44...build-45)

## [firmware-build-143] - 2026-11-15

## Verified changes since firmware-build-142

- Bridge 1.10.9: sound bar secure link waits for memory instead of crashing the bridge (crash during bar poll at 7 KB free) ([`d5922e87`](https://github.com/soum91/keystone/commit/d5922e875c609e1cbfb0a0e91537e8392ed79c75); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-142...firmware-build-143)

## [firmware-build-142] - 2026-11-14

## Verified changes since firmware-build-141

- Bridge 1.10.8: plain relays and plugs get a Switch tile in Apple Home (kind=switch from Afterglow) ([`f41b0325`](https://github.com/soum91/keystone/commit/f41b032591cae25b2e7ab97bd2057403fd46f0ed); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-141...firmware-build-142)

## [firmware-build-141] - 2026-11-14

## Verified changes since firmware-build-140

- Power strip: 'When power comes back' setting (relay_status) via Smart Life detection; bridge 1.10.7 ([`7c6dc15e`](https://github.com/soum91/keystone/commit/7c6dc15e9af29dca897336813af56c6d9001df20); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, `Keystone/Strip/TuyaCloud.swift`, and 2 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-140...firmware-build-141)

## [build-44] - 2026-11-14

## Verified changes since build-43

- Power strip: 'When power comes back' setting (relay_status) via Smart Life detection; bridge 1.10.7 ([`7c6dc15e`](https://github.com/soum91/keystone/commit/7c6dc15e9af29dca897336813af56c6d9001df20); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, `Keystone/Strip/TuyaCloud.swift`, and 2 more)
- Bridge 1.10.6: breadcrumbs no longer walk the heap (bridge went unreachable on 1.10.4/1.10.5) ([`446e7aeb`](https://github.com/soum91/keystone/commit/446e7aeba3d4c73b10bcd2b78041c51e2642d0c8); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-43...build-44)

## [firmware-build-140] - 2026-11-14

## Verified changes since firmware-build-139

- Bridge 1.10.6: breadcrumbs no longer walk the heap (bridge went unreachable on 1.10.4/1.10.5) ([`446e7aeb`](https://github.com/soum91/keystone/commit/446e7aeba3d4c73b10bcd2b78041c51e2642d0c8); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-139...firmware-build-140)

## [firmware-build-139] - 2026-11-14

## Verified changes since firmware-build-138

- Firmware updates on a low-memory bridge: upload from a fresh boot; bridge frees relay buffer at OTA start ([`a46b09a4`](https://github.com/soum91/keystone/commit/a46b09a4f232f02aed74f8ff4373fe25596c2082); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-138...firmware-build-139)

## [build-43] - 2026-11-14

## Verified changes since build-42

- Firmware updates on a low-memory bridge: upload from a fresh boot; bridge frees relay buffer at OTA start ([`a46b09a4`](https://github.com/soum91/keystone/commit/a46b09a4f232f02aed74f8ff4373fe25596c2082); `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 1 more)
- Bridge 1.10.4: breadcrumb helper as a macro so Arduino prototypes stay below the structs ([`3a91aae4`](https://github.com/soum91/keystone/commit/3a91aae4dda27764c1d90e42f76e9194730d6451); `Bridge/KeystoneBridge/KeystoneBridge.ino`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-42...build-43)

## [firmware-build-138] - 2026-11-14

## Verified changes since firmware-build-136

- Bridge 1.10.4: breadcrumb helper as a macro so Arduino prototypes stay below the structs ([`3a91aae4`](https://github.com/soum91/keystone/commit/3a91aae4dda27764c1d90e42f76e9194730d6451); `Bridge/KeystoneBridge/KeystoneBridge.ino`)
- Bridge 1.10.4: crash breadcrumbs, Home memory cost, Bluetooth only with real headroom ([`1fd61433`](https://github.com/soum91/keystone/commit/1fd61433ed64c278914fd8373b2f4c1d68cb4135); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Views/BridgeView.swift`, and 1 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-136...firmware-build-138)

## [build-42] - 2026-11-14

## Verified changes since build-41

- Bridge 1.10.4: crash breadcrumbs, Home memory cost, Bluetooth only with real headroom ([`1fd61433`](https://github.com/soum91/keystone/commit/1fd61433ed64c278914fd8373b2f4c1d68cb4135); `Bridge/KeystoneBridge/Govee.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Keystone/Views/BridgeView.swift`, and 1 more)
- Bridge 1.10.3: power strip as one Home accessory, back off when memory is low ([`bf3b2d3b`](https://github.com/soum91/keystone/commit/bf3b2d3bc8c7c72c0c68705f1508c65951aca71f); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-41...build-42)

## [firmware-build-136] - 2026-11-14

## Verified changes since firmware-build-135

- Bridge 1.10.3: power strip as one Home accessory, back off when memory is low ([`bf3b2d3b`](https://github.com/soum91/keystone/commit/bf3b2d3bc8c7c72c0c68705f1508c65951aca71f); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-135...firmware-build-136)

## [firmware-build-135] - 2026-11-13

## Verified changes since firmware-build-134

- Bridge 1.10.2: up to 4 phones per app; Keystone lists paired phones and can forget one ([`44922b1e`](https://github.com/soum91/keystone/commit/44922b1e908673105e2abe130744b02801c96b4c); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, and 5 more)
- Firmware update: wait for the bridge to restart between retries, keep the screen awake ([`125582e5`](https://github.com/soum91/keystone/commit/125582e54c967f3a7589e40eb07a4a70e937143c); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-134...firmware-build-135)

## [build-41] - 2026-11-13

## Verified changes since build-40

- Bridge 1.10.2: up to 4 phones per app; Keystone lists paired phones and can forget one ([`44922b1e`](https://github.com/soum91/keystone/commit/44922b1e908673105e2abe130744b02801c96b4c); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/Extras.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-40...build-41)

## [build-40] - 2026-11-11

## Verified changes since build-39

- Firmware update: wait for the bridge to restart between retries, keep the screen awake ([`125582e5`](https://github.com/soum91/keystone/commit/125582e54c967f3a7589e40eb07a4a70e937143c); `Keystone/App/Store.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-39...build-40)

## [firmware-build-134] - 2026-11-11

## Verified changes since firmware-build-133

- Power strip: set up from Smart Life, bridge finds the strip's IP itself ([`da7e4f0c`](https://github.com/soum91/keystone/commit/da7e4f0c4af64f101f7bcfb24a94971433465494); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, `Keystone/Strip/TuyaCloud.swift`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-133...firmware-build-134)

## [build-39] - 2026-11-11

## Verified changes since build-38

- Power strip: set up from Smart Life, bridge finds the strip's IP itself ([`da7e4f0c`](https://github.com/soum91/keystone/commit/da7e4f0c4af64f101f7bcfb24a94971433465494); `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, `Keystone/Strip/TuyaCloud.swift`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-38...build-39)

## [firmware-build-133] - 2026-11-11

## Verified changes since firmware-build-132

- Add Tuya Wi-Fi power strip: Apple Home outlets + Keystone controls ([`d0cfd241`](https://github.com/soum91/keystone/commit/d0cfd24159ca55bd9956a38c1e7a900a9bf48e48); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 5 more)
- Internet sources: always show Add a source, and say which radio is taken by what ([`7c403d53`](https://github.com/soum91/keystone/commit/7c403d538e699237c01ef2bdfd39ba4a76776eca); `Keystone/Router/RouterSources.swift`)
- Enforce visible installed version/build across app releases ([`36674d2d`](https://github.com/soum91/keystone/commit/36674d2db423e0912f557fed27277f7498117f4f); `.github/workflows/build.yml`, `.github/workflows/version-ui.yml`, `scripts/check_version_ui.py`, and 1 more)
- Internet sources: 'Automatic weight' wording ([`e6dc8e30`](https://github.com/soum91/keystone/commit/e6dc8e302230f7a4d1360d1dba1a775836a86641); `Keystone/Router/RouterSources.swift`)
- Show actual installed app version and build in UI ([`26f61c73`](https://github.com/soum91/keystone/commit/26f61c73be401811abbf2200848baa662b77703e); `Keystone/Views/DashboardView.swift`)
- Internet sources: note that links that can't connect are switched off ([`ca6518be`](https://github.com/soum91/keystone/commit/ca6518be3ee2dd1b3d97b757a959f8d6aa474c7d); `Keystone/Router/RouterSources.swift`)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/firmware-build-132...firmware-build-133)

## [build-38] - 2026-11-11

## Verified changes since build-37

- Add Tuya Wi-Fi power strip: Apple Home outlets + Keystone controls ([`d0cfd241`](https://github.com/soum91/keystone/commit/d0cfd24159ca55bd9956a38c1e7a900a9bf48e48); `Bridge/KeystoneBridge/Control.h`, `Bridge/KeystoneBridge/KeystoneBridge.ino`, `Bridge/KeystoneBridge/Strip.h`, and 5 more)

[Inspect exact code changes](https://github.com/soum91/keystone/compare/build-37...build-38)

This log records verified, release-specific changes. The [Factual release changelog](.github/workflows/release-changelog.yml) GitHub Action adds entries based on the actual commits between published releases. Entries are not fabricated for older versions that have not been audited.


## Unreleased — Tuya Smart / Surge setup diagnostics
- Open Tuya Smart instead of Smart Life from Keystone's QR login screens (with App Store fallback).
- Parse actual numeric Tuya DP mappings from more documented response shapes; retain cached DP codes.
- Verify the strip's LAN protocol and key before advertising outlet setup as successful, and show the detailed failure directly beneath the plug with a Copy action.
- Added manual read-only DP diffing to identify independently switched outlets; never treat every Boolean DP as a safe switch.
- Expanded the bridge's read-only probe beyond DP 7 to capture USB channels with larger DP IDs.

## Unreleased — Tuya QR session persistence
- Refresh the latest stored Tuya Smart token rather than reusing a stale view snapshot; coalesce concurrent refresh attempts and preserve credentials on failures.
- Add explicit Reconnect Tuya Smart (without clearing strip or Home devices) on the device-import and strip setup screens.
- Keep the rotating token in App Group private storage; the system does not depend on Safari cookies.
