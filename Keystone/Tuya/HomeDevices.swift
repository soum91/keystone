import Foundation

/// A Smart Life light, switch or plug that Keystone can put in Apple Home through the bridge.
/// The bridge talks to it over Wi-Fi with its local key, so it needs the device's address (found by scanning).
struct HomeDevice: Codable, Identifiable, Hashable {
    var id: String
    var name: String
    var category: String
    var productName: String
    var online: Bool
    var localKey: String?
    var statusCodes: [String] = []
    var ranges: [String: TuyaRange] = [:]
    /// Local data point id -> cloud code.
    var dpMap: [String: String] = [:]
    var host: String?
    var version: Double?
    var inHome = false
    /// User-selected Apple Home service type, independent of the Tuya DP mapping.
    var homeAsLight: Bool? = nil

    // Same lists as Afterglow.
    static let lightCategories: Set<String> = ["dj", "dd", "xdd", "fwd", "dc", "tgq", "tyndj", "sxd", "gyd", "fsd", "mbd", "tgkg"]
    static let switchCategories: Set<String> = ["kg", "cz", "tdq", "kgq", "dlq", "znjdq"]   // "pc" strips have their own screen

    static func parse(_ d: [String: Any]) -> HomeDevice? {
        guard let id = d["id"] as? String else { return nil }
        var codes: [String] = []
        if let list = d["status"] as? [[String: Any]] { codes = list.compactMap { $0["code"] as? String } }
        else if let dict = d["status"] as? [String: Any] { codes = Array(dict.keys) }
        return HomeDevice(id: id, name: (d["name"] as? String) ?? "Device", category: (d["category"] as? String) ?? "",
                          productName: (d["product_name"] as? String) ?? (d["productName"] as? String) ?? "",
                          online: (d["online"] as? Bool) ?? ((d["online"] as? NSNumber)?.boolValue ?? true),
                          localKey: (d["local_key"] as? String) ?? (d["localKey"] as? String), statusCodes: codes.sorted())
    }

    private func has(_ c: String) -> Bool { ranges[c] != nil || statusCodes.contains(c) }
    private func first(_ codes: [String]) -> String? {
        codes.first { ranges[$0]?.isFunction == true } ?? codes.first(where: has)
    }

    var powerCode: String? { first(["switch_led", "switch_led_1", "led_switch", "switch_1", "switch"]) }
    var modeCode: String? { first(["work_mode", "work_mode_1"]) }
    var brightCode: String? { first(["bright_value_v2", "bright_value", "bright_value_1", "bright_value_2"]) }
    var tempCode: String? { first(["temp_value_v2", "temp_value", "temp_value_1"]) }
    var colourCode: String? { first(["colour_data_v2", "colour_data", "colour_data_hsv"]) }

    var isLight: Bool {
        !isPurifier && (Self.lightCategories.contains(category) || ["switch_led", "bright_value_v2", "bright_value", "colour_data_v2"].contains(where: has))
    }
    var isPurifier: Bool { category == "kj" }
    var isSwitch: Bool {
        !isLight && !isPurifier && (category == "pc" || Self.switchCategories.contains(category) || statusCodes.contains { $0 == "switch" || $0.hasPrefix("switch_") })
    }
    var supported: Bool { isLight || isSwitch || isPurifier }
    var canExposeAsLight: Bool {
        isSwitch && ["kg", "tdq", "kgq"].contains(category) && powerCode != nil && cloudControlChannels.count <= 1
    }
    var exposeAsLight: Bool { canExposeAsLight && homeAsLight == true }
    var kind: String {
        if isLight { return "Light" }
        if isPurifier { return "Air purifier" }
        switch category {
        case "pc": return "Power strip"
        case "cz": return "Plug"
        case "kg", "tdq", "kgq": return "Wall switch"
        default: return "Switch"
        }
    }

    /// Only expose recognized power functions from Tuya's actual device
    /// status/schema. Separate outlet codes take priority over master power,
    /// preventing "all off" from accidentally switching the whole strip.
    var cloudControlChannels: [(code: String, name: String)] {
        let found = Set(statusCodes).union(ranges.keys)
        let individual = found.filter { code in
            if code.hasPrefix("switch_usb") { return true }
            guard code.hasPrefix("switch_") else { return false }
            return Int(code.dropFirst("switch_".count)) != nil
        }.sorted { a, b in
            func order(_ s: String) -> Int {
                if s.hasPrefix("switch_usb") { return 100 + (Int(s.dropFirst("switch_usb".count)) ?? 1) }
                return Int(s.dropFirst("switch_".count)) ?? 999
            }
            return order(a) < order(b)
        }
        if !individual.isEmpty {
            return individual.map { code in
                if code.hasPrefix("switch_usb") {
                    let suffix = String(code.dropFirst("switch_usb".count))
                    return (code: code, name: suffix.isEmpty || suffix == "1" ? "USB" : "USB \(suffix)")
                }
                let number = String(code.dropFirst("switch_".count))
                return (code: code, name: "Outlet \(number)")
            }
        }
        if let code = ["switch_led", "led_switch", "switch", "switch_1", "power"].first(where: { found.contains($0) }) {
            return [(code: code, name: isLight ? "Light" : "Power")]
        }
        return []
    }

