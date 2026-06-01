//
//  WidgetSnapshot.swift
//  GoldenHour
//
//  应用与小组件之间通过 App Group 共享的快照：地点坐标 + 最近一次评分。
//  小组件用坐标本地重算"下一刻"与倒计时（离线），评分用 app 写入的最近值。
//
//  @author liucs17
//

import Foundation

struct WidgetSnapshot: Codable, Equatable {
    let latitude: Double
    let longitude: Double
    let placeName: String
    let rating: Int?
    let updatedAt: Date
}

/// App Group 共享存储。app 写、widget 读。
enum SharedStore {
    static let suiteName = "group.com.tianshi.goldenhour"
    private static let key = "gh_widget_snapshot"

    static func write(_ snapshot: WidgetSnapshot) {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = try? JSONEncoder().encode(snapshot) else { return }
        defaults.set(data, forKey: key)
    }

    static func read() -> WidgetSnapshot? {
        guard let defaults = UserDefaults(suiteName: suiteName),
              let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(WidgetSnapshot.self, from: data)
    }
}
