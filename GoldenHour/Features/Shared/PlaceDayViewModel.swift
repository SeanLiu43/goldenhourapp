//
//  PlaceDayViewModel.swift
//  GoldenHour
//
//  "某个地点今天的光线" —— 天文时刻本地即时算出，评分联网刷新。
//  今日页（当前定位）与地点 / 某天详情共用同一套加载逻辑。
//
//  @author liucs17
//

import Foundation

@MainActor
@Observable
final class PlaceDayViewModel {

    let place: PlacedCoordinate
    private let weatherClient = OpenMeteoClient()

    var plan: DayPlan
    var weatherState: WeatherLoadState = .idle
    var weather: WeatherSnapshot?
    var rating: LightRating?
    let loadedAt: Date

    init(place: PlacedCoordinate, now: Date = Date()) {
        self.place = place
        self.loadedAt = now
        self.plan = DayPlanner.plan(latitude: place.latitude, longitude: place.longitude, now: now)
    }

    var placeTitle: String {
        place.region.isEmpty ? place.name : "\(place.region) · \(place.name)"
    }

    /// 联网取目标时刻天气并算评分。
    func loadWeather() async {
        guard let target = plan.ratingTargetTime else { weatherState = .idle; return }
        weatherState = .loading
        do {
            let snap = try await weatherClient.snapshot(
                latitude: place.latitude, longitude: place.longitude, at: target)
            weather = snap
            rating = RatingEngine.rate(snap)
            weatherState = .ready
        } catch {
            let msg = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            weatherState = .failed(msg)
        }
    }
}