    var isV1: Bool {
        if let b = brightCode { return !b.hasSuffix("_v2") && (ranges[b]?.max ?? 1000) <= 255 }
        if let c = colourCode { return c == "colour_data" }
        return false
    }
    var brightRange: (Double, Double) {
        let lo = brightCode.flatMap { ranges[$0]?.min } ?? (isV1 ? 25 : 10)
        let hi = brightCode.flatMap { ranges[$0]?.max } ?? (isV1 ? 255 : 1000)
        return lo < hi ? (lo, hi) : (isV1 ? (25, 255) : (10, 1000))
    }
    var tempRange: (Double, Double) {
        let lo = tempCode.flatMap { ranges[$0]?.min } ?? 0
        let hi = tempCode.flatMap { ranges[$0]?.max } ?? (isV1 ? 255 : 1000)
        return lo < hi ? (lo, hi) : (0, isV1 ? 255 : 1000)
    }

    static let v2Map = ["20": "switch_led", "21": "work_mode", "22": "bright_value_v2", "23": "temp_value_v2", "24": "colour_data_v2"]
    static let v1Map = ["1": "switch_led", "2": "work_mode", "3": "bright_value", "4": "temp_value", "5": "colour_data"]

    /// Local data point id -> cloud code: from the cloud when it told us, else the standard layouts.
    func codeMap() -> [String: String] {
        if !dpMap.isEmpty || isPurifier { return dpMap }
        if isSwitch, let p = powerCode { return ["1": p] }   // plain switches put on/off on data point 1
        return brightCode == "bright_value_v2" || has("switch_led") && !has("bright_value") ? Self.v2Map : Self.v1Map
    }
    func dpID(for code: String) -> String? { codeMap().first { $0.value == code }?.key }

    var hasLocal: Bool { !(host ?? "").isEmpty && !(localKey ?? "").isEmpty }

    // MARK: Air purifier (same layout Exhale sends)

    private var purPower: String? { first(["switch", "switch_1", "power", "switch_power"]) }
    private var isAC3250: Bool { productName.uppercased().contains("AC3250") }

    /// The bridge's purifier entry, or nil if it can't go yet.
    func purifierEntry() -> [String: Any]? {
        guard isPurifier, hasLocal, let key = localKey, key.count == 16, let pc = purPower, let sw = dpID(for: pc) else { return nil }
        var o: [String: Any] = ["id": id, "name": name, "key": key, "ip": host ?? "", "ver": version ?? 3.3, "sw": sw]
        if let c = first(["pm25", "pm25_value", "pm2_5", "pm_25", "pm25_val"]), let dp = dpID(for: c) {
            o["pm"] = dp
            o["pmDiv"] = pow(10, Double(ranges[c]?.scale ?? 0))
        }
        if let m = first(["mode", "work_mode", "fan_mode", "manual_mode"]), let dp = dpID(for: m), let r = ranges[m]?.values,
           let auto = r.first(where: { ["auto", "smart"].contains($0.lowercased()) }),
           let manual = r.first(where: { $0.lowercased() == "manual" }) {
            o["mode"] = dp; o["modeAuto"] = auto; o["modeManual"] = manual
        }
        if isAC3250 {
            // GermGuardian AC3250: data point 4 is fan speed as text "1"..."10", 110 is the display (not in the cloud).
            o["fan"] = "4"; o["fanValues"] = (1...10).map { String($0) }
            o["display"] = "110"; o["displayInverted"] = false; o["keepDisplayOff"] = false
        } else if let f = first(["speed", "fan_speed_enum", "fan_speed", "fan_level"]), let dp = dpID(for: f) {
            if let vals = ranges[f]?.values, !vals.isEmpty { o["fan"] = dp; o["fanValues"] = vals }
            else if let lo = ranges[f]?.min, let hi = ranges[f]?.max, hi > lo, hi - lo <= 20 {
                o["fan"] = dp; o["fanValues"] = Array(Int(lo)...Int(hi))
            }
        }
        if let c = first(["lock", "child_lock"]), let dp = dpID(for: c) { o["lock"] = dp }
        if let c = first(["filter", "filter_life", "filter_days", "filter_left", "filter_life_percent"]), let dp = dpID(for: c) {
            o["filter"] = dp; o["filterMax"] = Int(ranges[c]?.max ?? 100)
        }
        return o
    }

