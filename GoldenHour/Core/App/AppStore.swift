//
//  AppStore.swift
//  GoldenHour
//
//  应用级共享状态：设备定位解析（被今日 / 预报 / 地点共用）、收藏地点、偏好设置、引导标记。
//  设置与收藏持久化到 UserDefaults。注入 SwiftUI 环境。
//
//  @author liucs17
//

import Foundation

@MainActor
@Observable
final class AppStore {

    enum LocationState: Equatable {
        case idle
        case loading
        case ready
        case denied
        case failed(String)
    }

    // 持久化状态（didSet 在 init 中不触发，故 init 里直接赋值不会重复写盘）
    var settings: AppSettings {
        didSet {
            persist(settings, Keys.settings)
            if settings != oldValue { rescheduleNotifications() }
        }
    }
    private(set) var favorites: [SavedLocation] { didSet { persist(favorites, Keys.favorites) } }
    var onboarded: Bool { didSet { defaults.set(onboarded, forKey: Keys.onboarded) } }

    // 通知重排所需的预报缓存（不持久化）
    private var cachedDays: [ForecastDay] = []

    // 设备定位（共享）
    private(set) var currentPlace: PlacedCoordinate?
    private(set) var locationState: LocationState = .idle

    private let defaults: UserDefaults
    private let locationProvider = LocationProvider()

    private enum Keys {
        static let settings = "gh_settings"
        static let favorites = "gh_favorites"
        static let onboarded = "gh_onboarded"
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        self.onboarded = defaults.bool(forKey: Keys.onboarded)
        self.settings = Self.load(AppSettings.self, defaults, Keys.settings) ?? .default
        self.favorites = Self.load([SavedLocation].self, defaults, Keys.favorites) ?? []
    }

    // MARK: 引导

    func completeOnboarding() { onboarded = true }

    // MARK: 设备定位

    /// 解析一次设备当前位置（已成功则跳过；可强制重试）。
    func resolveLocation(force: Bool = false) async {
        if !force, currentPlace != nil { return }
        if case .loading = locationState { return }
        locationState = .loading
        do {
            let place = try await locationProvider.currentPlace()
            currentPlace = place
            locationState = .ready
        } catch LocationError.denied {
            locationState = .denied
        } catch {
            let msg = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
            locationState = .failed(msg)
        }
    }

    // MARK: 收藏

    func addFavorite(_ loc: SavedLocation) {
        guard !favorites.contains(where: {
            abs($0.latitude - loc.latitude) < 0.01 && abs($0.longitude - loc.longitude) < 0.01
        }) else { return }
        favorites.append(loc)
    }

    func removeFavorite(id: String) {
        favorites.removeAll { $0.id == id }
    }

    // MARK: 高分通知

    /// 预报加载后调用：缓存最新预报并重排通知。
    func cacheForecast(_ days: [ForecastDay]) {
        cachedDays = days
        rescheduleNotifications()
    }

    func rescheduleNotifications() {
        let days = cachedDays
        let settings = settings
        Task { await NotificationScheduler.reschedule(days: days, settings: settings) }
    }

    // MARK: 持久化

    private func persist<T: Encodable>(_ value: T, _ key: String) {
        if let data = try? JSONEncoder().encode(value) {
            defaults.set(data, forKey: key)
        }
    }

    private static func load<T: Decodable>(_ type: T.Type, _ defaults: UserDefaults, _ key: String) -> T? {
        guard let data = defaults.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}
