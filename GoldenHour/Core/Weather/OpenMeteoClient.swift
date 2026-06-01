//
//  OpenMeteoClient.swift
//  GoldenHour
//
//  Open-Meteo 天气客户端：拉分层云量 + 能见度，供评分引擎使用。免费、无需 API key。
//  请求用 timezone=GMT，时间按绝对时刻（UTC）解析，避免本地时区歧义。
//
//  @author liucs17
//

import Foundation

enum WeatherError: LocalizedError {
    case badResponse
    case emptyData
    case network(Error)

    var errorDescription: String? {
        switch self {
        case .badResponse: return "天气服务返回异常"
        case .emptyData: return "暂时拿不到这个位置的天气"
        case .network(let e): return "网络不太顺：\(e.localizedDescription)"
        }
    }
}

/// 一段逐小时天气，可按任意时刻取样（Phase 2 的多日预报也复用它）。
struct HourlyWeather: Sendable {
    let times: [Date]
    let high: [Int]
    let mid: [Int]
    let low: [Int]
    let visibilityKm: [Double]
    let tempC: [Double]
    let windKmh: [Double]

    /// 找到离目标时刻最近的整点下标。
    func nearestIndex(to target: Date) -> Int? {
        guard !times.isEmpty else { return nil }
        return times.indices.min(by: {
            abs(times[$0].timeIntervalSince(target)) < abs(times[$1].timeIntervalSince(target))
        })
    }

    /// 取目标时刻的天气快照。
    func snapshot(at target: Date) -> WeatherSnapshot? {
        guard let i = nearestIndex(to: target) else { return nil }
        return WeatherSnapshot(
            highCloud: high[i], midCloud: mid[i], lowCloud: low[i],
            visibilityKm: visibilityKm[i], temperatureC: tempC[i],
            windKmh: windKmh[i], sampledAt: times[i]
        )
    }
}

struct OpenMeteoClient {

    private let session: URLSession
    init(session: URLSession = .shared) { self.session = session }

    /// 拉取未来若干天的逐小时天气。
    func hourly(latitude: Double, longitude: Double, forecastDays: Int = 7) async throws -> HourlyWeather {
        var comps = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        comps.queryItems = [
            .init(name: "latitude", value: String(latitude)),
            .init(name: "longitude", value: String(longitude)),
            .init(name: "hourly", value: "cloud_cover_high,cloud_cover_mid,cloud_cover_low,visibility,temperature_2m,wind_speed_10m"),
            .init(name: "forecast_days", value: String(forecastDays)),
            .init(name: "timezone", value: "GMT"),
        ]
        guard let url = comps.url else { throw WeatherError.badResponse }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(from: url)
        } catch {
            throw WeatherError.network(error)
        }
        guard let http = response as? HTTPURLResponse, (200...299).contains(http.statusCode) else {
            throw WeatherError.badResponse
        }

        let decoded = try JSONDecoder().decode(Payload.self, from: data)
        return try decoded.toHourlyWeather()
    }

    /// 便捷：直接取某个时刻的天气快照。
    func snapshot(latitude: Double, longitude: Double, at target: Date) async throws -> WeatherSnapshot {
        let h = try await hourly(latitude: latitude, longitude: longitude)
        guard let snap = h.snapshot(at: target) else { throw WeatherError.emptyData }
        return snap
    }

    // MARK: 解码

    private struct Payload: Decodable {
        let hourly: Hourly
        struct Hourly: Decodable {
            let time: [String]
            let cloud_cover_high: [Int?]
            let cloud_cover_mid: [Int?]
            let cloud_cover_low: [Int?]
            let visibility: [Double?]
            let temperature_2m: [Double?]
            let wind_speed_10m: [Double?]
        }

        func toHourlyWeather() throws -> HourlyWeather {
            let fmt = DateFormatter()
            fmt.locale = Locale(identifier: "en_US_POSIX")
            fmt.timeZone = TimeZone(identifier: "GMT")
            fmt.dateFormat = "yyyy-MM-dd'T'HH:mm"

            let times = hourly.time.compactMap { fmt.date(from: $0) }
            guard !times.isEmpty else { throw WeatherError.emptyData }

            return HourlyWeather(
                times: times,
                high: hourly.cloud_cover_high.map { $0 ?? 0 },
                mid: hourly.cloud_cover_mid.map { $0 ?? 0 },
                low: hourly.cloud_cover_low.map { $0 ?? 0 },
                visibilityKm: hourly.visibility.map { ($0 ?? 0) / 1000 },  // 米 → 公里
                tempC: hourly.temperature_2m.map { $0 ?? 0 },
                windKmh: hourly.wind_speed_10m.map { $0 ?? 0 }
            )
        }
    }
}
