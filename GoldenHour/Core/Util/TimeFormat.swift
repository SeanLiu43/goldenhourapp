//
//  TimeFormat.swift
//  GoldenHour
//
//  统一的时间格式化（本地时区）。时刻、日期头、倒计时。
//
//  @author liucs17
//

import Foundation

enum TimeFormat {

    /// "18:42" / "6:42 PM" —— 按偏好的时刻（本地时区）。
    static func clock(_ date: Date, _ format: TimeFormatPref = .h24) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: format == .h24 ? "zh_CN" : "en_US")
        f.dateFormat = format == .h24 ? "HH:mm" : "h:mm a"
        return f.string(from: date)
    }

    /// 预报用：相对日标签（今天 / 明天 / 周X）。
    static func relativeDayLabel(_ date: Date, now: Date = Date(), calendar: Calendar = .current) -> String {
        let days = calendar.dateComponents([.day],
                                           from: calendar.startOfDay(for: now),
                                           to: calendar.startOfDay(for: date)).day ?? 0
        if days == 0 { return "今天" }
        if days == 1 { return "明天" }
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "EEE"
        return f.string(from: date)
    }

    /// 预报用：短日期 "5/29"。
    static func shortDate(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M/d"
        return f.string(from: date)
    }

    /// "5月29日 周四" —— 日期头。
    static func dateHeader(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "zh_CN")
        f.dateFormat = "M月d日 EEE"
        return f.string(from: date)
    }

    /// 倒计时 "HH:MM:SS"。负数归零。小时位不补到固定宽度上限，可超过 24。
    static func countdown(from now: Date, to target: Date) -> String {
        let remaining = max(0, Int(target.timeIntervalSince(now)))
        let h = remaining / 3600
        let m = (remaining % 3600) / 60
        let s = remaining % 60
        return String(format: "%02d:%02d:%02d", h, m, s)
    }
}
