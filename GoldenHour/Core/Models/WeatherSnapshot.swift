//
//  WeatherSnapshot.swift
//  GoldenHour
//
//  某一时刻（通常是日出 / 日落那一小时）的分层云量与能见度快照，喂给评分引擎。
//
//  @author liucs17
//

import Foundation

/// 支撑光线评分的天气数据。云量为百分比 0–100。
struct WeatherSnapshot: Sendable, Equatable {
    let highCloud: Int      // 高空云（卷云）——可被染红，加分
    let midCloud: Int       // 中空云——影响有限
    let lowCloud: Int       // 低空厚云——遮挡地平线，减分
    let visibilityKm: Double
    let temperatureC: Double
    let windKmh: Double
    let sampledAt: Date      // 取样的那个整点

    /// 总云量的粗略估计（取分层最大值，仅用于展示兜底）。
    var totalCloud: Int { max(highCloud, max(midCloud, lowCloud)) }
}