    /// Why it can't go to the bridge, or nil.
    var problem: String? {
        if isPurifier, !(localKey ?? "").isEmpty, purPower.flatMap({ dpID(for: $0) }) == nil, !dpMap.isEmpty {
            return "Keystone can't find its power control."
        }
        if (localKey ?? "").isEmpty { return "Tuya gives no local key for it, so only the cloud can control it (common for Matter devices: add those to Apple Home with their Matter code)." }
        if !isPurifier, powerCode == nil || dpID(for: powerCode!) == nil { return "Keystone can't find its on/off control." }
        if (host ?? "").isEmpty {
            return "No local address yet. Keep the device powered and run local recovery. Missing announcements alone do not prove it is Matter-only."
        }
        return nil
    }

    /// The bridge's light entry (Afterglow's format), or nil if it can't go yet.
    func bridgeEntry() -> [String: Any]? {
        guard !isPurifier, !(localKey ?? "").isEmpty, let pc = powerCode, let sw = dpID(for: pc) else { return nil }
        var d: [String: Any] = ["id": id, "name": name, "key": localKey ?? "", "ip": host ?? "", "ver": version ?? 3.3, "sw": sw]
        if let c = modeCode, let dp = dpID(for: c) { d["mode"] = dp }
        if let c = brightCode, let dp = dpID(for: c) {
            d["bri"] = dp; d["briMin"] = Int(brightRange.0); d["briMax"] = Int(brightRange.1)
        }
        if let c = tempCode, let dp = dpID(for: c) {
            d["ct"] = dp; d["ctMin"] = Int(tempRange.0); d["ctMax"] = Int(tempRange.1)
        }
        if let c = colourCode, let dp = dpID(for: c) { d["col"] = dp; d["colV1"] = isV1 || c == "colour_data" }
        if d["bri"] == nil, d["ct"] == nil, d["col"] == nil {
            d["kind"] = (isLight || exposeAsLight) ? "light" : "switch"
        }
        return d
    }
}

/// The Smart Life devices Keystone knows, which of them are in Apple Home, and sending them to the bridge.
@MainActor
final class HomeDevices: ObservableObject {
    static let shared = HomeDevices()

    @Published var devices: [HomeDevice] = AppGroup.read([HomeDevice].self, "home-devices.json") ?? []
    @Published var busy: String?
    @Published var message: String?
    @Published private(set) var verifiedLAN: Set<String> = []
    @Published var syncFailure: String?  // Selections are local until the bridge acknowledges and verifies them.
    /// Actual Boolean states from Tuya's cloud; never infer power state from a
    /// successful command. These are transient and are not saved to disk.
    @Published private(set) var cloudStates: [String: [String: Bool]] = [:]
    @Published private(set) var cloudPending: Set<String> = []
    @Published private(set) var cloudMessage: [String: String] = [:]
    @Published private(set) var localPending: Set<String> = []
    @Published private(set) var localMessage: [String: String] = [:]

