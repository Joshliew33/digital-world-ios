import Foundation

/// 规则家族：同一家族的机型共用一套养成与战斗引擎，各自读取独立规则数据。
public enum RuleFamily: String, Codable, CaseIterable, Sendable {
    /// Digital Monster COLOR 系列。
    case color
    /// 合集模式：跨机型通用养成，不代表任何实体机规则。
    case archive
    /// 旧 COLOR LAB 实验档。
    case legacyLab
    /// 黑白初代 / Ver.20th 系列（尚未实现）。
    case dmClassic
    /// Pendulum 系列（尚未实现）。
    case pendulum
}

/// 规则家族开放的操作入口，界面与引擎据此判断是否允许某项操作。
public struct RuleCapabilities: OptionSet, Hashable, Sendable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }
    /// 按区域顺序闯关的 Quest。
    public static let sequentialQuest = Self(rawValue: 1 << 0)
    /// 旧实验规则的自由对战。
    public static let freeBattle = Self(rawValue: 1 << 1)
    /// A/B 上下段训练。
    public static let abTraining = Self(rawValue: 1 << 2)
    /// 旧实验规则的节奏点击训练。
    public static let tapTraining = Self(rawValue: 1 << 3)
    /// 一只备份伙伴交换。
    public static let backupSwap = Self(rawValue: 1 << 4)
    /// 手机之间的通信对战。
    public static let deviceLink = Self(rawValue: 1 << 5)
    /// 旧实验规则的平面地图探索。
    public static let adventureMap = Self(rawValue: 1 << 6)
}
