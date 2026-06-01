//
//  ForecastBuilder.swift
//  GoldenHour
//
//  组装未来 7 天预报：天文时刻本地算；评分取每天"日落那一小时"的天气（联网）。
//
//  @author liucs17
//

import Foundation

enum ForecastBuilder {

    static let dayCount = 7

    /// `hourly` 为 nil 时只给时刻、评分留空（离线先显示时刻）。
    static func build(latitude: Double, longitude: Double,
                      hourly: HourlyWeather?, now: Date = Date(),
                      calendar: Calendar = .current) -> [ForecastDay] {
        (0..<dayCount).compactMap { offset in
            guard let date = calendar.date(byAdding: .day, value: offset, to: now) else { return nil }
            let t = SolarCalculator.times(date: date, latitude: latitude, longitude: longitude)

            var rating: Int?
            if let hourly, let sampleTime = t.sunset ?? t.sunrise,
               let snap = hourly.snapshot(at: sampleTime) {
                rating = RatingEngine.rate(snap).value
            }
            let phase: SkyPhase = (rating != nil && rating! <= 2) ? .overcast : .goldenEve

            return ForecastDay(id: offset, date: date,
                               sunrise: t.sunrise, sunset: t.sunset,
                               rating: rating, phase: phase)
        }
    }
}
