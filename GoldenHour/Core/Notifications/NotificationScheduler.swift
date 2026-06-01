//
//  NotificationScheduler.swift
//  GoldenHour
//
//  高分本地通知：把未来达到阈值的日落，安排在"日落前提前量"那一刻提醒。
//  决策（planned）与系统调度分离，便于单测。无后端，纯本地 UNCalendar 触发。
//
//  @author liucs17
//

import Foundation
import UserNotifications

/// 一条计划中的提醒（决策结果，未落到系统）。
struct PlannedNotice: Equatable {
    let dayId: Int
    let fireDate: Date
    let title: String
    let body: String
}

enum NotificationScheduler {

    private static let idPrefix = "gh_sunset_"
    static let maxNotices = 5

    /// 纯决策：根据预报 + 设置，算出该排哪些提醒（可测）。
    static func planned(days: [ForecastDay], settings: AppSettings, now: Date) -> [PlannedNotice] {
        guard settings.notify else { return [] }
        var result: [PlannedNotice] = []
        for day in days {
            guard result.count < maxNotices,
                  let rating = day.rating, rating >= settings.threshold,
                  let sunset = day.sunset else { continue }
            let fire = sunset.addingTimeInterval(-Double(settings.leadHours) * 3600)
            guard fire > now else { continue }
            let stars = String(repeating: "★", count: rating)
            let advice = RatingEngine.advice[rating] ?? ""
            result.append(PlannedNotice(
                dayId: day.id,
                fireDate: fire,
                title: "今晚日落 \(stars)",
                body: "\(advice)，\(TimeFormat.clock(sunset, settings.timeFormat)) 别错过"
            ))
        }
        return result
    }

    /// 清掉旧的、按最新决策重排系统通知。
    static func reschedule(days: [ForecastDay], settings: AppSettings, now: Date = Date()) async {
        let center = UNUserNotificationCenter.current()
        await clearOurs(center)

        let notices = planned(days: days, settings: settings, now: now)
        guard !notices.isEmpty else { return }

        let auth = await center.notificationSettings()
        guard auth.authorizationStatus == .authorized || auth.authorizationStatus == .provisional else { return }

        for notice in notices {
            let content = UNMutableNotificationContent()
            content.title = notice.title
            content.body = notice.body
            content.sound = .default
            let comps = Calendar.current.dateComponents(
                [.year, .month, .day, .hour, .minute], from: notice.fireDate)
            let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
            let request = UNNotificationRequest(
                identifier: "\(idPrefix)\(notice.dayId)", content: content, trigger: trigger)
            try? await center.add(request)
        }
    }

    static func cancelAll() async {
        await clearOurs(UNUserNotificationCenter.current())
    }

    private static func clearOurs(_ center: UNUserNotificationCenter) async {
        let pending = await center.pendingNotificationRequests()
        let ids = pending.map(\.identifier).filter { $0.hasPrefix(idPrefix) }
        center.removePendingNotificationRequests(withIdentifiers: ids)
    }
}