    /// Drive devices directly over the local Wi-Fi without Tuya cloud, using
    /// an authenticated Tuya LAN session. Never silently reroute a failed
    /// local command through the cloud: the user controls that choice.
    func localSwitch(_ id: String, code: String, on: Bool) async {
        let channel = id + "/" + code
        guard let device = devices.first(where: { $0.id == id }),
              device.cloudControlChannels.contains(where: { $0.code == code }),
              !localPending.contains(channel) else { return }
        guard let host = device.host, !host.isEmpty,
              let key = device.localKey, key.utf8.count == 16 else {
            localMessage[channel] = "Local Wi-Fi unavailable: recover this device's IP and local key in Bridge → Devices in Apple Home."
            return
        }
        // Strip outlet numbers must come from actual Tuya DP mappings. Do not
        // guess DP 1 and accidentally toggle a master outlet instead.
        if device.category == "pc" && device.dpMap.isEmpty {
            localMessage[channel] = "Local outlet mapping isn't verified. Refresh Smart Life's DP mapping before using LAN controls."
            return
        }
        guard let dp = device.dpID(for: code), Int(dp) != nil else {
            localMessage[channel] = "No verified local data point for \(code). Cloud backup is separate."
            return
        }
        localPending.insert(channel)
        localMessage[channel] = nil
        defer { localPending.remove(channel) }
        let known = Array(Set(device.codeMap().keys).union([dp]))
        let preferred = device.version ?? 3.3
        let versions = [preferred] + [3.3, 3.4, 3.5].filter { $0 != preferred }
        do {
            let (link, _) = try await LocalLink.detect(
                devId: device.id, host: host, localKey: key, knownDPs: known,
                timeout: 1.8, versions: versions,
                onDPS: { _ in }, onClose: { _ in })
            do {
                let echo = try await link.setConfirmed([dp: .bool(on)], timeout: 0.7)
                // A command ACK isn't proof that the relay actually changed.
                // Prefer an echoed boolean; otherwise query the current state.
                let observed = echo?[dp]?.boolValue
                let verified = observed == nil ? (try? await link.query()[dp]?.boolValue) : observed
                await link.close()
                if let confirmed = verified {
                    cloudStates[id, default: [:]][code] = confirmed
                    localMessage[channel] = confirmed == on ? "Confirmed directly over local Wi-Fi." :
                        "Device replied locally but did not confirm the requested state."
                } else {
                    localMessage[channel] = "Sent directly over local Wi-Fi; device state not yet confirmed."
                }
            } catch {
                await link.close()
                throw error
            }
        } catch {
            localMessage[channel] = "Local Wi-Fi failed at \(host):6668: \(error.localizedDescription). Cloud backup was not used."
        }
    }
    @Published private(set) var cloudLastChecked: Date?
    @Published private(set) var cloudRefreshError: String?
    private var cloudRefreshing = false

    /// Cloud state is a separate control path from the ESP32. Keep the Home
    /// dashboard's buttons updated, but do not poll Tuya on every bridge tick.
    func refreshCloudStates(_ token: TuyaToken, force: Bool = false) async {
        guard !cloudRefreshing else { return }
        if !force, let last = cloudLastChecked, Date().timeIntervalSince(last) < 60 { return }
        cloudRefreshing = true
        defer { cloudRefreshing = false }
        do {
            let raw = try await TuyaClient(token: TuyaToken.stored ?? token).allDevicesRaw()
            var states: [String: [String: Bool]] = [:]
            var online: [String: Bool] = [:]
            for item in raw {
                guard let id = item["id"] as? String else { continue }
                states[id] = Self.booleanStatuses(item)
                if let connected = item["online"] as? Bool { online[id] = connected }
            }
            cloudStates = states
            for i in devices.indices {
                if let connected = online[devices[i].id] { devices[i].online = connected }
            }
            cloudLastChecked = .now
            cloudRefreshError = nil
        } catch {
            cloudRefreshError = "Tuya status refresh failed: \(error.localizedDescription)"
            // Old values are still visible but are clearly marked as cached.
        }
    }

    private static func booleanStatuses(_ raw: [String: Any]) -> [String: Bool] {
        var out: [String: Bool] = [:]
        if let statuses = raw["status"] as? [[String: Any]] {
            for entry in statuses {
                guard let code = entry["code"] as? String,
                      let num = entry["value"] as? NSNumber,
                      CFGetTypeID(num) == CFBooleanGetTypeID() else { continue }
                out[code] = num.boolValue
            }
        } else if let statuses = raw["status"] as? [String: Any] {
            for (code, value) in statuses {
                guard let num = value as? NSNumber,
                      CFGetTypeID(num) == CFBooleanGetTypeID() else { continue }
                out[code] = num.boolValue
            }
        }
        return out
    }

    /// Submit a cloud command through the saved QR session. Afterward query
    /// the cloud again; a 200 response alone never updates displayed state.
    func cloudSwitch(_ id: String, code: String, on: Bool, token: TuyaToken) async {
        let key = id + "/" + code
        guard let device = devices.first(where: { $0.id == id }),
              device.online, device.cloudControlChannels.contains(where: { $0.code == code }),
              !cloudPending.contains(key) else { return }
        cloudPending.insert(key)
        cloudMessage[key] = nil
        defer { cloudPending.remove(key) }
        let client = TuyaClient(token: TuyaToken.stored ?? token)
        do {
            try await client.sendCloudSwitch(deviceID: id, code: code, on: on)
            try? await Task.sleep(nanoseconds: 1_250_000_000)
            let raw = try await client.allDevicesRaw()
            guard let current = raw.first(where: { ($0["id"] as? String) == id }) else {
                cloudMessage[key] = "Sent to Tuya; device status unavailable."
                return
            }
            let states = Self.booleanStatuses(current)
            if !states.isEmpty { cloudStates[id] = states }
            cloudLastChecked = .now
            if let actual = states[code], actual == on {
                cloudMessage[key] = nil
            } else {
                cloudMessage[key] = "Tuya accepted command; new state not confirmed."
            }
        } catch {
            cloudMessage[key] = error.localizedDescription
        }
    }

