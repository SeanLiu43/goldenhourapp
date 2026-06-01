//
//  LocationProvider.swift
//  GoldenHour
//
//  CoreLocation 的 async 封装：请求权限 → 取一次当前位置 → 反向地理编码出地名。
//  权限被拒时抛 LocationError.denied，由上层切到"定位被拒"引导态。
//
//  @author liucs17
//

import Foundation
import CoreLocation

enum LocationError: LocalizedError {
    case denied
    case unavailable

    var errorDescription: String? {
        switch self {
        case .denied: return "未开启定位权限"
        case .unavailable: return "暂时拿不到你的位置"
        }
    }
}

/// 带地名的坐标。
struct PlacedCoordinate: Sendable, Equatable {
    let latitude: Double
    let longitude: Double
    let name: String     // 如"朝阳区"
    let region: String   // 如"北京"
}

@MainActor
final class LocationProvider: NSObject, CLLocationManagerDelegate {

    private let manager = CLLocationManager()
    private var authContinuation: CheckedContinuation<Void, Error>?
    private var locContinuation: CheckedContinuation<CLLocation, Error>?

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
    }

    /// 取当前位置 + 地名。
    func currentPlace() async throws -> PlacedCoordinate {
        try await ensureAuthorized()
        let loc = try await requestOneShotLocation()
        let (name, region) = await reverseGeocode(loc)
        return PlacedCoordinate(latitude: loc.coordinate.latitude,
                                longitude: loc.coordinate.longitude,
                                name: name, region: region)
    }

    // MARK: 权限

    private func ensureAuthorized() async throws {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            return
        case .denied, .restricted:
            throw LocationError.denied
        case .notDetermined:
            try await withCheckedThrowingContinuation { (c: CheckedContinuation<Void, Error>) in
                authContinuation = c
                manager.requestWhenInUseAuthorization()
            }
        @unknown default:
            throw LocationError.unavailable
        }
    }

    // MARK: 取一次位置

    private func requestOneShotLocation() async throws -> CLLocation {
        try await withCheckedThrowingContinuation { (c: CheckedContinuation<CLLocation, Error>) in
            locContinuation = c
            manager.requestLocation()
        }
    }

    private func reverseGeocode(_ location: CLLocation) async -> (name: String, region: String) {
        let geocoder = CLGeocoder()
        if let p = try? await geocoder.reverseGeocodeLocation(location).first {
            let name = p.subLocality ?? p.locality ?? p.name ?? "当前位置"
            let region = p.locality ?? p.administrativeArea ?? ""
            // 避免 region 与 name 重复（如直辖市）
            return (name, region == name ? (p.administrativeArea ?? "") : region)
        }
        return ("当前位置", "")
    }

    // MARK: CLLocationManagerDelegate（回调在主线程，hop 回 MainActor 兑现 continuation）

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            switch status {
            case .authorizedWhenInUse, .authorizedAlways:
                authContinuation?.resume(); authContinuation = nil
            case .denied, .restricted:
                authContinuation?.resume(throwing: LocationError.denied); authContinuation = nil
            case .notDetermined:
                break
            @unknown default:
                authContinuation?.resume(throwing: LocationError.unavailable); authContinuation = nil
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let last = locations.last
        Task { @MainActor in
            if let loc = last {
                locContinuation?.resume(returning: loc); locContinuation = nil
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        Task { @MainActor in
            locContinuation?.resume(throwing: LocationError.unavailable); locContinuation = nil
        }
    }
}
