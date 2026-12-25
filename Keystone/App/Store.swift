import Foundation
import SwiftUI
import UIKit
import WidgetKit

@MainActor
final class Store: ObservableObject {
    static let shared = Store()

    @Published var link = BridgeLink.stored
    @Published var info: BridgeInfo? = Snapshot.stored?.info
    @Published var lastSeen: Date? = Snapshot.stored?.at
    @Published var reachable = false
    @Published var display = DisplaySettings()
    @Published var toast: String?
    @Published var latest: Firmware.Latest?
    @Published var updating: String?
    @Published var updateRunning = false
    @Published var firmwareProgress: FirmwareProgressState?
    @Published var relay = RelayConfig.stored
    @Published var viaRelay = false
    @Published var lastError: String?
    @Published var forgotten = false
    @Published var scenes = KScene.stored
    @Published var runningScene: UUID?   // the bridge was reset and no longer knows this phone

    private var pollTask: Task<Void, Never>?
    private var displayTask: Task<Void, Never>?
    private var toastTask: Task<Void, Never>?
    private var displayEditedAt = Date.distantPast
    private var lastFullInfoAt = Date.distantPast
    // WidgetKit budgets reloads. Update health periodically and promptly for
    // important connection changes, not on every 3-second status poll.
    private var lastHealthWidgetReloadAt = Date.distantPast
    private var lastDeviceWidgetReloadAt = Date.distantPast
    private var lastAddressCheckAt = Date.distantPast
    private var findingAddress = false

    var isPaired: Bool { link.isSet }

    // MARK: Pairing

    @Published var pairStatus: String?

    func pair(host: String, port: Int) async throws {
        var i = try await BridgeAPI.info(host: host, port: port)
        var borrowedOwner = false
        if !i.supportsKeystone {
            // Old firmware only lets Afterglow update it. If Afterglow hasn't paired yet, borrow its slot,
            // update, and give the slot back afterwards.
            pairStatus = "This bridge has old firmware. Updating it first…"
            let owner = try await BridgeAPI.claimOwner(host: host, port: port)
            borrowedOwner = true
            guard let l = try await Firmware.latest(chip: i.chip ?? "esp32") else {
                throw BridgeError.message("Couldn't find the firmware on GitHub. Check your internet and try again.")
            }
            try await Firmware.install(l, link: BridgeLink(host: host, port: port, token: owner), header: "X-Afterglow-Token") { msg in
                Task { @MainActor in self.pairStatus = msg }
            }
            pairStatus = "Waiting for the bridge to restart…"
            var fresh: BridgeInfo?
            for _ in 0..<30 {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                if let n = try? await BridgeAPI.info(host: host, port: port, timeout: 3), n.supportsKeystone { fresh = n; break }
            }
            guard let fresh else { throw BridgeError.message("The bridge didn't come back with the new firmware. Give it a minute and tap Pair again.") }
            i = fresh
        }
        pairStatus = "Pairing…"
        defer { pairStatus = nil }
        var token: String
        do {
            token = try await BridgeAPI.claim(host: host, port: port, name: Store.phoneName)
        } catch BridgeError.alreadyPaired {
            // Keystone was deleted or reinstalled, so its old key is gone but the bridge remembers the pairing.
            // If Afterglow isn't paired, borrow its slot to clear the stale Keystone pairing, then pair again.
            pairStatus = "Clearing the old Keystone pairing…"
            let owner: String
            do {
                owner = try await BridgeAPI.claimOwner(host: host, port: port)
            } catch {
                throw BridgeError.message("The bridge still remembers an older Keystone pairing, and Afterglow is paired so Keystone can't clear it itself. In Afterglow › Settings › Apple Home bridge, tap Reset Keystone pairing, then pair here.")
            }
            borrowedOwner = true
            try await BridgeAPI.resetKeystone(host: host, port: port, ownerToken: owner)
            token = try await BridgeAPI.claim(host: host, port: port, name: Store.phoneName)
        }
        link = BridgeLink(host: host, port: port, token: token)
        BridgeLink.stored = link
        if borrowedOwner {
            // Free Afterglow's slot again so Afterglow can still pair to send lights.
            _ = try? await BridgeAPI.admin("resetPairing", ["app": "afterglow"], link)
        }
        apply(i)
        await fetchRelay()
        startPolling()
        if borrowedOwner { show("Paired.") }
    }