    private func save() { AppGroup.write(devices, "home-devices.json") }

    /// Pulls the device list from Smart Life, keeping what Keystone already learned (addresses, choices).
    func refresh(_ token: TuyaToken) async {
        busy = "Reading your Smart Life devices…"
        defer { busy = nil }
        let client = TuyaClient(token: token)
        do {
            let rawDevices = try await client.allDevicesRaw()
            let fresh = rawDevices.compactMap(HomeDevice.parse).filter(\.supported)
            // Re-pairing can rotate a Tuya local key even when its display name
            // and IP stay the same. The home-device list sometimes omits local_key,
            // so read the authenticated per-device detail rather than recycling
            // cached keys indefinitely. Never replace a known key with a failed
            // or empty cloud lookup.
            let candidates = fresh.filter { d in
                d.online && (d.localKey?.utf8.count != 16 ||
                    devices.contains(where: { $0.id == d.id && ($0.inHome || $0.host != nil) }))
            }
            let freshKeys = await withTaskGroup(of: (String, String?).self,
                                                returning: [String: String].self) { group in
                for d in candidates {
                    group.addTask {
                        let key = try? await client.device(id: d.id)?.localKey
                        return (d.id, key?.utf8.count == 16 ? key : nil)
                    }
                }
                var result: [String: String] = [:]
                for await (id, key) in group { if let key { result[id] = key } }
                return result
            }
            var merged: [HomeDevice] = []
            for var d in fresh {
                if let verifiedCloudKey = freshKeys[d.id] {
                    d.localKey = verifiedCloudKey
                }
                if let old = devices.first(where: { $0.id == d.id }) {
                    d.host = old.host; d.version = old.version; d.inHome = old.inHome
                    d.homeAsLight = old.homeAsLight
                    d.ranges = old.ranges; d.dpMap = old.dpMap
                    if d.localKey == nil { d.localKey = old.localKey }
                    if d.localKey != old.localKey { d.version = nil; verifiedLAN.remove(d.id) }   // re-paired: the key changed
                }
                merged.append(d)
            }
            let need = merged.filter { $0.dpMap.isEmpty || $0.ranges.isEmpty }.map(\.id)
            let extra = await withTaskGroup(of: (String, [String: TuyaRange], [String: String]).self) { g in
                for id in need {
                    g.addTask {
                        let r = (try? await client.specRanges(id: id)) ?? [:]
                        let m = (try? await client.dpCodes(id: id)) ?? [:]
                        return (id, r, m)
                    }
                }
                var out: [String: ([String: TuyaRange], [String: String])] = [:]
                for await x in g { out[x.0] = (x.1, x.2) }
                return out
            }
            for i in merged.indices {
                if let e = extra[merged[i].id] {
                    if !e.0.isEmpty { merged[i].ranges = e.0 }
                    if !e.1.isEmpty { merged[i].dpMap = e.1 }
                }
            }
            let freshIDs = Set(merged.map(\.id))
            for var old in devices where old.inHome && !freshIDs.contains(old.id) {
                old.online = false; verifiedLAN.remove(old.id); merged.append(old)
            }
            devices = merged.sorted { ($0.isLight ? 0 : 1, $0.name) < ($1.isLight ? 0 : 1, $1.name) }
            cloudStates = Dictionary(uniqueKeysWithValues: rawDevices.compactMap { raw in
                guard let id = raw["id"] as? String else { return nil }
                return (id, Self.booleanStatuses(raw))
            })
            cloudLastChecked = .now
            cloudRefreshError = nil
            save()
        } catch {
            message = error.localizedDescription
        }
    }

    /// Finds addresses on the Wi-Fi: known addresses first, then a scan of port 6668 matched by key.
    /// Addresses the bridge heard Tuya devices announce (firmware 1.11.1+): id -> (ip, protocol version).
    func bridgeHeard(_ link: BridgeLink, listen: Bool = false) async -> [String: (String, Double?)] {
        guard let url = BridgeAPI.url(link.host, link.port, listen ? "/api/tuya/seen?listen=1" : "/api/tuya/seen") else { return [:] }
        var request = URLRequest(url: url)
        request.timeoutInterval = 5
        request.cachePolicy = .reloadIgnoringLocalCacheData
        request.setValue(link.token, forHTTPHeaderField: "X-Device-Token")
        guard let (data, response) = try? await URLSession.shared.data(for: request),
              (response as? HTTPURLResponse)?.statusCode == 200,
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else { return [:] }
        var out: [String: (String, Double?)] = [:]
        for d in obj["devices"] as? [[String: Any]] ?? [] {
            if let id = d["id"] as? String, let ip = d["ip"] as? String, let age = d["ago"] as? Int, age <= 60 { out[id] = (ip, (d["ver"] as? String).flatMap(Double.init)) }
        }
        return out
    }

