import Foundation

public enum DeviceRegistry {
    /// COLOR 系列已开放的机型。新增 COLOR 版本时在此登记，并提供对应规则数据。
    static let colorDeviceIDs: Set<String> = ["dmc-ver1", "dmc-ver2"]

    public static func supportsSandboxOrigin(source: String, sandbox: String) -> Bool {
        source == sandbox || sandbox == ArchiveCareEngine.deviceID
    }

    /// 机型所属的规则家族。优先读取机型数据声明的 `family`，缺失时按内置映射回退。
    public static func family(_ id: String, database: ContentDatabase? = nil) -> RuleFamily {
        if let declared = (try? database?.device(id))?.family { return declared }
        if colorDeviceIDs.contains(id) { return .color }
        if id == ArchiveCareEngine.deviceID { return .archive }
        return .legacyLab
    }

    public static func engine(for id: String, database: ContentDatabase? = nil) -> any DeviceRuleEngine {
        switch family(id, database: database) {
        case .color: return ColorRuleEngine()
        case .archive: return LegacyRuleEngine(family: .archive)
        case .legacyLab, .dmClassic, .pendulum: return LegacyRuleEngine(family: .legacyLab)
        }
    }

    public static func capabilities(_ id: String, database: ContentDatabase? = nil) -> RuleCapabilities {
        engine(for: id, database: database).capabilities
    }

    public static func newGame(database: ContentDatabase, deviceID: String, eggID: String,
                               now: Date, timeZone: String = "UTC") throws -> GameState {
        let device = try database.device(deviceID)
        guard device.enabled else { throw GameError.unavailable(device.notes) }
        guard device.mode != .original || device.verifiedOriginal else {
            throw GameError.unavailable("该机型尚未完成实体机说明书核验")
        }
        guard device.eggs.contains(eggID), TimeZone(identifier: timeZone) != nil else {
            throw GameError.cannotAct("该机型不支持此数码蛋或时区无效")
        }
        let egg = try database.egg(eggID)
        guard egg.requiredRaised == 0 else { throw GameError.cannotAct("该数码蛋尚未解锁") }
        var pet = Pet(speciesID: egg.species, eggID: eggID)
        pet.record("egg", "数码蛋开始孵化", at: now)
        var state = GameState(databaseVersion: database.version, deviceID: deviceID, mode: device.mode,
                              timeZone: timeZone, now: now, pet: pet)
        engine(for: deviceID, database: database).prepareNewGame(&state, egg: egg, now: now)
        return state
    }
}
