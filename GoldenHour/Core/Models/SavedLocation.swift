//
//  SavedLocation.swift
//  GoldenHour
//
//  用户收藏的地点，持久化到 UserDefaults（由 AppStore 负责）。
//
//  @author liucs17
//

import Foundation

struct SavedLocation: Codable, Sendable, Identifiable, Equatable {
    let id: String
    var name: String       // 如"草原天路"
    var region: String     // 如"张家口 · 河北"
    var latitude: Double
    var longitude: Double

    init(id: String = UUID().uuidString, name: String, region: String,
         latitude: Double, longitude: Double) {
        self.id = id
        self.name = name
        self.region = region
        self.latitude = latitude
        self.longitude = longitude
    }

    /// 转为通用带地名坐标，喂给 PlaceDayViewModel。
    var placed: PlacedCoordinate {
        PlacedCoordinate(latitude: latitude, longitude: longitude, name: name, region: region)
    }
}