    func find(_ ids: [String]? = nil, link: BridgeLink = .stored) async {
        let targets = devices.filter { (ids == nil || ids!.contains($0.id)) && $0.online && ($0.localKey ?? "").utf8.count == 16 }
        verifiedLAN.subtract(devices.filter { ids == nil || ids!.contains($0.id) }.map(\.id))
        guard !targets.isEmpty else { return }
        busy = "Asking the bridge which devices it has heard…"
        defer { busy = nil }
        var hits: [String: (String, Double)] = [:]
        var left = targets
        // The bridge hears every Tuya device announce its address; that's the reliable way.
        // 1.11.3+ listens in short windows: ask it to listen, give it time, then read what it heard.
        var heard = await bridgeHeard(link, listen: true)
        if targets.contains(where: { heard[$0.id] == nil }) {
            busy = "The bridge is listening for your devices (about 15 s)…"
            try? await Task.sleep(nanoseconds: 15_000_000_000)
            heard.merge(await bridgeHeard(link)) { _, new in new }
        }
        busy = "Verifying device addresses and local keys…"
        for d in targets {
            var candidates: [(String, Double?)] = []
            if let h = heard[d.id] { candidates.append(h) }
            if let h = d.host, !candidates.contains(where: { $0.0 == h }) { candidates.append((h, d.version)) }
            for (host, preferred) in candidates {
                let versions: [Double] = (preferred.map { [$0] } ?? []) + [3.3, 3.4, 3.5].filter { Optional($0) != preferred }
                if let v = await Self.probe(d, host: host, versions: versions) {
                    hits[d.id] = (host, v); left.removeAll { $0.id == d.id }; break
                }
            }
        }
        guard !left.isEmpty, LocalScan.wifiAddress() != nil else { apply(hits, targets: targets, left: left); return }
        if !left.isEmpty {
            let hosts = await LocalScan.openHosts { done in
                Task { @MainActor in HomeDevices.shared.busy = "Scanning Wi-Fi… \(Int(Double(done) / 253 * 100))%" }
            }
            let taken = Set(hits.values.map(\.0)).union(devices.compactMap(\.host).filter { h in !left.contains { $0.host == h } })
            let open = hosts.filter { !taken.contains($0) }
            busy = "Matching \(left.count) device\(left.count == 1 ? "" : "s") to \(open.count) address\(open.count == 1 ? "" : "es")…"
            let pool = Pool(left)
            await withTaskGroup(of: Void.self) { g in
                for host in open {
                    g.addTask {
                        for versions in [[3.4, 3.5], [3.3]] {
                            for d in await pool.remaining() {
                                if let v = await HomeDevices.probe(d, host: host, versions: versions) {
                                    await pool.matched(d.id, host, v); return
                                }
                            }
                        }
                    }
                }
            }
            for (id, h) in await pool.hits { hits[id] = h }
        }
        apply(hits, targets: targets, left: left)
    }

    private func apply(_ hits: [String: (String, Double)], targets: [HomeDevice], left: [HomeDevice]) {
        verifiedLAN.formUnion(hits.keys)
        for i in devices.indices {
            if let h = hits[devices[i].id] { devices[i].host = h.0; devices[i].version = h.1 }
            // A missed discovery window is not proof that a working device moved.
            // Preserve its last known address instead of wiping a valid saved setup.
        }
        save()
    }

    nonisolated static func probe(_ d: HomeDevice, host: String, versions: [Double]) async -> Double? {
        guard let key = d.localKey else { return nil }
        guard let r = try? await LocalLink.detect(devId: d.id, host: host, localKey: key, knownDPs: Array(d.codeMap().keys),
                                                  timeout: 1.6, versions: versions, onDPS: { _ in }, onClose: { _ in }) else { return nil }
        let v = r.0.version, dps = r.1
        await r.0.close()
        return v >= 3.4 || !dps.isEmpty ? v : nil   // 3.4+ proves the key in the handshake; 3.3 needs real data
    }

    /// Changes only the HomeKit service, not the device's actual Tuya category or data points.
    func setHomeAsLight(_ id: String, _ on: Bool, link: BridgeLink) async -> String {
        guard let i = devices.firstIndex(where: { $0.id == id }), devices[i].canExposeAsLight else {
            return "This device is not an eligible single-channel wall switch."
        }
        devices[i].homeAsLight = on
        save()
        guard devices[i].inHome else {
            return "Saved. Enable this switch in Apple Home on this screen to publish the selected type."
        }
        await find([id], link: link)
        return await repairLights(link, ids: [id])
    }

