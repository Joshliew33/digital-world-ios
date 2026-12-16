import Foundation

/// 各规则家族共有的入口。Quest、A/B 训练等家族专属玩法保留在各自引擎，
/// 调用前先以 `capabilities` 判断。
public protocol DeviceRuleEngine: Sendable {
    var family: RuleFamily { get }
    var capabilities: RuleCapabilities { get }
    /// 新档案建立时初始化家族专属状态。
    func prepareNewGame(_ state: inout GameState, egg: Egg, now: Date)
    /// 结算到指定时间。
    @discardableResult
    func advance(_ state: inout GameState, to now: Date, database: ContentDatabase) throws -> TimeReport
    /// 照顾操作；调用方已完成时间结算与时间倒退检查。
    func perform(_ action: CareAction, state: inout GameState, database: ContentDatabase, at now: Date) throws
    /// 开始训练。
    func beginTraining(_ state: inout GameState, at now: Date) throws
}
