//
//  WeatherSummaryCard.swift
//  GoldenHour
//
//  天气摘要卡：分层云量进度条（高/中/低空）+ 能见度 / 风速 / 气温，支撑评分的可信度。
//  对应 screens-main.jsx 的天气摘要卡。
//
//  @author liucs17
//

import SwiftUI

struct WeatherSummaryCard: View {
    let state: WeatherLoadState
    let weather: WeatherSnapshot?
    var tempUnit: TempUnit = .celsius
    var onRetry: () -> Void = {}

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text("天气摘要 · 支撑评分")
                .font(.ghKicker)
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(.ghMuted)

            switch state {
            case .ready:
                if let w = weather { content(w) } else { unavailable }
            case .loading, .idle:
                loading
            case .failed:
                unavailable
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .ghCard(radius: Theme.Radius.weatherCard)
    }

    // MARK: 正常内容

    private func content(_ w: WeatherSnapshot) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            cloudBar(title: "高空云", note: "可被染红 · 加分", value: w.highCloud, color: .ghGold)
            cloudBar(title: "中空云", note: "影响有限", value: w.midCloud, color: Color(hex: 0xc8b89a))
            cloudBar(title: "低空云", note: "遮挡地平线 · 减分", value: w.lowCloud, color: Color(hex: 0x8a93a3))

            Divider().background(Color.ghCardBorder).padding(.vertical, 2)

            HStack {
                metric(icon: "eye", value: String(format: "%.0f km", w.visibilityKm), label: "能见度")
                Spacer()
                metric(icon: "wind", value: String(format: "%.0f km/h", w.windKmh), label: "风速")
                Spacer()
                metric(icon: "sun", value: String(format: "%.0f%@", tempUnit.convert(w.temperatureC), tempUnit.symbol), label: "气温")
            }
        }
    }

    private func cloudBar(title: String, note: String, value: Int, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text(title).font(.system(size: 13, weight: .semibold)).foregroundStyle(.ghText)
                Text(note).font(.system(size: 11.5)).foregroundStyle(.ghFaint)
                Spacer()
                Text("\(value)%").font(.ghDisplay(13, weight: .semibold))
                    .monospacedDigit().foregroundStyle(.ghMuted)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.08))
                    Capsule().fill(color)
                        .frame(width: geo.size.width * CGFloat(value) / 100)
                }
            }
            .frame(height: 6)
        }
    }

    private func metric(icon: String, value: String, label: String) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 5) {
                Image(systemName: Icon.symbol(icon)).font(.system(size: 13))
                Text(value).font(.ghDisplay(15, weight: .semibold)).monospacedDigit()
            }
            .foregroundStyle(.ghText)
            Text(label).font(.system(size: 11)).foregroundStyle(.ghFaint)
        }
    }

    // MARK: 加载 / 不可用

    private var loading: some View {
        HStack(spacing: 10) {
            ProgressView().tint(.ghMuted).scaleEffect(0.8)
            Text("天气数据加载中…").font(.system(size: 13.5)).foregroundStyle(.ghMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 8)
    }

    private var unavailable: some View {
        Button(action: onRetry) {
            HStack(spacing: 8) {
                Image(systemName: Icon.symbol("warn")).font(.system(size: 14))
                Text("天气加载失败 · 点此重试").font(.system(size: 13.5, weight: .medium))
            }
            .foregroundStyle(.ghText)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.vertical, 8)
        }
        .buttonStyle(.plain)
    }
}
