import Foundation

/// 旧 COLOR LAB 实验档与合集模式共用的通用规则入口，转交原有引擎实现。
public struct LegacyRuleEngine: DeviceRuleEngine {
    public let family: RuleFamily
    public init(family: RuleFamily) { self.family = family }
    public var capabilities: RuleCapabilities { [.freeBattle, .tapTraining, .adventureMap] }

    public func prepareNewGame(_ state: inout GameState, egg: Egg, now: Date) {}

    @discardableResult
    public func advance(_ state: inout GameState, to now: Date, database: ContentDatabase) throws -> TimeReport {
        try TimeEngine.legacyAdvance(&state, to: now, database: database)
    }

    public func perform(_ action: CareAction, state: inout GameState, database: ContentDatabase, at now: Date) throws {
        try GameEngine.legacyPerform(action, state: &state, database: database, at: now)
    }

    public func beginTraining(_ state: inout GameState, at now: Date) throws {
        try TrainingEngine.legacyBegin(&state, at: now)
    }
}
