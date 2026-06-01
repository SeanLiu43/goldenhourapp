//
//  ForecastView.swift
//  GoldenHour
//
//  未来 7 天预报。评分最高那天用天空渐变高亮 + "最佳"角标。点任意天进当天详情。
//  对应设计原型 screens-main.jsx 的 ScreenForecast。
//
//  @author liucs17
//

import SwiftUI

struct ForecastView: View {
    @Environment(AppStore.self) private var store
    @State private var vm: ForecastViewModel?

    var body: some View {
        NavigationStack {
            ZStack {
                Color.ghBackground.ignoresSafeArea()
                if let vm {
                    list(vm)
                } else {
                    placeholder
                }
            }
            .navigationBarHidden(true)
        }
        .task {
            await store.resolveLocation()
            if vm == nil, let place = store.currentPlace { vm = ForecastViewModel(place: place) }
            await reload()
        }
        .onChange(of: store.currentPlace) { _, place in
            guard let place else { return }
            vm = ForecastViewModel(place: place)
            Task { await reload() }
        }
    }

    /// 加载预报并把结果喂给 AppStore 用于通知重排。
    private func reload() async {
        guard let vm else { return }
        await vm.load()
        store.cacheForecast(vm.days)
    }

    private var placeholder: some View {
        VStack(spacing: 12) {
            ProgressView().tint(.ghMuted)
            Text("等待定位…").font(.system(size: 14)).foregroundStyle(.ghMuted)
        }
    }

    private func list(_ vm: ForecastViewModel) -> some View {
        ScrollView {
            VStack(spacing: 0) {
                PageHeader(kicker: "未来 7 天", title: "预报")
                Text("提前规划出片日 — 评分越高越值得专程前往。")
                    .font(.system(size: 13.5))
                    .foregroundStyle(.ghMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, Theme.Space.page)
                    .padding(.bottom, 14)

                VStack(spacing: 9) {
                    ForEach(vm.days) { day in
                        NavigationLink {
                            LocationDetailView(
                                place: store.currentPlace ?? vm.place,
                                referenceDate: day.date,
                                title: "\(TimeFormat.relativeDayLabel(day.date)) \(TimeFormat.shortDate(day.date))",
                                region: placeRegion)
                        } label: {
                            ForecastRow(day: day, isBest: day.id == vm.bestDayId,
                                        timeFormat: store.settings.timeFormat)
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(.horizontal, Theme.Space.content)

                HStack(spacing: 8) {
                    Image(systemName: Icon.symbol("info")).font(.system(size: 13))
                    Text("评分基于云层分布与能见度预测，越临近越准确。")
                        .font(.system(size: 12))
                }
                .foregroundStyle(.ghFaint)
                .padding(.horizontal, 26).padding(.vertical, 18)
            }
            .padding(.bottom, 16)
        }
        .refreshable { await vm.load() }
    }

    private var placeRegion: String {
        guard let p = store.currentPlace else { return "" }
        return p.region.isEmpty ? p.name : "\(p.region) · \(p.name)"
    }
}

private struct ForecastRow: View {
    let day: ForecastDay
    let isBest: Bool
    let timeFormat: TimeFormatPref

    var body: some View {
        ZStack {
            if isBest {
                SkyView(phase: day.phase, showSun: false)
                Color(hex: 0x0a0c18).opacity(0.34)
            }
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 1) {
                    Text(TimeFormat.relativeDayLabel(day.date))
                        .font(.system(size: 15.5, weight: .bold))
                        .foregroundStyle(isBest ? .white : .ghText)
                    Text(TimeFormat.shortDate(day.date))
                        .font(.system(size: 11.5)).monospacedDigit()
                        .foregroundStyle(isBest ? .white.opacity(0.7) : .ghMuted)
                }
                .frame(width: 50, alignment: .leading)

                HStack(spacing: 16) {
                    timePair("sunrise", day.sunrise)
                    timePair("sunset", day.sunset)
                }
                Spacer()
                if let r = day.rating {
                    RatingView(value: r, size: 14, color: isBest ? Color(hex: 0xffd98a) : nil)
                } else {
                    Text("—").foregroundStyle(.ghFaint)
                }
            }
            .padding(.horizontal, 17).padding(.vertical, 15)

            if isBest {
                VStack { HStack { Spacer()
                    Text("最佳").font(.system(size: 10, weight: .bold))
                        .foregroundStyle(Color(hex: 0x16203f))
                        .padding(.horizontal, 7).padding(.vertical, 2)
                        .background(Color(hex: 0xffd98a), in: Capsule())
                } ; Spacer() }
                .padding(10)
            }
        }
        .background(isBest ? Color.clear : Color.ghCard)
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(isBest ? Color.ghGold.opacity(0.33) : Color.ghCardBorder,
                              lineWidth: isBest ? 1 : Theme.Line.border)
        )
    }

    private func timePair(_ icon: String, _ date: Date?) -> some View {
        HStack(spacing: 6) {
            Image(systemName: Icon.symbol(icon)).font(.system(size: 14))
                .foregroundStyle(isBest ? .white.opacity(0.85) : .ghMuted)
            Text(date.map { TimeFormat.clock($0, timeFormat) } ?? "—")
                .font(.ghDisplay(13.5, weight: .semibold)).monospacedDigit()
                .foregroundStyle(isBest ? .white : .ghText)
        }
    }
}
