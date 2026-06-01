//
//  NotificationSchedulerTests.swift
//  GoldenHourTests
//
//  验证高分通知的决策逻辑（planned）：阈值过滤、提前量、跳过已过去、关推送即空。
//
//  @author liucs17
//

import XCTest
@testable import GoldenHour

final class NotificationSchedulerTests: XCTestCase {

    private let now = Date(timeIntervalSince1970: 1_800_000_000)

    private func day(_ id: Int, rating: Int?, sunsetOffsetHours: Double) -> ForecastDay {
        let sunset = now.addingTimeInterval(sunsetOffsetHours * 3600)
        return ForecastDay(id: id, date: sunset, sunrise: nil, sunset: sunset,
                           rating: rating, phase: .goldenEve)
    }

    private func settings(notify: Bool = true, threshold: Int = 4, lead: Int = 1) -> AppSettings {
        var s = AppSettings.default
        s.notify = notify; s.threshold = threshold; s.leadHours = lead
        return s
    }

    func testThresholdAndFutureFilter() {
        let days = [
            day(0, rating: 5, sunsetOffsetHours: 2),    // ✓ 高分、未来
            day(1, rating: 3, sunsetOffsetHours: 26),   // ✗ 低于阈值
            day(2, rating: 4, sunsetOffsetHours: 50),   // ✓ 达阈值
            day(3, rating: 5, sunsetOffsetHours: -1),   // ✗ 已过去
            day(4, rating: nil, sunsetOffsetHours: 74), // ✗ 无评分
        ]
        let result = NotificationScheduler.planned(days: days, settings: settings(threshold: 4), now: now)
        XCTAssertEqual(result.map(\.dayId), [0, 2])
        // 提前量：日落前 1 小时
        XCTAssertEqual(result[0].fireDate, now.addingTimeInterval(1 * 3600))
        XCTAssertTrue(result[0].title.contains("★★★★★"))
    }

    func testNotifyOffYieldsNothing() {
        let days = [day(0, rating: 5, sunsetOffsetHours: 2)]
        XCTAssertTrue(NotificationScheduler.planned(days: days, settings: settings(notify: false), now: now).isEmpty)
    }

    func testHigherThresholdNarrows() {
        let days = [day(0, rating: 5, sunsetOffsetHours: 2), day(1, rating: 4, sunsetOffsetHours: 26)]
        let result = NotificationScheduler.planned(days: days, settings: settings(threshold: 5), now: now)
        XCTAssertEqual(result.map(\.dayId), [0])
    }

    func testLeadTwoHours() {
        let days = [day(0, rating: 5, sunsetOffsetHours: 3)]
        let result = NotificationScheduler.planned(days: days, settings: settings(lead: 2), now: now)
        XCTAssertEqual(result.first?.fireDate, now.addingTimeInterval(1 * 3600)) // 日落 now+3h，提前 2h → now+1h
    }
}