    /// After the bridge was reset: claim a fresh token at the same address, keeping everything else.
    func repair() async {
        do {
            let token = try await BridgeAPI.claim(host: link.host, port: link.port, name: Store.phoneName)
            link.token = token
            BridgeLink.stored = link
            forgotten = false
            await fetchRelay()
            await refresh()
            show("Paired again. Remote access is set up for this phone.")
        } catch BridgeError.alreadyPaired {
            show("Keystone is already paired on 4 phones. Forget one under Bridge › Phones using Keystone (from a paired phone), or hold BOOT on the bridge for 8 s, then try again.")
        } catch {
            show("Do this at home on the bridge's Wi-Fi: \(error.localizedDescription)")
        }
    }

    /// How this phone shows up in the bridge's list of paired phones.
    static var phoneName: String {
        let f = DateFormatter(); f.dateFormat = "MMM d"
        return "\(UIDevice.current.name) · paired \(f.string(from: Date()))"
    }

    func forget() {
        let old = link
        if !old.token.isEmpty { Task { await BridgeAPI.unpair(old) } }   // free this phone's slot on the bridge
        stopPolling()
        link = BridgeLink()
        BridgeLink.stored = link
        RelayConfig.stored = nil
        relay = nil
        Task { await RelayClient.shared.disconnect() }
        info = nil
        WidgetCenter.shared.reloadAllTimelines()
    }

    // MARK: Polling

    func startPolling() {
        guard isPaired else { return }
        pollTask?.cancel()
        pollTask = Task { [weak self] in
            while !Task.isCancelled {
                await self?.refresh()
                let away = await self?.viaRelay ?? false
                try? await Task.sleep(nanoseconds: away ? 6_000_000_000 : 3_000_000_000)
            }
        }
        if latest == nil { Task { await checkFirmware() } }
    }

    func stopPolling() {
        pollTask?.cancel()
        pollTask = nil
        Task { await RelayClient.shared.disconnect() }   // iOS kills it in the background anyway; start clean
    }

    func refresh() async {
        guard isPaired else { return }
        do {
            // Keep frequent status polling small; get full activity/events every 30 s.
            let needFull = Date().timeIntervalSince(lastFullInfoAt) >= 30
            var i = try await BridgeAPI.info(link, timeout: 3, lite: !needFull)
            if needFull { lastFullInfoAt = .now }
            if i.events == nil { i.events = info?.events }
            if i.bar?.events == nil { i.bar?.events = info?.bar?.events }
            viaRelay = Transport.lastWasRelay
            lastError = nil
            apply(i)
            forgotten = i.auth == false
            // At home: pick up the relay key (or a new one after a reset) so remote access works when away.
            if !viaRelay, !forgotten, let r = i.remote,
               relay == nil || relay?.on != r.on || (r.id != nil && relay?.id != r.id) { await fetchRelay() }
        } catch {
            var underlying = error.localizedDescription
            // The bridge may be alive but too busy (or short of memory) for the full status: ask its tiny health check.
            if let u = URL(string: "http://\(link.host):\(link.port)/api/health") {
                var req = URLRequest(url: u); req.timeoutInterval = 3
                if let (d, _) = try? await URLSession.shared.data(for: req),
                   let h = try? JSONSerialization.jsonObject(with: d) as? [String: Any], h["ok"] as? Bool == true {
                    let kb = { (k: String) in ((h[k] as? NSNumber)?.intValue ?? 0) / 1024 }
                    underlying = "The bridge is up (free memory \(kb("heap")) KB, largest block \(kb("block")) KB, status reply \(kb("infoBytes")) KB), but its full status didn't come back in time."
                    NetLog.add("health: " + (String(data: d, encoding: .utf8) ?? ""))
                }
            }
            // HomeKit connects by Bonjour, but this app previously kept a
            // permanently stale DHCP address. Recover only after an actual
            // authenticated HTTP response from the SAME paired bridge.
            if await recoverLocalAddress() { return }
            let previouslyReachable = reachable
            reachable = false
            lastError = underlying
            if previouslyReachable {
                WidgetCenter.shared.reloadTimelines(ofKind: "KeystoneBridgeHealth")
            }
        }
    }

    /// On-demand recovery when the user can control HomeKit but the saved IP
    /// or relay route is no longer working. Does not change pairing.
    func findBridgeOnWiFi() async {
        lastAddressCheckAt = .distantPast
        if await recoverLocalAddress() {
            show("Found the paired bridge at \(link.host):\(link.port); remote access credentials refreshed.")
        } else {
            show("No authenticated Keystone bridge answered over local Wi-Fi. Check that the phone is on the same Wi-Fi; do not erase the HomeKit pairing.")
        }
    }

