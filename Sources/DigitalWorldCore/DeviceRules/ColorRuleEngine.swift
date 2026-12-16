import Foundation

/// COLOR 系列规则入口，全部转交 `DMCV1Engine`，不改变既有养成结果。
public struct ColorRuleEngine: DeviceRuleEngine {
    public init() {}
    public var family: RuleFamily { .color }
    public var capabilities: RuleCapabilities { [.sequentialQuest, .abTraining, .backupSwap, .deviceLink] }

    public func prepareNewGame(_ state: inout GameState, egg: Egg, now: Date) {
        let i = state.activeIndex
        state.pets[i].dmc = DMCCareState(eggStartedAt: now); state.pets[i].stats.dp = 0
        DMCV1Engine.sync(&state.pets[i])
        state.dmc = DMCDeviceState(); state.dmc!.eggSpeciesID = egg.species
    }

    @discardableResult
    public func advance(_ state: inout GameState, to now: Date, database: ContentDatabase) throws -> TimeReport {
        let report = try DMCV1Engine.advance(&state, to: now, database: database)
        LifecycleManager.capture(&state)
        return report
    }

    public func perform(_ action: CareAction, state: inout GameState, database: ContentDatabase, at now: Date) throws {
        try DMCV1Engine.perform(action, state: &state, database: database, at: now)
    }

    public func beginTraining(_ state: inout GameState, at now: Date) throws {
        try DMCV1Engine.beginTraining(&state, at: now)
    }
}
