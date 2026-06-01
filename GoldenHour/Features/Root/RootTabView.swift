//
//  RootTabView.swift
//  GoldenHour
//
//  4 个 tab：今日 / 预报 / 地点 / 设置（首版不含社区）。线性图标用 SF Symbols，选中态强调色。
//
//  @author liucs17
//

import SwiftUI

struct RootTabView: View {
    @State private var selection = RootTabView.initialTab

    var body: some View {
        TabView(selection: $selection) {
            TodayView()
                .tabItem { Label("今日", systemImage: "sun.max") }.tag(0)
            ForecastView()
                .tabItem { Label("预报", systemImage: "calendar") }.tag(1)
            LocationsView()
                .tabItem { Label("地点", systemImage: "mappin") }.tag(2)
            SettingsView()
                .tabItem { Label("设置", systemImage: "gearshape") }.tag(3)
        }
        .tint(.ghAccent)
    }

    /// 仅 DEBUG：用 GH_TAB 环境变量指定初始 tab，方便截图验证。
    private static var initialTab: Int {
        #if DEBUG
        if let raw = ProcessInfo.processInfo.environment["GH_TAB"], let i = Int(raw) { return i }
        #endif
        return 0
    }
}
