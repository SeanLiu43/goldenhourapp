//
//  SkyPhase.swift
//  GoldenHour
//
//  天空相位：决定渐变配色与气质。对应设计原型 sky.jsx 的 SKY_SKINS / STATIC_PHASES。
//
//  @author liucs17
//

import Foundation

/// 一天中的天空相位。黄金 / 蓝调随"皮肤"换色，day/night/overcast 为静态色。
enum SkyPhase: String, CaseIterable, Sendable {
    case goldenMorn   // 晨光黄金时刻
    case goldenEve    // 昏光黄金时刻
    case blueMorn     // 晨光蓝调
    case blueEve      // 昏光蓝调
    case day          // 白天
    case night        // 夜晚
    case overcast     // 阴天 / 低分

    /// 是否偏暗（夜 / 蓝调）——用于决定日盘还是月盘、是否画星点。
    var isDim: Bool {
        switch self {
        case .night, .blueEve, .blueMorn: return true
        default: return false
        }
    }
}