    /// Recover a changed ESP32 DHCP address without forgetting its saved
    /// pairing, HomeKit identity or remote relay settings. Never switch to an
    /// unrelated Bonjour advertiser or claim another device's identity.
    private func recoverLocalAddress() async -> Bool {
        guard !findingAddress, !updateRunning, link.isSet,
              Date().timeIntervalSince(lastAddressCheckAt) > 45 else { return false }
        findingAddress = true
        lastAddressCheckAt = .now
        defer { findingAddress = false }
        let previous = link
        let finder = BridgeFinder()
        finder.start()
        defer { finder.stop() }
        try? await Task.sleep(nanoseconds: 5_000_000_000)
        for candidate in finder.found where candidate.host != previous.host {
            guard let url = BridgeAPI.url(candidate.host, candidate.port, "/api/info?lite=1") else { continue }
            var req = URLRequest(url: url)
            req.cachePolicy = .reloadIgnoringLocalCacheData
            req.timeoutInterval = 3
            req.setValue(previous.token, forHTTPHeaderField: "X-Device-Token")
            guard let (data, response) = try? await URLSession.shared.data(for: req),
                  (response as? HTTPURLResponse)?.statusCode == 200,
                  let found = try? JSONDecoder().decode(BridgeInfo.self, from: data),
                  found.app == "afterglow-bridge", found.auth == true else { continue }
            // The authenticated device token proves this is the existing
            // paired bridge. Never reset it or claim a new slot.
            guard link.token == previous.token, link.host == previous.host else { return false }
            link.host = candidate.host
            link.port = candidate.port
            BridgeLink.stored = link
            viaRelay = false
            lastError = nil
            apply(found)
            NetLog.add("Recovered same paired Keystone bridge on Wi-Fi: \(previous.host) → \(candidate.host):\(candidate.port)")
            await fetchRelay() // also repairs an old cached MQTT key, on trusted LAN only
            return true
        }
        return false
    }

    // MARK: Remote access

    func fetchRelay() async {
        guard let c = try? await BridgeAPI.relayConfig(link) else { return }
        if c != relay {
            RelayConfig.stored = c
            relay = c
            await RelayClient.shared.disconnect()
        }
    }

    @Published var relayTest: String?

    /// Round trip through the relay even at home, so remote access can be checked before leaving.
    func testRelay() async {
        relayTest = "Testing…"
        if !viaRelay { await fetchRelay() }
        // At home the bridge's own counters (read over Wi-Fi) tell which leg failed.
        let before = viaRelay ? nil : (try? await BridgeAPI.info(host: link.host, port: link.port))?.remote
        let t0 = Date()
        do {
            let (code, data) = try await RelayClient.shared.request("GET", "/api/info?lite=1", headers: ["X-Device-Token": link.token], body: nil, timeout: 15)
            let ok = code == 200 && (try? JSONDecoder().decode(BridgeInfo.self, from: data)) != nil
            relayTest = ok ? String(format: "Works: the bridge answered through the relay in %.1f s.", Date().timeIntervalSince(t0))
                           : "The bridge answered, but with HTTP \(code)."
        } catch {
            var why = "Failed: \(error.localizedDescription)"
            if let b = before, let a = (try? await BridgeAPI.info(host: link.host, port: link.port))?.remote {
                let heard = (a.heard ?? 0) - (b.heard ?? 0), sent = (a.served ?? 0) - (b.served ?? 0)
                if (a.heard ?? 0) < (b.heard ?? 0) {
                    why += " The bridge restarted during the test."
                } else if heard <= 0 {
                    why += " The bridge never got the request: the relay didn't pass it on (bridge relay: \(a.connected == true ? "connected" : (a.error ?? "not connected")))."
                } else if sent <= 0 {
                    why += " The bridge got the request but couldn't send its answer (\(a.error ?? "no reason given"))."
                } else {
                    why += " The bridge got it and answered (\(a.replyBytes ?? 0) bytes in \(a.replyMs ?? 0) ms), but the answer never reached this phone."
                }
                NetLog.add("relay test: heard +\(heard), answered +\(sent), reply \(a.replyBytes ?? 0) B / \(a.replyMs ?? 0) ms")
            }
            relayTest = why
        }
        await refresh()
    }

    func setRemote(on: Bool? = nil, rotate: Bool = false) async {
        var body: [String: Any] = [:]
        if let on { body["on"] = on }
        if rotate { body["rotate"] = true }
        do {
            if let c = try await BridgeAPI.setRelay(body, link) {
                RelayConfig.stored = c
                relay = c
                await RelayClient.shared.disconnect()
                show(rotate ? "New key. Other phones need to open Keystone at home once." : (c.on ? "Remote access on." : "Remote access off."))
            }
            await refresh()
        } catch {
            show(error.localizedDescription)
        }
    }