    /// Turns a device's Apple Home tile on or off, then sends the list to the bridge.
    func setInHome(_ id: String, _ on: Bool, link: BridgeLink) async -> String {
        guard let i = devices.firstIndex(where: { $0.id == id }) else { return "" }
        devices[i].inHome = on
        if on && devices[i].isPurifier {   // the bridge has room for one purifier
            for j in devices.indices where j != i && devices[j].isPurifier { devices[j].inHome = false }
        }
        save()
        if on { await find([id], link: link) }
        let r: String
        if devices[i].isPurifier { r = await pushPurifier(link, requireVerified: on) }
        else if on { r = await repairLights(link, ids: [id]) }
        else { r = await repairLights(link, ids: [], remove: [id]) }
        if let failure = syncFailure { return failure }
        if on, let d = devices.first(where: { $0.id == id }), let why = d.problem {
            return "\(d.name) can't go to Apple Home yet: \(why)"
        }
        return r
    }

    /// Merge verified configurations without removing offline or unselected accessories.
    func repairLights(_ link: BridgeLink, ids: Set<String>? = nil, remove: [String] = []) async -> String {
        let selected = devices.filter { $0.inHome && !$0.isPurifier && (ids == nil || ids!.contains($0.id)) }
        let ready = selected.filter { verifiedLAN.contains($0.id) && $0.bridgeEntry() != nil }
        let deferred = selected.filter { d in !ready.contains(where: { $0.id == d.id }) }.map(\.name)
        let entries = ready.compactMap { $0.bridgeEntry() }
        guard !entries.isEmpty || !remove.isEmpty else {
            syncFailure = "No selected light or switch passed a local handshake. Existing accessories retained."
            return syncFailure!
        }
        do {
            let response = try await BridgeAPI.postLocal("/api/ks/repair", ["lights": entries, "remove": remove], link, timeout: 20)
            guard response["updated"] as? Int == entries.count else { throw BridgeError.message("Bridge did not acknowledge every update.") }
            let wanted = Set(ready.map(\.id))
            let lights = Set(ready.filter(\.exposeAsLight).map(\.id))
            let restarting = response["restart"] as? Bool == true
            for attempt in 0..<(restarting ? 18 : 5) {
                if attempt > 0 || restarting { try? await Task.sleep(nanoseconds: 2_000_000_000) }
                if let info = try? await BridgeAPI.info(host: link.host, port: link.port, timeout: 4) {
                    let actual = Set((info.lights ?? []).filter { $0.ks == true }.map(\.id))
                    let types = Set((info.lights ?? []).filter { $0.homeKind == "light" }.map(\.id))
                    if wanted.isSubset(of: actual) && Set(remove).isDisjoint(with: actual) && lights.isSubset(of: types) {
                        syncFailure = nil
                        let live = (info.lights ?? []).filter { wanted.contains($0.id) && $0.ok == true }.count
                        let tail = deferred.isEmpty ? "" : " Deferred (unchanged): " + deferred.joined(separator: ", ") + "."
                        return "Updated \(wanted.count) configurations; removed \(remove.count) requested Keystone entries; bridge reports \(live) responding.\(tail)"
                    }
                }
            }
            throw BridgeError.message("Configuration accepted but not confirmed after update.")
        } catch {
            syncFailure = "Local repair not confirmed: \(error.localizedDescription). Requires firmware 1.11.16 or newer."
            return syncFailure!
        }
    }

