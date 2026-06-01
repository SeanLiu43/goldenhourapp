//
//  TodayView.swift
//  GoldenHour
//
//  今日主页：当前定位（来自 AppStore）→ 英雄卡 + 时刻轴 + 天气摘要。
//  覆盖加载 / 定位被拒 / 失败 / 极昼极夜状态。
//
//  @author liucs17
//

import SwiftUI
import UIKit
import WidgetKit

struct TodayView: View {
    @Environment(AppStore.self) private var store
    @State private var dayVM: PlaceDayViewModel?

    var body: some View {
        ZStack {
            Color.ghBackground.ignoresSafeArea()
            content
        }
        .task {
            await store.resolveLocation()
            if dayVM == nil, let place = store.currentPlace { buildDay(place) }
        }
        .onChange(of: store.currentPlace) { _, place in
            if let place { buildDay(place) }
        }
    }

    private func buildDay(_ place: PlacedCoordinate) {
        let vm = PlaceDayViewModel(place: place)
        dayVM = vm
        Task {
            await vm.loadWeather()
            let name = place.region.isEmpty ? place.name : "\(place.region) · \(place.name)"
            SharedStore.write(WidgetSnapshot(latitude: place.latitude, longitude: place.longitude,
                                             placeName: name, rating: vm.rating?.value, updatedAt: Date()))
            WidgetCenter.shared.reloadAllTimelines()
        }
    }

    @ViewBuilder private var content: some View {
        switch store.locationState {
        case .idle, .loading:
            loadingView
        case .denied:
            stateScaffold(icon: "pin", title: "未开启定位权限",
                          message: "天时需要你的位置来计算当地的日出、日落与黄金时刻。可在系统设置里开启。",
                          actionTitle: "去设置开启", action: openSettings)
        case .failed(let m):
            stateScaffold(icon: "warn", title: "出了点状况", message: m,
                          actionTitle: "重试", action: { Task { await store.resolveLocation(force: true) } })
        case .ready:
            if let dayVM { readyView(dayVM) } else { loadingView }
        }
    }

    // MARK: Ready

    private func readyView(_ vm: PlaceDayViewModel) -> some View {
        ScrollView {
            VStack(spacing: 16) {
                header
                if let hero = vm.plan.hero {
                    HeroCard(event: hero,
                             weatherState: vm.weatherState,
                             rating: vm.rating,
                             timeFormat: store.settings.timeFormat,
                             onRetryWeather: { Task { await vm.loadWeather() } })
                } else {
                    polarCard(vm.plan.polar)
                }
                if !vm.plan.events.isEmpty {
                    TimelineList(events: vm.plan.events, now: Date(),
                                 timeFormat: store.settings.timeFormat)
                }
                WeatherSummaryCard(state: vm.weatherState, weather: vm.weather,
                                   tempUnit: store.settings.tempUnit,
                                   onRetry: { Task { await vm.loadWeather() } })
            }
            .padding(.horizontal, Theme.Space.content)
            .padding(.top, 8)
            .padding(.bottom, 24)
        }
        .refreshable { await vm.loadWeather() }
    }

    private var header: some View {
        HStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: Icon.symbol("pin")).font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.ghAccent)
                Text(placeTitle).font(.system(size: 17, weight: .semibold)).foregroundStyle(.ghText)
            }
            Spacer()
            Text(TimeFormat.dateHeader(Date()))
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.ghMuted)
        }
        .padding(.top, 4)
    }

    private var placeTitle: String {
        guard let p = store.currentPlace else { return "当前位置" }
        return p.region.isEmpty ? p.name : "\(p.region) · \(p.name)"
    }

    // MARK: 极昼 / 极夜

    private func polarCard(_ polar: PolarCondition) -> some View {
        let isDay = polar == .polarDay
        return ZStack {
            SkyView(phase: isDay ? .day : .night)
            VStack(spacing: 10) {
                Image(systemName: isDay ? "sun.max" : "moon.stars").font(.system(size: 34, weight: .light))
                Text(isDay ? "极昼" : "极夜").font(.ghDisplay(26, weight: .bold))
                Text(isDay ? "今天太阳整日在地平线之上，没有日出日落。"
                           : "今天太阳整日在地平线之下，没有日出日落。")
                    .font(.system(size: 13.5)).multilineTextAlignment(.center)
                    .foregroundStyle(.white.opacity(0.85)).padding(.horizontal, 24)
            }
            .foregroundStyle(.white).padding(.vertical, 40)
        }
        .frame(minHeight: 280)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.hero, style: .continuous))
    }

    // MARK: Loading

    private var loadingView: some View {
        ZStack {
            SkyView(phase: .goldenEve).opacity(0.5).ignoresSafeArea()
            VStack(spacing: 14) {
                ProgressView().tint(.white)
                Text("正在确认你的位置和今天的光线…")
                    .font(.system(size: 14, weight: .medium)).foregroundStyle(.white.opacity(0.9))
            }
        }
    }

    // MARK: 状态脚手架

    private func stateScaffold(icon: String, title: String, message: String,
                               actionTitle: String, action: @escaping () -> Void) -> some View {
        VStack(spacing: 16) {
            Image(systemName: Icon.symbol(icon))
                .font(.system(size: 40, weight: .light)).foregroundStyle(.ghAccent)
                .frame(width: 86, height: 86)
                .background(Color.ghAccentSoft, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
            Text(title).font(.ghDisplay(22, weight: .bold)).foregroundStyle(.ghText)
            Text(message).font(.system(size: 14)).multilineTextAlignment(.center)
                .foregroundStyle(.ghMuted).padding(.horizontal, 36)
            Button(action: action) {
                Text(actionTitle).font(.system(size: 16, weight: .bold))
                    .foregroundStyle(Color(hex: 0x1a2240))
                    .padding(.horizontal, 28).padding(.vertical, 14)
                    .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.top, 4)
        }
        .padding(24)
    }

    private func openSettings() {
        if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
        }
    }
}
