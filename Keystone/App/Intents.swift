import AppIntents

struct SceneEntity: AppEntity, Identifiable {
    var id: UUID
    var name: String
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Keystone scene"
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
    static var defaultQuery = SceneQuery()
}

struct SceneQuery: EntityQuery {
    func entities(for identifiers: [UUID]) async throws -> [SceneEntity] {
        KScene.stored.filter { identifiers.contains($0.id) }.map { SceneEntity(id: $0.id, name: $0.name) }
    }
    func suggestedEntities() async throws -> [SceneEntity] {
        KScene.stored.map { SceneEntity(id: $0.id, name: $0.name) }
    }
}

struct RunSceneIntent: AppIntent {
    static var title: LocalizedStringResource = "Run Keystone Scene"
    static var description = IntentDescription("Sets the lights, TV, sound bar, purifier and AC the way the scene says. Works away from home too.")
    @Parameter(title: "Scene") var scene: SceneEntity

    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let s = KScene.stored.first(where: { $0.id == scene.id }) else {
            return .result(dialog: "That scene is gone.")
        }
        let failed = await KScene.run(s)
        let msg = failed.isEmpty ? "\(s.name) is set." : "\(s.name): couldn't do \(failed.joined(separator: ", "))."
        return .result(dialog: IntentDialog(stringLiteral: msg))
    }
}

// MARK: Lights (straight to the bridge, at home or through the relay; no Apple Home involved)

struct LightEntity: AppEntity, Identifiable {
    static let allID = "all"
    var id: String
    var name: String
    var isAll: Bool { id == Self.allID }
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Light"
    var displayRepresentation: DisplayRepresentation { DisplayRepresentation(title: "\(name)") }
    static var defaultQuery = LightQuery()
    static let all = LightEntity(id: allID, name: "All lights")
}

struct LightQuery: EntityQuery {
    /// The bridge's lights, saved so Siri can list them even when the bridge is slow to answer.
    static func current() async -> [LightEntity] {
        if let i = try? await BridgeAPI.info(.stored, timeout: 5, lite: true), let ls = i.lights {
            let list = ls.map { LightEntity(id: $0.id, name: $0.name) }
            AppGroup.write(list.map { [$0.id, $0.name] }, "siri-lights.json")
            return list
        }
        return (AppGroup.read([[String]].self, "siri-lights.json") ?? []).compactMap { $0.count == 2 ? LightEntity(id: $0[0], name: $0[1]) : nil }
    }
    func entities(for identifiers: [String]) async throws -> [LightEntity] {
        let list = [LightEntity.all] + (await Self.current())
        return list.filter { identifiers.contains($0.id) }
    }
    func suggestedEntities() async throws -> [LightEntity] { [LightEntity.all] + (await Self.current()) }
}

enum LightCommand {
    /// Sends on/off (and brightness) to one light or all of them. Returns the names that didn't work.
    static func send(_ target: LightEntity, on: Bool, bri: Int? = nil) async throws -> [String] {
        let info: BridgeInfo
        do { info = try await BridgeAPI.info(.stored, timeout: 6, lite: true) }
        catch { throw LightError.unreachable }
        let lights = info.lights ?? []
        guard !lights.isEmpty else { throw LightError.none }
        let picks: [(Int, BridgeInfo.Light)] = target.isAll ? Array(lights.enumerated())
            : lights.enumerated().filter { $0.element.id == target.id }.map { ($0.offset, $0.element) }
        guard !picks.isEmpty else { throw LightError.gone(target.name) }
        var failed: [String] = []
        await withTaskGroup(of: String?.self) { g in
            for (idx, l) in picks {
                g.addTask {
                    var body: [String: Any] = ["device": "light", "idx": idx, "on": on]
                    if let bri, on { body["bri"] = max(1, min(100, bri)) }
                    do { _ = try await BridgeAPI.post("/api/control", body, .stored, timeout: 8); return nil }
                    catch { return l.name }
                }
            }
            for await f in g { if let f { failed.append(f) } }
        }
        if failed.count == picks.count { throw LightError.failed(failed) }
        return failed
    }

    static func say(_ target: LightEntity, _ what: String, _ failed: [String]) -> IntentDialog {
        let name = target.isAll ? "Lights" : target.name
        return IntentDialog(stringLiteral: failed.isEmpty ? "\(name) \(what)." : "\(name) \(what), except \(failed.joined(separator: ", ")).")
    }
}