    /// Only claim a send after the local bridge has accepted the entire selection
    /// AND its status reflects the resulting Keystone accessory list.
    @discardableResult
    func push(_ link: BridgeLink) async -> String {
        let chosen = devices.filter { $0.inHome && !$0.isPurifier }
        let unready = chosen.filter { !$0.hasLocal || $0.bridgeEntry() == nil }
        guard unready.isEmpty else {
            let names = unready.map(\.name).joined(separator: ", ")
            let error = "Not sent: \(names) needs a reachable local IP, a valid Tuya key and an on/off data point. Existing Apple Home accessories were left unchanged."
            syncFailure = error
            return error
        }
        let entries = chosen.compactMap { $0.bridgeEntry() }
        do {
            let r = try await BridgeAPI.postLocal("/api/ks/lights", ["lights": entries], link, timeout: 12)
            guard (r["count"] as? Int) == entries.count else {
                throw BridgeError.message("The bridge acknowledged a different number of devices; its accessory list has not been verified.")
            }
            let wanted = Set(chosen.map(\.id))
            let restarting = (r["restart"] as? Bool) == true
            let mustBeLight = Set(chosen.filter(\.exposeAsLight).map(\.id))
            var verified = false
            var confirmedIDs = false
            for attempt in 0..<(restarting ? 18 : 4) {
                if attempt > 0 || restarting { try? await Task.sleep(nanoseconds: 2_000_000_000) }
                if let info = try? await BridgeAPI.info(host: link.host, port: link.port, timeout: 3) {
                    let actual = Set((info.lights ?? []).filter { $0.ks == true }.map(\.id))
                    if actual == wanted {
                        confirmedIDs = true
                        let confirmedLights = Set((info.lights ?? []).filter { $0.homeKind == "light" }.map(\.id))
                        if mustBeLight.isSubset(of: confirmedLights) { verified = true; break }
                        // An older firmware cannot report the service type. Do not claim it is a light.
                        if (info.lights ?? []).allSatisfy({ $0.homeKind == nil }) { break }
                    }
                }
            }
            guard verified else {
                if confirmedIDs && !mustBeLight.isEmpty {
                    throw BridgeError.message("Devices are on the bridge, but the selected HomeKit LightBulb type was not confirmed. Update Keystone firmware and check the service type before testing Siri.")
                }
                throw BridgeError.message("The bridge accepted the update but did not confirm the accessory list after restarting. Do not send it again until the bridge is reachable.")
            }
            syncFailure = nil
            return "Confirmed \(wanted.count) Keystone device(s) on the bridge. Open Apple Home to check their response."
        } catch {
            syncFailure = "Apple Home send not confirmed: \(error.localizedDescription)"
            return syncFailure!
        }
    }
}

extension HomeDevices {
    /// Every light, switch and plug, plus the first purifier, into Apple Home in one go.
    func addAll(link: BridgeLink) async -> String {
        var purifierTaken = false
        for i in devices.indices where !(devices[i].localKey ?? "").isEmpty {
            if devices[i].isPurifier {
                devices[i].inHome = !purifierTaken
                purifierTaken = true
            } else {
                devices[i].inHome = true
            }
        }
        save()
        let selected = devices.filter { $0.inHome }.map(\.id)
        await find(selected, link: link)
        let lightsResult = await repairLights(link)
        let lightsFailure = syncFailure
        var purifierResult: String?
        var purifierFailure: String?
        if purifierTaken {
            purifierResult = await pushPurifier(link, requireVerified: true)
            purifierFailure = syncFailure
        }
        let failures = [lightsFailure, purifierFailure].compactMap { $0 }
        if !failures.isEmpty {
            syncFailure = failures.joined(separator: " ")
            return syncFailure!
        }
        let stuck = devices.filter { $0.inHome && $0.problem != nil }.map(\.name)
        let ok = [lightsResult, purifierResult].compactMap { $0 }.joined(separator: " ")
        return stuck.isEmpty ? ok : "\(ok) Still awaiting usable local addresses: \(stuck.joined(separator: ", "))."
    }

    /// Sends the chosen purifier, or removes it from Home when none is chosen (that also removes one Exhale sent).
    @discardableResult
    func pushPurifier(_ link: BridgeLink, requireVerified: Bool = false) async -> String {
        var body: [String: Any] = ["utcOffset": TimeZone.current.secondsFromGMT()]
        if let p = devices.first(where: { $0.isPurifier && $0.inHome }) {
            guard (!requireVerified || verifiedLAN.contains(p.id)), let e = p.purifierEntry() else {
                syncFailure = "Purifier handshake or mapping not verified; existing purifier retained."
                return syncFailure!
            }
            body["purifier"] = e
        } else if requireVerified { return "No purifier selected; existing configuration retained." }
        do {
            let r = try await BridgeAPI.postLocal("/api/dev/config?app=exhale", body, link, timeout: 12)
            syncFailure = nil
            return (r["restart"] as? Bool) == true
                ? "The purifier configuration was accepted; the bridge is restarting. Check Apple Home afterward."
                : "Purifier configuration accepted by the bridge. Check Apple Home for its response."
        } catch {
            syncFailure = "Purifier send not confirmed: \(error.localizedDescription)"
            return syncFailure!
        }
    }
}

private actor Pool {
    private var left: [HomeDevice]
    private(set) var hits: [String: (String, Double)] = [:]
    init(_ l: [HomeDevice]) { left = l }
    func remaining() -> [HomeDevice] { left }
    func matched(_ id: String, _ host: String, _ v: Double) {
        left.removeAll { $0.id == id }
        hits[id] = (host, v)
    }
}
