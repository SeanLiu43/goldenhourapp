//
//  ForecastViewModel.swift
//  GoldenHour
//
//  7 天预报：进入即先用本地天文给出每天时刻，再联网补全评分。
//
//  @author liucs17
//

import Foundation

@MainActor
@Observable
final class ForecastViewModel {

    let place: PlacedCoordinate
    private let client = OpenMeteoClient()

    var days: [ForecastDay]
    var state: WeatherLoadState = .idle

    init(place: PlacedCoordinate, now: Date = Date()) {
        self.place = place
        self.days = ForecastBuilder.build(latitude: place.latitude, longitude: place.longitude,
                                          hourly: nil, now: now)
    }

    var bestRating: Int? { days.compactMap(\.rating).max() }

    /// 唯一"最佳"日：评分最高、并列时取最早一天。
    var bestDayId: Int? {
        guard let best = bestRating else { return nil }
        return days.first(where: { $0.rating == best })?.id
    }

    func load() async {
        state = .loading
        do {
            let hourly = try await client.hourly(latitude: place.latitude,
                                                 longitude: place.longitude, forecastDays: 7)
            days = ForecastBuilder.build(latitude: place.latitude, longitude: place.longitude,
                                         hourly: hourly)
            state = .ready
        } catch {
            state = .failed((error as? LocalizedError)?.errorDescription ?? error.localizedDescription)
        }
    }
}