enum LightError: Error, CustomLocalizedStringResourceConvertible {
    case unreachable, none, gone(String), failed([String])
    var localizedStringResource: LocalizedStringResource {
        switch self {
        case .unreachable: return "I can't reach the Keystone Bridge. Is it powered and on Wi-Fi?"
        case .none: return "The bridge doesn't have any lights yet."
        case .gone(let n): return "The bridge doesn't have \(n) any more."
        case .failed(let n): return "The bridge couldn't reach \(n.joined(separator: ", "))."
        }
    }
}

struct LightsOffIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn Off Lights"
    static var description = IntentDescription("Turns every light on the Keystone Bridge off.")
    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: LightCommand.say(.all, "off", try await LightCommand.send(.all, on: false)))
    }
}

struct LightsOnIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn On Lights"
    static var description = IntentDescription("Turns every light on the Keystone Bridge on.")
    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: LightCommand.say(.all, "on", try await LightCommand.send(.all, on: true)))
    }
}

struct LightOnIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn On a Light"
    static var description = IntentDescription("Turns one light, or all of them, on through the Keystone Bridge.")
    @Parameter(title: "Light") var light: LightEntity
    static var parameterSummary: some ParameterSummary { Summary("Turn on \(\.$light)") }
    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: LightCommand.say(light, "on", try await LightCommand.send(light, on: true)))
    }
}

struct LightOffIntent: AppIntent {
    static var title: LocalizedStringResource = "Turn Off a Light"
    static var description = IntentDescription("Turns one light, or all of them, off through the Keystone Bridge.")
    @Parameter(title: "Light") var light: LightEntity
    static var parameterSummary: some ParameterSummary { Summary("Turn off \(\.$light)") }
    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: LightCommand.say(light, "off", try await LightCommand.send(light, on: false)))
    }
}

struct LightBrightnessIntent: AppIntent {
    static var title: LocalizedStringResource = "Set Light Brightness"
    static var description = IntentDescription("Turns a light (or all) on at a brightness through the Keystone Bridge.")
    @Parameter(title: "Light") var light: LightEntity
    @Parameter(title: "Brightness", controlStyle: .slider, inclusiveRange: (1, 100)) var brightness: Int
    static var parameterSummary: some ParameterSummary { Summary("Set \(\.$light) to \(\.$brightness)%") }
    func perform() async throws -> some IntentResult & ProvidesDialog {
        .result(dialog: LightCommand.say(light, "at \(brightness)%", try await LightCommand.send(light, on: true, bri: brightness)))
    }
}

struct KeystoneShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(intent: RunSceneIntent(),
                    phrases: ["Run \(\.$scene) in \(.applicationName)",
                              "\(\.$scene) in \(.applicationName)",
                              "Set \(\.$scene) with \(.applicationName)"],
                    shortTitle: "Run scene",
                    systemImageName: "sparkles")
        AppShortcut(intent: LightsOffIntent(),
                    phrases: ["Turn off the lights in \(.applicationName)",
                              "Lights off in \(.applicationName)",
                              "\(.applicationName) lights off"],
                    shortTitle: "Lights off", systemImageName: "lightbulb.slash")
        AppShortcut(intent: LightsOnIntent(),
                    phrases: ["Turn on the lights in \(.applicationName)",
                              "Lights on in \(.applicationName)",
                              "\(.applicationName) lights on"],
                    shortTitle: "Lights on", systemImageName: "lightbulb.max")
        AppShortcut(intent: LightOffIntent(),
                    phrases: ["Turn off \(\.$light) in \(.applicationName)",
                              "\(.applicationName) \(\.$light) off"],
                    shortTitle: "Turn off a light", systemImageName: "lightbulb")
        AppShortcut(intent: LightOnIntent(),
                    phrases: ["Turn on \(\.$light) in \(.applicationName)",
                              "\(.applicationName) \(\.$light) on"],
                    shortTitle: "Turn on a light", systemImageName: "lightbulb.fill")
        AppShortcut(intent: LightBrightnessIntent(),
                    phrases: ["Dim \(\.$light) in \(.applicationName)",
                              "Set \(\.$light) brightness in \(.applicationName)"],
                    shortTitle: "Light brightness", systemImageName: "sun.max")
    }
}
