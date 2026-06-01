//
//  AppSettings.swift
//  GoldenHour
//
//  用户偏好设置，持久化到 UserDefaults（由 AppStore 负责存取）。
//
//  @author liucs17
//

import Foundation

enum TimeFormatPref: String, Codable, Sendable {
    case h24, h12
}

enum TempUnit: String, Codable, Sendable {
    case celsius, fahrenheit

    var symbol: String { self == .celsius ? "°C" : "°F" }

    /// 把摄氏度转成当前单位的展示值。
    func convert(_ celsius: Double) -> Double {
        self == .celsius ? celsius : celsius * 9 / 5 + 32
    }
}

struct AppSettings: Codable, Sendable, Equatable {
    var notify: Bool = true
    var threshold: Int = 4        // 仅当预测 ≥ N 星时推送（2–5）
    var leadHours: Int = 1        // 日落前 N 小时提醒（1 或 2）
    var timeFormat: TimeFormatPref = .h24
    var tempUnit: TempUnit = .celsius

    static let `default` = AppSettings()
}
