import UIKit
import SwiftUI

struct BridgeView: View {
    @EnvironmentObject var store: Store
    @Binding var showStripSetup: Bool
    @State private var name = ""
    @State private var confirm: Confirm?

    enum Confirm: String, Identifiable {
        case restart, wifi, govee, forget
        var id: String { rawValue }
    }

    var body: some View {
        NavigationStack {
            Form {
                if let i = store.info {
                    Section {
                        TextField("Name", text: $name)
                            .onAppear { if name.isEmpty { name = i.displayName } }
                        if name.trimmingCharacters(in: .whitespaces) != i.displayName && !name.isEmpty {
                            Button("Rename") {
                                Task { await store.admin("rename", ["name": name.trimmingCharacters(in: .whitespaces)], done: "Renamed.") }
                            }
                        }
                    } header: {
                        Text("Name in Apple Home")
                    } footer: {
                        Text("Renaming restarts the bridge. Your Home setup, rooms and automations stay.")
                    }

                    Section {
                        NavigationLink {
                            HomeDevicesView().environmentObject(store)
                        } label: {
                            Label("Devices in Apple Home", systemImage: "house")
                        }
                    } footer: {
                        Text("Put your Smart Life lights, switches and plugs in Apple Home from here, without Afterglow.")
                    }

                    Section {
                        LabeledContent("Firmware", value: "\(i.version ?? "?")\(i.build.map { " · build \($0)" } ?? "")")
                        if store.updateAvailable, let l = store.latest {
                            Button { Task { await store.installUpdate() } } label: {
                                Label("Update to build \(l.build)", systemImage: "arrow.down.circle.fill")
                            }
                            .disabled(store.updateRunning)
                        } else if store.latest != nil {
                            LabeledContent("Updates", value: "Up to date")
                        }
                        if let progress = store.firmwareProgress {
                            FirmwareProgressView(progress: progress, running: store.updateRunning)
                        } else if let u = store.updating {
                            Text(u).font(.footnote).foregroundStyle(.secondary)
                        }
                        if let o = i.remoteOta {
                            LabeledContent("Internet OTA", value: o.supported == true ? (o.state ?? "Ready") : "Not supported")
                            if let error = o.error, !error.isEmpty {
                                Text(error).font(.footnote).foregroundStyle(.secondary)
                            }
                        }
                        Button("Check for updates") { Task { await store.checkFirmware() } }
                    } header: {
                        Text("Firmware")
                    } footer: {
                        Text("At home, firmware uploads over Wi-Fi. Away from home, firmware 1.11.9+ can fetch a verified release from GitHub via HTTPS after an encrypted relay command. Home pairing and settings are preserved.")
                    }

                    Section {
                        if let r = i.remote {
                            Toggle("Reach the bridge from anywhere", isOn: Binding(
                                get: { r.on ?? false },
                                set: { v in Task { await store.setRemote(on: v) } }))
                                .disabled(store.viaRelay)
                            LabeledContent("Relay", value: r.on == true ? (r.connected == true ? "Connected\(r.broker.map { " (\($0))" } ?? "")" : (r.error ?? "Connecting…")) : "Off")
                            if let h = r.heard {
                                LabeledContent("Requests from away", value: "\(h) heard · \(r.served ?? 0) answered")
                                if (r.badKey ?? 0) > 0 { LabeledContent("Wrong key", value: "\(r.badKey!) (tap Pair again at home)") }
                                if (r.tooBig ?? 0) > 0 { LabeledContent("Replies too big", value: "\(r.tooBig!)") }
                                if let b = r.replyBytes, b > 0 {
                                    LabeledContent("Last answer", value: "\(b / 1024 > 0 ? "\(b / 1024) KB" : "\(b) bytes") in \(r.replyMs ?? 0) ms")
                                }
                            }
                            if let bid = r.id {
                                let pid = store.relay?.id ?? "none"
                                LabeledContent("Channel", value: bid == pid ? "\(bid.prefix(6))… (matches)" : "bridge \(bid.prefix(6))…, phone \(pid.prefix(6))…")
                                if bid != pid && !store.viaRelay {
                                    Button("Get the bridge's current key") { Task { await store.fetchRelay(); await store.refresh() } }
                                }
                            }
                            Button("Test remote access") { Task { await store.testRelay() } }
                            if let t = store.relayTest { Text(t).font(.footnote).foregroundStyle(.secondary) }
                            LabeledContent("This phone", value: store.relay?.on == true ? (store.viaRelay ? "Using it now" : "Ready for when you're away") : "Not set up")
                            if !store.viaRelay {
                                Button("New key (logs out other phones)") { Task { await store.setRemote(rotate: true) } }
                            }
                        } else {
                            Text("Update the firmware to 1.6 or newer for remote access.").foregroundStyle(.secondary)
                        }
                    } header: {
                        Text("Remote access")
                    } footer: {
                        Text("Away from home, Keystone talks to the bridge through a public MQTT relay. Everything is encrypted end to end with a key that never leaves your home Wi-Fi, so the relay only sees noise. With internet OTA on the bridge, updates work remotely too.")
                    }

                    Section {
                        NavigationLink {
                            StripSetupView().environmentObject(store)
                        } label: {
                            LabeledContent {
                                Text(i.strip?.configured == true ? "\(i.strip?.outlets?.count ?? 0) outlets" : "Not set up")
                            } label: {
                                Label(i.strip?.configured == true ? (i.strip?.name ?? "Power strip") : "Add a power strip", systemImage: "poweroutlet.strip")
                            }
                        }
                    } header: { Text("Power strip") } footer: {
                        Text("A Tuya / Smart Life Wi-Fi strip: sign in to Smart Life once, tap the strip, and the bridge finds it on your Wi-Fi. Each outlet shows up in Apple Home and on Keystone's home screen, controlled locally.")
                    }

                    if let f = i.features {
                        Section {
                            Toggle("AC (ConnectLife cloud)", isOn: Binding(get: { f.ac ?? true },
                                set: { v in Task { await store.admin("features", ["ac": v], done: v ? "AC on." : "AC off: its memory is free.") } }))
                            Toggle("Camera (Vicohome cloud)", isOn: Binding(get: { f.cam ?? true },
                                set: { v in Task { await store.admin("features", ["cam": v], done: v ? "Camera on." : "Camera off: its memory is free.") } }))
                        } header: { Text("Cloud devices on the bridge") } footer: {
                            Text("Each one needs about 50 KB of the bridge's memory while it talks to its cloud. Turn off what you don't need right now so the rest (and remote access) run smoothly. Their apps still work on their own.")
                        }

                        if f.lights != nil {
                            Section {
                                deviceToggle("Lights and switches (Afterglow)", "lights", f.lights)
                                deviceToggle("TV (Afterglow)", "tv", f.tv)
                                deviceToggle("Sound bar (Subwave)", "bar", f.bar)
                                deviceToggle("Air purifier (Exhale)", "purifier", f.purifier)
                                deviceToggle("IR remotes (Redshift)", "ir", f.ir)
                                deviceToggle("Power strip", "strip", f.strip)
                                deviceToggle("Router", "router", f.router)
                                deviceToggle("Govee thermometer (Bluetooth)", "govee", f.govee)
                            } header: { Text("Devices on the bridge") } footer: {
                                Text("Off: the bridge stops talking to it and drops it from Apple Home, so its memory is free. Its settings are kept, and turning it back on brings it back. Each change restarts the bridge (about 20 s). Apple Home forgets the tile's room and automations while it's off. The device's own app keeps working.")
                            }
                        }
                    }

                    if let b = i.boot {
                        Section {
                            LabeledContent("Last start", value: (b.reason ?? "?").capitalized)
                            if let c = b.crashes, c > 0 { LabeledContent("Crashes in a row", value: "\(c)") }
                            if let h = i.heap { LabeledContent("Free memory", value: "\(h / 1024) KB") }
                            if let m = b.minHeap { LabeledContent("Lowest since start", value: "\(m / 1024) KB") }
                            if let s = b.heapStart, let a = b.heapAfterHome, s > a {
                                LabeledContent("Apple Home accessories use", value: "\((s - a) / 1024) KB")
                            }
                            if let f = b.btFreed, f > 0 { LabeledContent("Freed at boot", value: "\(f / 1024) KB") }
                            if let s = b.heapStart { LabeledContent("Free before Apple Home", value: "\(s / 1024) KB") }
                            if let d = b.during, !d.isEmpty {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Last crash during").font(.subheadline)
                                    Text(d).font(.caption.monospaced()).foregroundStyle(.secondary).textSelection(.enabled)
                                }
                            }
                            if let blk = i.heapBlock { LabeledContent("Largest free block", value: "\(blk / 1024) KB") }
                            if b.safeMode == true {
                                Button("Restart in normal mode") { Task { await store.admin("normal", done: "Restarting normally.") } }
                            }
                        } header: {
                            Text("Health")
                        } footer: {
                            Text(b.safeMode == true
                                 ? "Safe mode: the bridge crashed twice in a row, so the AC and remote access are paused. Lights and Home still work. If it lands back here after restarting, send these numbers."
                                 : "Free memory under about 40 KB, or a crash as the last start, points to a problem.")
                        }
                    }

                    if let hap = i.homekit {
                        Section {
                            LabeledContent("Secure HomeKit link", value: hap.connected == true ? "Connected" : (hap.status ?? "Checking"))
                            if let seconds = hap.statusSeconds, hap.connected != true {
                                LabeledContent("In this state", value: "\(seconds / 60) min")
                            }
                            if let n = hap.recoveries, n > 0 {
                                LabeledContent("Automatic recoveries", value: "\(n)")
                            }
                            if let cause = hap.lastRecovery, !cause.isEmpty {
                                Text("Last recovery: \(cause)")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                            if let drops = hap.wifiDrops {
                                LabeledContent("Wi-Fi drops this boot", value: "\(drops)")
                            }
                            if let reconnects = hap.wifiReconnects, reconnects > 0 {
                                LabeledContent("Wi-Fi reconnects", value: "\(reconnects)")
                            }
                            if hap.recoveryUsedThisOutage == true {
                                Text("Automatic recovery already attempted for this outage; repeated restarts are suppressed.")
                                    .font(.footnote).foregroundStyle(.secondary)
                            }
                        } header: { Text("Apple Home connection") } footer: {
                            Text("If Keystone works while Apple Home says No Response, this section distinguishes a lost secure HomeKit session from Wi-Fi or low-memory failures. Recovery preserves existing pairing and accessories.")
                        }
                    }

                    Section("Network") {
                        LabeledContent("Wi-Fi", value: i.ssid ?? "–")
                        LabeledContent("Signal", value: Fmt.signal(i.rssi).text)
                        LabeledContent("Address", value: i.ip ?? store.link.host)
                        LabeledContent("Up", value: Fmt.uptime(i.uptime))
                        LabeledContent("Chip", value: (i.chip ?? "?").uppercased())
                    }

                    Section {
                        pairingRow("Afterglow", "lights, TV", i.paired?.afterglow, app: "afterglow")
                        pairingRow("Subwave", "sound bar", i.paired?.subwave, app: "subwave")
                        pairingRow("Exhale", "air purifier", i.paired?.exhale, app: "exhale")
                        pairingRow("Redshift", "IR remotes", i.paired?.redshift, app: "redshift")
                        pairingRow("Equinox", "air conditioner", i.paired?.equinox, app: "equinox")
                        if let n = i.paired?.nightjar { pairingRow("Nightjar", "camera", n, app: "nightjar") }
                        if let s = i.paired?.socket { pairingRow("Socket", "power strip", s, app: "socket") }
                    } header: {
                        Text("Apps paired with the bridge")
                    } footer: {
                        Text("Reset one if you reinstalled that app and it can't pair again. What it already put in Home stays.")
                    }

                    if let list = i.phones?["keystone"], !list.isEmpty {
                        Section {
                            ForEach(list, id: \.slot) { p in
                                HStack {
                                    VStack(alignment: .leading) {
                                        Text(p.name?.isEmpty == false ? p.name! : "Phone \(p.slot + 1)")
                                        if p.me == true { Text("This phone").font(.caption).foregroundStyle(.secondary) }
                                    }
                                    Spacer()
                                    if p.me != true {
                                        Button("Forget") {
                                            Task { await store.admin("resetPairing", ["app": "keystone", "slot": p.slot], done: "That phone was forgotten.") }
                                        }
                                        .buttonStyle(.bordered).font(.caption)
                                    }
                                }
                            }
                        } header: {
                            Text("Phones using Keystone (\(list.count) of 4)")
                        } footer: {
                            Text("Each phone pairs on its own, so a new phone doesn't log out the others. To remove this phone, use Forget this bridge below.")
                        }
                    }

                    if i.govee != nil {
                        Section {
                            LabeledContent("Thermometer", value: i.govee?.name ?? "not picked yet")
                            if let g = i.govee {
                                if let source = g.source {
                                    let label = source == "equinox" ? "Equinox iPhone" :
                                                source == "dewpoint" ? "DewPoint iPhone" :
                                                source == "localBLE" ? "Keystone Bluetooth" :
                                                source == "stale" ? "Stale" : source
                                    LabeledContent("Reading source", value: label)
                                }
                                if let count = g.feedPackets {
                                    LabeledContent("Phone readings accepted", value: "\(count)")
                                }
                                if let active = g.feedActive {
                                    LabeledContent("Phone feed", value: active ? "Fresh" : "Not active")
                                }
                                if let age = g.feedAge {
                                    LabeledContent("Last iPhone feed", value: age >= 0 ? "\(age) s ago" : "Never received")
                                }
                                if let rejected = g.feedRejected {
                                    LabeledContent("Rejected feed packets", value: "\(rejected)")
                                }
                                if let deferred = g.feedDeferred, deferred > 0 {
                                    LabeledContent("DewPoint packets deferred", value: "\(deferred) (Equinox preferred)")
                                }
                                if let host = g.feedHost, !host.isEmpty {
                                    LabeledContent("Last feeder (LAN)", value: host)
                                }
                                if let n = g.lowMem { LabeledContent("BLE blocked by RAM", value: "\(n) attempts") }
                                if let n = g.borrowedRelay { LabeledContent("Relay memory borrowed", value: "\(n) times") }
                                if let n = g.bursts, let h = g.burstsHeard { LabeledContent("BLE scans with data", value: "\(h) / \(n)") }
                                if let m = g.lastSkippedFree, let b = g.lastSkippedBlock {
                                    LabeledContent("RAM at last rejected scan", value: "\(m / 1024) KB free, \(b / 1024) KB block")
                                }
                            }
                            Button("Pick a different Govee sensor") { confirm = .govee }
                        } footer: {
                            Text("Equinox is the preferred sensor feed, then DewPoint, then Keystone's BLE scanner. Equinox/DewPoint must be receiving fresh Govee Bluetooth broadcasts and be on the same trusted Wi-Fi as Keystone. iOS may suspend scanning in the background. If the accepted count is zero, check the iPhone feed before retrying the memory-limited bridge BLE scanner. Picking another sensor restarts the bridge.")
                        }
                    }

                    Section {
                        Button("Restart the bridge") { confirm = .restart }
                        Button("Change Wi-Fi network", role: .destructive) { confirm = .wifi }
                    } footer: {
                        Text("Changing Wi-Fi puts the bridge into setup: join Keystone-Setup, then open 192.168.4.1 if needed. Apple Home and app pairings stay.")
                    }
                } else {
                    Section {
                        Text("Waiting for the bridge…").foregroundStyle(.secondary)
                        if let e = store.lastError { Text(e).font(.caption).foregroundStyle(.secondary) }
                        LabeledContent("Remote access on this phone", value: store.relay?.on == true ? "Set up" : "Not set up")
                    }
                }
                Section {
                    Text("On bridge firmware 1.11.15 or newer, hold the physical BOOT button for five seconds while the bridge is running, then release. A short press only wakes the display. Join Keystone-Setup in iPhone Wi-Fi settings, then open 192.168.4.1 if the setup page does not appear. Enter your new 2.4 GHz Wi-Fi password; leave the Apple Home code blank. Older firmware uses BOOT to clear app pairings, so update first.")
                        .font(.footnote)
                } header: { Text("Offline Wi-Fi recovery") }

                Section {
                    let log = NetLog.lines.suffix(40).joined(separator: "\n")
                    Text(log.isEmpty ? "Nothing yet." : log).font(.caption2.monospaced()).textSelection(.enabled)
                    Button("Copy diagnostics") {
                        UIPasteboard.general.string = "Keystone \(AppGroup.version)\nLink \(store.link.host):\(store.link.port)\nRelay \(store.relay?.id ?? "none") on=\(store.relay?.on ?? false)\n\n" + NetLog.lines.joined(separator: "\n")
                        store.show("Copied. Paste it in the chat.")
                    }
                    ShareLink("Share diagnostics", item: "Keystone \(AppGroup.version)\nLink \(store.link.host):\(store.link.port)\nRelay \(store.relay?.id ?? "none") on=\(store.relay?.on ?? false)\n\n" + NetLog.lines.joined(separator: "\n"))
                } header: { Text("Diagnostics (what Keystone tried)") }

                Section {
                    LabeledContent("Keystone talks to", value: "\(store.link.host):\(store.link.port)")
                    Button("Forget this bridge in Keystone", role: .destructive) { confirm = .forget }
                }
            }
            .scrollContentBackground(.hidden)
            .background(Theme.background)
            .navigationTitle("Bridge")
            .navigationDestination(isPresented: $showStripSetup) {
                StripSetupView().environmentObject(store)
            }
            .confirmationDialog(title, isPresented: Binding(get: { confirm != nil }, set: { if !$0 { confirm = nil } }), titleVisibility: .visible) {
                switch confirm {
                case .restart: Button("Restart") { Task { await store.admin("restart", done: "Restarting.") } }
                case .wifi: Button("Forget Wi-Fi", role: .destructive) { Task { await store.admin("forgetWifi", done: "Wi-Fi forgotten.") } }
                case .govee: Button("Pick again") { Task { await store.admin("forgetGovee", done: "Picking again.") } }
                case .forget: Button("Forget", role: .destructive) { store.forget() }
                case nil: EmptyView()
                }
            }
        }
    }

    private var title: String {
        switch confirm {
        case .restart: return "Restart the bridge? Home shows it as not responding for about 20 s."
        case .wifi: return "Forget its Wi-Fi? It goes back to setup mode until you pick a network again."
        case .govee: return "Forget the Govee sensor and pick again?"
        case .forget: return "Forget the bridge in Keystone? The bridge itself keeps working."
        case nil: return ""
        }
    }

    private func deviceToggle(_ title: String, _ key: String, _ value: Bool?) -> some View {
        Toggle(title, isOn: Binding(get: { value ?? true }, set: { v in
            Task { await store.admin("features", [key: v], done: v ? "\(title) on. Restarting the bridge." : "\(title) off. Restarting the bridge.") }
        }))
    }

    private func pairingRow(_ name: String, _ what: String, _ paired: Bool?, app: String) -> some View {
        HStack {
            VStack(alignment: .leading) {
                Text(name)
                Text(what).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            if paired == true {
                Button("Reset") { Task { await store.admin("resetPairing", ["app": app], done: "\(name) can pair again.") } }
                    .buttonStyle(.bordered)
                    .font(.caption)
            } else {
                Text("not paired").font(.caption).foregroundStyle(.secondary)
            }
        }
    }
}
