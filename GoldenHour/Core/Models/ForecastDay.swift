//
//  ForecastDay.swift
//  GoldenHour
//
//  7 天预报里的一天：日出 / 日落 + 当天评分 + 相位。
//
//  @author liucs17
//

import Foundation

struct ForecastDay: Identifiable, Sendable {
    let id: Int            // 距今第几天，0 = 今天
    let date: Date         // 当天（本地）
    let sunrise: Date?
    let sunset: Date?
    let rating: Int?       // nil = 天气未取到
    let phase: SkyPhase

    var isToday: Bool { id == 0 }
}
