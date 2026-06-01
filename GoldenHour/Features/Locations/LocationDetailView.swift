//
//  LocationDetailView.swift
//  GoldenHour
//
//  地点详情 / 某天详情：天空英雄 banner + 评分建议 + 时刻轴 + 天气摘要。
//  复用 TimelineList / WeatherSummaryCard。对应原型 screens-more.jsx 的 ScreenDetail。
//
//  @author liucs17
//

import SwiftUI

struct LocationDetailView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    let place: PlacedCoordinate
    var referenceDate: Date = Date()
    let title: String
    let region: String
    var favoriteId: String? = nil

    @State private var vm: PlaceDayViewModel?

    var body: some View {
        ZStack {
            Color.ghBackground.ignoresSafeArea()
            if let vm { content(vm) } else { ProgressView().tint(.ghMuted) }
        }
        .navigationBarHidden(true)
        .task {
            if vm == nil {
                let m = PlaceDayViewModel(place: place, now: referenceDate)
                vm = m
                await m.loadWeather()
            }
        }
    }

    private func content(_ vm: PlaceDayViewModel) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                hero(vm)
                SubHead(label: referenceDate.isSameDay(as: Date()) ? "今日时刻" : "当天时刻")
                if !vm.plan.events.isEmpty {
                    TimelineList(events: vm.plan.events, now: referenceDate,
                                 timeFormat: store.settings.timeFormat)
                        .padding(.horizontal, Theme.Space.content)
                }
                SubHead(label: "天气摘要", trailing: "支撑评分")
                WeatherSummaryCard(state: vm.weatherState, weather: vm.weather,
                                   tempUnit: store.settings.tempUnit,
                                   onRetry: { Task { await vm.loadWeather() } })
                    .padding(.horizontal, Theme.Space.content)

                if let favoriteId {
                    Button {
                        store.removeFavorite(id: favoriteId)
                        dismiss()
                    } label: {
                        Text("移除此收藏地点")
                            .font(.system(size: 15, weight: .semibold))
                            .foregroundStyle(Color(hex: 0xe57373))
                            .frame(maxWidth: .infinity).padding(.vertical, 14)
                            .background(Color(hex: 0xdc5a5a, alpha: 0.12),
                                        in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                    }
                    .padding(.horizontal, Theme.Space.content).padding(.top, 22)
                }
            }
            .padding(.bottom, 32)
        }
        .ignoresSafeArea(edges: .top)
    }

    private func hero(_ vm: PlaceDayViewModel) -> some View {
        let phase = vm.plan.hero?.phase ?? vm.plan.currentPhase
        return ZStack(alignment: .bottomLeading) {
            SkyView(phase: phase)
            VStack(alignment: .leading, spacing: 0) {
                HStack {
                    Button { dismiss() } label: {
                        Image(systemName: Icon.symbol("back"))
                            .font(.system(size: 19, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 38, height: 38)
                            .background(.ultraThinMaterial, in: Circle())
                    }
                    Spacer()
                }
                Spacer()
                Text(title).font(.ghDisplay(30, weight: .bold)).tracking(-0.6)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.3), radius: 16, y: 2)
                Text(region).font(.system(size: 13.5)).foregroundStyle(.white.opacity(0.8))
                    .padding(.top, 3)
                ratingScrim(vm).padding(.top, 14)
            }
            .padding(.horizontal, 20)
            .padding(.top, Theme.Space.padTop)
            .padding(.bottom, 22)
        }
        .frame(minHeight: 348)
    }

    private func ratingScrim(_ vm: PlaceDayViewModel) -> some View {
        HStack(spacing: 12) {
            if let rating = vm.rating {
                RatingView(value: rating.value, size: 16, color: .ghStarGold)
                Rectangle().fill(.white.opacity(0.22)).frame(width: 1, height: 26)
                Text(rating.advice).font(.system(size: 13, weight: .medium))
                    .foregroundStyle(.white).fixedSize(horizontal: false, vertical: true)
            } else {
                ProgressView().tint(.white).scaleEffect(0.8)
                Text("评分计算中…").font(.system(size: 13)).foregroundStyle(.white.opacity(0.85))
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 15).padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ghDarkGlass(radius: 16)
    }
}

private extension Date {
    func isSameDay(as other: Date, calendar: Calendar = .current) -> Bool {
        calendar.isDate(self, inSameDayAs: other)
    }
}
