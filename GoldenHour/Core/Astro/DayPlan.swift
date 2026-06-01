//
//  DayPlan.swift
//  GoldenHour
//
//  把 SolarCalculator 的原始时刻组装成"今日时刻轴" + 当前相位 + 下一关键时刻（英雄）。
//  纯函数、可测试，TodayViewModel 直接消费。
//
//  @author liucs17
//

import Foundation

struct DayPlan: Sendable {
    let events: [SunEvent]        // 按时间排序的今日时刻
    let currentPhase: SkyPhase    // 此刻天空相位（英雄卡背景兜底）
    let polar: PolarCondition
    let hero: SunEvent?           // 下一个关键时刻（日出 / 日落），用于英雄卡倒计时

    /// 评分应取样的目标时刻（英雄事件发生的那一刻）。
    var ratingTargetTime: Date? { hero?.start }
}

enum DayPlanner {

    /// 生成给定经纬度、此刻的当日计划。
    static func plan(latitude: Double, longitude: Double, now: Date) -> DayPlan {
        let t = SolarCalculator.times(date: now, latitude: latitude, longitude: longitude)
        let polar = SolarCalculator.polarCondition(t)
        let events = buildEvents(t)
        let phase = currentPhase(now: now, solarNoon: t.solarNoon,
                                 latitude: latitude, longitude: longitude, polar: polar)
        let hero = nextKeyMoment(events: events, now: now,
                                 latitude: latitude, longitude: longitude)
        return DayPlan(events: events, currentPhase: phase, polar: polar, hero: hero)
    }

    // MARK: 组装时刻轴

    private static func buildEvents(_ t: SunTimes) -> [SunEvent] {
        var events: [SunEvent] = []

        if let dawn = t.dawn, let sr = t.sunrise {
            events.append(SunEvent(id: "bm", name: "晨光蓝调", english: "Blue Hour",
                                   kind: .blue, phase: .blueMorn, start: dawn, end: sr))
        }
        if let sr = t.sunrise {
            events.append(SunEvent(id: "sr", name: "日出", english: "Sunrise",
                                   kind: .sun, phase: .goldenMorn, start: sr, end: nil))
        }
        if let sr = t.sunrise, let ge = t.goldenMorningEnd {
            events.append(SunEvent(id: "gm", name: "晨光黄金时刻", english: "Golden Hour",
                                   kind: .gold, phase: .goldenMorn, start: sr, end: ge))
        }
        if let gs = t.goldenEveningStart, let ss = t.sunset {
            events.append(SunEvent(id: "ge", name: "昏光黄金时刻", english: "Golden Hour",
                                   kind: .gold, phase: .goldenEve, start: gs, end: ss))
        }
        if let ss = t.sunset {
            events.append(SunEvent(id: "ss", name: "日落", english: "Sunset",
                                   kind: .sun, phase: .goldenEve, start: ss, end: nil))
        }
        if let ss = t.sunset, let dusk = t.dusk {
            events.append(SunEvent(id: "be", name: "昏光蓝调", english: "Blue Hour",
                                   kind: .blue, phase: .blueEve, start: ss, end: dusk))
        }
        return events.sorted { $0.start < $1.start }
    }

    // MARK: 当前相位

    private static func currentPhase(now: Date, solarNoon: Date,
                                     latitude: Double, longitude: Double,
                                     polar: PolarCondition) -> SkyPhase {
        switch polar {
        case .polarDay: return .day
        case .polarNight: return .night
        case .normal: break
        }
        let alt = SolarCalculator.altitudeDeg(date: now, latitude: latitude, longitude: longitude)
        let isMorning = now < solarNoon
        if alt > 6 { return .day }
        if alt > -0.833 { return isMorning ? .goldenMorn : .goldenEve }
        if alt > -6 { return isMorning ? .blueMorn : .blueEve }
        return .night
    }

    // MARK: 下一关键时刻（日出 / 日落）

    private static func nextKeyMoment(events: [SunEvent], now: Date,
                                      latitude: Double, longitude: Double) -> SunEvent? {
        // 优先取今天还没到的日出 / 日落
        if let next = events
            .filter({ $0.kind == .sun && $0.start > now })
            .min(by: { $0.start < $1.start }) {
            return next
        }
        // 今天的都过了 → 取明天日出
        guard let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: now) else { return nil }
        let t = SolarCalculator.times(date: tomorrow, latitude: latitude, longitude: longitude)
        guard let sr = t.sunrise else { return nil }
        return SunEvent(id: "sr+1", name: "日出", english: "Sunrise",
                        kind: .sun, phase: .goldenMorn, start: sr, end: nil)
    }
}