    private func apply(_ i: BridgeInfo) {
        let old = info
        let wasReachable = reachable
        let changedForRoom = old?.govee != i.govee ||
                             old?.tv?.state != i.tv?.state ||
                             old?.lightsOn != i.lightsOn
        let changedForHealth = !wasReachable ||
                               old?.boot?.safeMode != i.boot?.safeMode ||
                               old?.boot?.crashes != i.boot?.crashes ||
                               old?.homekit?.connected != i.homekit?.connected ||
                               old?.remote?.connected != i.remote?.connected ||
                               old?.remote?.on != i.remote?.on ||
                               old?.govee?.source != i.govee?.source
        info = i
        reachable = true
        lastSeen = .now
        // Let Siri know the light names ("Turn off <light> in Keystone").
        if let ls = i.lights, ls.map(\.name) != old?.lights?.map(\.name) {
            AppGroup.write(ls.map { [$0.id, $0.name] }, "siri-lights.json")
            KeystoneShortcuts.updateAppShortcutParameters()
        }
        // Don't fight the sliders while someone is moving them.
        if let d = i.display, Date().timeIntervalSince(displayEditedAt) > 4 { display = d }
        Snapshot.stored = Snapshot(info: i, at: .now)
        if (i.lights ?? []).count > 0 { seedScenes(i) }
        if changedForRoom { WidgetCenter.shared.reloadTimelines(ofKind: "KeystoneRoom") }

        let deviceWidgetsChanged = old?.ac != i.ac || old?.govee != i.govee ||
                                   old?.strip != i.strip || old?.purifier != i.purifier ||
                                   old?.tv != i.tv || old?.heap != i.heap ||
                                   old?.remote != i.remote
        // Keep interactive/status widgets current when Keystone is open, but
        // do not hammer WidgetKit or the already memory-constrained ESP32.
        if deviceWidgetsChanged &&
           Date().timeIntervalSince(lastDeviceWidgetReloadAt) >= 120 {
            lastDeviceWidgetReloadAt = .now
            WidgetCenter.shared.reloadTimelines(ofKind: "KeystoneClimate")
            WidgetCenter.shared.reloadTimelines(ofKind: "KeystonePowerStrip")
            WidgetCenter.shared.reloadTimelines(ofKind: "KeystoneOverview")
        }

        let age = Date().timeIntervalSince(lastHealthWidgetReloadAt)
        if age >= 5 * 60 || (changedForHealth && age >= 60) {
            lastHealthWidgetReloadAt = .now
            WidgetCenter.shared.reloadTimelines(ofKind: "KeystoneBridgeHealth")
        }
    }

    // MARK: Display

