//
//  WeatherLoadState.swift
//  GoldenHour
//
//  联网天气 / 评分的加载状态。时刻可离线算，评分需联网，故单独成态。
//
//  @author liucs17
//

import Foundation

enum WeatherLoadState: Equatable {
    case idle
    case loading
    case ready
    case failed(String)
}
