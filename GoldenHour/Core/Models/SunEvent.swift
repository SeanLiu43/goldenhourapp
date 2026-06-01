//
//  SunEvent.swift
//  GoldenHour
//
//  今日时刻轴上的一个天文事件（蓝调 / 日出 / 黄金时刻 / 日落 …）。
//
//  @author liucs17
//

import Foundation

/// 事件类别——决定图标底色与时间轴样式（金 / 蓝 / 中性）。
enum SunEventKind: Sendable {
    case sun      // 日出 / 日落（瞬时）
    case gold     // 黄金时刻（区间）
    case blue     // 蓝调时刻（区间）

    var iconName: String { // 映射到 DesignSystem/Icons
        switch self {
        case .sun: return "sunset"
        case .gold: return "sun"
        case .blue: return "moon"
        }
    }
}

/// 一个天文时刻。`end` 非空表示这是一个时段（黄金 / 蓝调）。
struct SunEvent: Identifiable, Sendable {
    let id: String
    let name: String       // 中文名，如"昏光黄金时刻"
    let english: String    // 英文副标，如"Golden Hour"
    let kind: SunEventKind
    let phase: SkyPhase    // 该时刻对应的天空相位（用于英雄卡背景）
    let start: Date
    let end: Date?         // nil = 瞬时事件（日出 / 日落取 start）

    /// 用于"下一刻"判断与排序的基准时间。
    var anchor: Date { start }

    /// 是否已经过去（相对给定的此刻）。区间事件以 end 为准。
    func isPast(relativeTo now: Date) -> Bool {
        (end ?? start) < now
    }
}