    /// Optimistic, debounced: the UI changes now, the bridge gets the last value after a short pause.
    func setDisplay(_ change: (inout DisplaySettings) -> Void) {
        change(&display)
        displayEditedAt = .now
        displayTask?.cancel()
        let snapshot = display
        displayTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: 250_000_000)
            if Task.isCancelled { return }
            do {
                let r = try await BridgeAPI.setDisplay(snapshot, self?.link ?? .stored)
                if let on = r["on"] as? Bool, on != snapshot.on {
                    self?.show("The bridge didn't take the change (screen is still \(on ? "on" : "off")).")
                    self?.display.on = on
                }
            } catch {
                self?.show("Couldn't change the screen: \(error.localizedDescription)")
                self?.displayEditedAt = .distantPast   // show the bridge's real setting again on the next refresh
            }
        }
    }

    func identify() async {
        do { try await BridgeAPI.post("/api/identify", [:], link); show("Look at the bridge: its screen says hello for 8 s.") }
        catch { show(error.localizedDescription) }
    }

    // MARK: Scenes

    func runScene(_ s: KScene) async {
        runningScene = s.id
        let failed = await KScene.run(s, link: link)
        runningScene = nil
        show(failed.isEmpty ? "\(s.name) is set." : "Couldn't do: \(failed.joined(separator: ", "))")
        await refresh()
    }

    func saveScene(_ s: KScene) {
        if let i = scenes.firstIndex(where: { $0.id == s.id }) { scenes[i] = s } else { scenes.append(s) }
        KScene.stored = scenes
        KeystoneShortcuts.updateAppShortcutParameters()
    }

    func deleteScene(_ s: KScene) {
        scenes.removeAll { $0.id == s.id }
        KScene.stored = scenes
        KeystoneShortcuts.updateAppShortcutParameters()
    }

    /// The first time the bridge is seen: a few scenes to start from.
    private func seedScenes(_ i: BridgeInfo) {
        guard scenes.isEmpty, !UserDefaults.standard.bool(forKey: "scenesSeeded") else { return }
        let st = KScene.starters(i)
        guard !st.isEmpty else { return }
        UserDefaults.standard.set(true, forKey: "scenesSeeded")
        scenes = st
        KScene.stored = st
        KeystoneShortcuts.updateAppShortcutParameters()
    }

    // MARK: Control (LAN or relay)

    func control(_ body: [String: Any]) async {
        do {
            try await BridgeAPI.post("/api/control", body, link, timeout: 8)
            try? await Task.sleep(nanoseconds: 700_000_000)
            await refresh()
        } catch {
            show(error.localizedDescription)
        }
    }

    // MARK: Admin

    func admin(_ action: String, _ extra: [String: Any] = [:], done: String) async {
        do {
            let restart = try await BridgeAPI.admin(action, extra, link)
            show(restart ? "\(done) The bridge is restarting (about 20 s)." : done)
            if restart { reachable = false }
            await refresh()
        } catch {
            show(error.localizedDescription)
        }
    }

    func setFollow(lights: Bool? = nil, bar: Bool? = nil) async {
        var extra: [String: Any] = [:]
        if let lights { extra["lights"] = lights }
        if let bar { extra["bar"] = bar }
        await admin("follow", extra, done: "Saved.")
    }

    // MARK: Firmware

    func checkFirmware() async {
        guard let chip = info?.chip else { return }
        latest = try? await Firmware.latest(chip: chip)
    }

    var updateAvailable: Bool {
        guard let l = latest else { return false }
        return l.build > (info?.build ?? 0)
    }

    func installUpdate() async {
        guard !updateRunning else { return }
        firmwareProgress = .local(.checking, "Checking GitHub for the latest compatible firmware")
        // Always ask GitHub again first: a newer build replaces the old download link.
        if let chip = info?.chip, let fresh = try? await Firmware.latest(chip: chip) { latest = fresh }
        guard let l = latest else {
            updating = "Couldn't reach GitHub to find the firmware. Check your internet and try again."
            firmwareProgress = .local(.failed, updating ?? "GitHub unavailable")
            return
        }
        if l.build <= (info?.build ?? 0) {
            updating = "Already up to date (build \(info?.build ?? 0))."
            firmwareProgress = .local(.complete, updating ?? "Up to date")
            return
        }
        if viaRelay {
            firmwareProgress = .internet("Requesting remote OTA for build \(l.build)")
            guard info?.remoteOta?.supported == true else {
                updating = "Update the bridge once while on home Wi-Fi to enable future internet OTA."
                firmwareProgress = .local(.failed, updating ?? "Internet OTA unavailable")
                return
            }
            updateRunning = true
            defer { updateRunning = false }
            updating = "Requesting internet OTA for build \(l.build)…"
            firmwareProgress = .internet(updating ?? "Contacting bridge")
            do {
                let response = try await BridgeAPI.post("/api/ota/remote", ["build": l.build], link, timeout: 15)
                guard response["queued"] as? Bool == true else {
                    throw BridgeError.message("Bridge did not confirm remote OTA request.")
                }
                updating = "Queued build \(l.build). ESP32 will restart, download from GitHub and verify SHA-256."
                firmwareProgress = .internet("Request accepted. Bridge restarting for verified HTTPS OTA.")
                // Relay disconnects while flashing. Only announce completion
                // once status reports the new installed build after reboot.
                for _ in 0..<36 {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    // Never interpret the last cached status as a *new* failure
                    // when the bridge is offline during its OTA maintenance boot.
                    guard let observed = try? await BridgeAPI.info(link, timeout: 14, lite: true) else { continue }
                    info = observed
                    if (observed.build ?? 0) >= l.build {
                        updating = "Verified: bridge updated to build \(l.build)."
                        firmwareProgress = .local(.complete, updating ?? "Installed")
                        return
                    }
                    if let phase = observed.remoteOta?.state, !phase.isEmpty {
                        firmwareProgress = .internet("Bridge reports: \(phase). Transfer percentage unavailable during isolated OTA.")
                    }
                    if observed.remoteOta?.state == "failed" {
                        updating = "Internet OTA failed: \(observed.remoteOta?.error ?? "unknown error"). The bridge has returned to normal mode; check Health/OTA diagnostics."
                        firmwareProgress = .local(.failed, updating ?? "Remote update failed")
                        return
                    }
                }
                updating = "Remote update was accepted but its installation is unconfirmed. Check the installed build when the bridge reconnects."
                firmwareProgress = .internet("Unconfirmed: bridge has not yet reported the new build.")
            } catch {
                let reason = error.localizedDescription
                // The broker may lose its reply precisely as the bridge restarts.
                // A timeout does NOT prove that the authenticated OTA command
                // failed. Probe fresh status instead of showing a false failure.
                updating = "No relay acknowledgment; checking whether the bridge started updating…"
                firmwareProgress = .internet("MQTT reply missing; checking the bridge's installed build.")
                for _ in 0..<8 {
                    try? await Task.sleep(nanoseconds: 5_000_000_000)
                    guard let observed = try? await BridgeAPI.info(link, timeout: 12, lite: true) else { continue }
                    info = observed
                    if (observed.build ?? 0) >= l.build {
                        updating = "Verified: bridge updated to build \(l.build)."
                        firmwareProgress = .local(.complete, updating ?? "Installed")
                        return
                    }
                    if observed.remoteOta?.targetBuild == l.build {
                        updating = "Bridge queued build \(l.build); awaiting download/installation."
                        firmwareProgress = .internet("Bridge confirmed the OTA queue; waiting for installation.")
                        return
                    }
                }
                updating = "Internet OTA request not confirmed: \(reason). Check installed build and OTA status before retrying; the relay reply may have been lost during reboot."
                firmwareProgress = .internet("No confirmation received; this isn't evidence of a failed flash.")
            }
            return
        }
        updateRunning = true
        defer { updateRunning = false }
        updating = "Starting…"
        firmwareProgress = .local(.downloading, "Downloading firmware from GitHub")
        // The bridge's web server handles one request at a time: no status polling while the upload runs.
        stopPolling()
        defer { startPolling() }
        var bg = UIBackgroundTaskIdentifier.invalid
        bg = UIApplication.shared.beginBackgroundTask(withName: "firmware") { UIApplication.shared.endBackgroundTask(bg) }
        defer { UIApplication.shared.endBackgroundTask(bg) }
        // A locked screen suspends the upload mid-way. Keep the phone awake until it's done.
        UIApplication.shared.isIdleTimerDisabled = true
        defer { UIApplication.shared.isIdleTimerDisabled = false }
        do {
            try await Firmware.install(l, link: link, progress: { msg in
                Task { @MainActor in self.updating = msg }
            }, detailed: { state in
                Task { @MainActor in
                    guard self.updateRunning else { return }
                    if let current = self.firmwareProgress {
                        // Late URLSession delegate callbacks must not overwrite
                        // completed flashing/reboot checks or a newer attempt.
                        if current.phase == .reconnecting || current.phase == .complete ||
                           current.phase == .failed { return }
                        if state.phase == .downloading && current.stageNumber > 1 { return }
                        if state.phase == .uploading && current.stageNumber > 3 { return }
                        if let attempt = state.attempt, let old = current.attempt, attempt < old { return }
                        if state.phase == .preparing && current.phase == .uploading &&
                           state.attempt == current.attempt { return }
                    }
                    self.firmwareProgress = state
                }
            })
            firmwareProgress = .local(.reconnecting, "Waiting for the new firmware build to respond")
            reachable = false
            for _ in 0..<20 {
                try? await Task.sleep(nanoseconds: 3_000_000_000)
                await refresh()
                if reachable, (info?.build ?? 0) >= l.build { break }
            }
            if (info?.build ?? 0) >= l.build {
                updating = "Verified: updated to build \(l.build)."
                firmwareProgress = .local(.complete, updating ?? "Verified")
            } else {
                updating = "Upload accepted, but build \(l.build) has not been verified after reboot."
                firmwareProgress = .local(.reconnecting, updating ?? "Awaiting bridge verification")
            }
        } catch {
            updating = error.localizedDescription
            var failed = FirmwareProgressState.local(.failed, "Update failed: \(error.localizedDescription)")
            // Preserve the last measured amount; never call an uncertain upload 100%.
            failed.overall = firmwareProgress?.overall
            firmwareProgress = failed
        }
    }

    // MARK: Messages

    func show(_ text: String) {
        toast = text
        toastTask?.cancel()
        toastTask = Task {
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            if !Task.isCancelled { toast = nil }
        }
    }
}

/// Firmware updates: the phone fetches the right .bin from GitHub and uploads it to the bridge over Wi-Fi.
enum Firmware {
    struct Latest: Equatable { var build: Int; var url: URL }

    static func latest(chip: String) async throws -> Latest? {
        var req = URLRequest(url: URL(string: "https://api.github.com/repos/soum91/keystone/releases/tags/firmware-latest")!)
        req.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
        let (data, _) = try await URLSession.shared.data(for: req)
        guard let obj = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let assets = obj["assets"] as? [[String: Any]] else { return nil }
        // Concurrent release jobs can briefly leave multiple assets in firmware-latest.
        // Always choose the highest valid build, not the first asset returned by GitHub.
        var newest: Latest?
        for a in assets {
            guard let name = a["name"] as? String, name.hasSuffix("-app.bin"),
                  let prefix = ["KeystoneBridge-\(chip)-build-", "AfterglowBridge-\(chip)-build-"].first(where: { name.hasPrefix($0) }),
                  let n = Int(name.dropFirst(prefix.count).dropLast("-app.bin".count)),
                  let s = a["browser_download_url"] as? String, let u = URL(string: s) else { continue }
            if newest == nil || n > newest!.build { newest = Latest(build: n, url: u) }
        }
        return newest
    }

    static func install(_ latest: Latest, link: BridgeLink, header: String = "X-Device-Token",
                        progress: @escaping (String) -> Void,
                        detailed: @escaping @Sendable (FirmwareProgressState) -> Void = { _ in }) async throws {
        progress("Downloading build \(latest.build)…")
        detailed(.local(.downloading, "Downloading build \(latest.build) from GitHub"))
        let downloadObserver = FirmwareBytesDelegate { done, expected in
            let fraction = expected > 0 ? Double(done) / Double(expected) : nil
            detailed(.local(.downloading, "Downloading build \(latest.build) from GitHub",
                            fraction: fraction, bytes: done,
                            total: expected > 0 ? expected : nil))
        }
        var downloadRequest = URLRequest(url: latest.url)
        downloadRequest.timeoutInterval = 120
        let (downloaded, resp) = try await URLSession.shared.download(for: downloadRequest,
                                                                      delegate: downloadObserver)
        let bin = try downloadObserver.readDownloadedFile(fallback: downloaded)
        let dlCode = (resp as? HTTPURLResponse)?.statusCode ?? 0
        guard dlCode == 200 else {
            throw BridgeError.message("GitHub answered \(dlCode) for build \(latest.build). Tap Check for updates and try again.")
        }
        guard bin.count > 100_000, bin.first == 0xE9 else {
            throw BridgeError.message("The download (\(bin.count / 1024) KB) wasn't ESP32 firmware. Tap Check for updates and try again.")
        }
        detailed(.local(.downloading, "Downloaded and validated \(bin.count / 1024) KiB",
                        fraction: 1, bytes: Int64(bin.count), total: Int64(bin.count)))
        guard let u = BridgeAPI.url(link.host, link.port, "/api/update") else { throw BridgeError.message("Bad address.") }
        let boundary = "keystone-\(UUID().uuidString)"
        var body = Data()
        body.append(Data("--\(boundary)\r\nContent-Disposition: form-data; name=\"fw\"; filename=\"fw.bin\"\r\nContent-Type: application/octet-stream\r\n\r\n".utf8))
        body.append(bin)
        body.append(Data("\r\n--\(boundary)--\r\n".utf8))
        var req = URLRequest(url: u)
        req.httpMethod = "POST"
        req.timeoutInterval = 300
        req.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        req.setValue(link.token, forHTTPHeaderField: header)
        req.setValue("close", forHTTPHeaderField: "Connection")
        // Its own session: one connection, nothing else queued to the bridge, long timeouts.
        let cfg = URLSessionConfiguration.ephemeral
        cfg.httpMaximumConnectionsPerHost = 1
        cfg.timeoutIntervalForRequest = 120
        cfg.timeoutIntervalForResource = 600
        let session = URLSession(configuration: cfg)
        defer { session.finishTasksAndInvalidate() }
        var result: (Data, URLResponse)?
        var lastError: Error?
        let attempts = 4
        // Prefer the bridge's isolated upload-only boot (firmware 1.11.12+).
        // HomeSpan, the 24-KB worker, Govee and cloud/TLS clients are absent,
        // so the WebServer can receive the binary without competing for RAM.
        // Firmware 1.11.11 and earlier don't know "prepareUpdate": use their
        // original restart-and-upload path for backward compatibility.
        func localMaintenanceReady() async -> Bool {
            guard let endpoint = BridgeAPI.url(link.host, link.port, "/api/ota/local") else { return false }
            var check = URLRequest(url: endpoint)
            check.timeoutInterval = 3
            check.cachePolicy = .reloadIgnoringLocalCacheData
            check.setValue(link.token, forHTTPHeaderField: "X-Device-Token")
            guard let (data, response) = try? await URLSession.shared.data(for: check),
                  (response as? HTTPURLResponse)?.statusCode == 200,
                  let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return false }
            return obj["ready"] as? Bool == true && obj["mode"] as? String == "isolated"
        }
        func freshBoot(_ attempt: Int) async -> Bool {
            let detail = attempt == 1 ? "Rebooting into low-memory firmware upload mode" :
                                         "Retry \(attempt)/\(attempts): preparing bridge"
            detailed(.local(.preparing, detail, attempt: attempt))
            progress(attempt == 1 ? "Preparing a low-memory firmware upload…"
                                  : "Preparing another firmware upload (\(attempt) of \(attempts))…")
            let prepared = (try? await BridgeAPI.postLocal("/api/admin",
                                                             ["action": "prepareUpdate"],
                                                             link, timeout: 7))?["restart"] as? Bool == true
            if prepared {
                progress("Bridge is entering isolated upload mode (HomeKit and cloud services paused)…")
                for _ in 0..<45 { // 90 s allows Wi-Fi to reconnect after the one-shot reboot
                    if await localMaintenanceReady() { return true }
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                }
                lastError = BridgeError.message("Bridge acknowledged isolated OTA but its upload-only server did not become reachable. It returns to normal mode automatically; check Wi-Fi and try again.")
                return false
            }
            // A timed-out acknowledgment could still have triggered the reboot.
            for _ in 0..<3 {
                if await localMaintenanceReady() { return true }
                try? await Task.sleep(nanoseconds: 2_000_000_000)
            }
            progress("This firmware uses the older, memory-limited upload method…")
            _ = try? await BridgeAPI.admin("restart", [:], link)
            try? await Task.sleep(nanoseconds: 4_000_000_000)
            for _ in 0..<30 {
                if let i = try? await BridgeAPI.info(host: link.host, port: link.port, timeout: 3),
                   (i.uptime ?? 99) < 60 { return true }
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
            lastError = BridgeError.message("Bridge did not return to the local upload service after restarting.")
            return false
        }
        for attempt in 1...attempts {
            guard await freshBoot(attempt) else {
                lastError = BridgeError.message("the bridge didn't come back after restarting")
                break
            }
            progress("Sending \(bin.count / 1024) KB to the bridge… keep Keystone open with the screen on.")
            detailed(.local(.uploading, "Sending firmware to the ESP32 over local Wi-Fi",
                            fraction: 0, bytes: 0, total: Int64(body.count), attempt: attempt))
            let uploadObserver = FirmwareBytesDelegate { done, expected in
                // URLSession reports multipart HTTP bytes, not bytes flashed
                // internally by the ESP32. Keep the label explicit.
                let total = expected > 0 ? expected : Int64(body.count)
                detailed(.local(.uploading, "Transferring firmware (HTTP upload)",
                                fraction: total > 0 ? Double(done) / Double(total) : nil,
                                bytes: done, total: total, attempt: attempt))
            }
            do {
                result = try await session.upload(for: req, from: body, delegate: uploadObserver)
                break
            } catch let e as URLError where [.networkConnectionLost, .timedOut, .cannotConnectToHost, .notConnectedToInternet, .cannotFindHost].contains(e.code) {
                lastError = e
                progress("Connection dropped. Waiting for the bridge…")
                detailed(.local(.preparing, "Upload interrupted; preparing retry", attempt: attempt))
                try? await Task.sleep(nanoseconds: 3_000_000_000)
            }
        }
        guard let (data, r) = result else {
            throw BridgeError.message("The upload kept dropping (\(lastError?.localizedDescription ?? "unknown")). Keep Keystone open with the screen on, stay close to the router and try again, or flash the full file over USB.")
        }
        let code = (r as? HTTPURLResponse)?.statusCode ?? 0
        if code == 401 { throw BridgeError.message("The bridge rejected Keystone's token.") }
        guard code == 200 else { throw BridgeError.message("Update failed: \(String(decoding: data, as: UTF8.self))") }
        detailed(.local(.installing, "ESP32 accepted the image; waiting for firmware reboot"))
        progress("Upload accepted. Restarting the bridge…")
    }
}
