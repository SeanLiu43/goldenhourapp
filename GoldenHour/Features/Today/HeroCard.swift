//
//  HeroCard.swift
//  GoldenHour
//
//  今日页主角卡：下一关键时刻 + 实时倒计时 + 评分 + 一句话建议，背景随时段流动。
//  对应设计原型 screens-main.jsx 的 Hero。
//
//  @author liucs17
//

import SwiftUI

struct HeroCard: View {
    let event: SunEvent
    let weatherState: WeatherLoadState
    let rating: LightRating?
    var timeFormat: TimeFormatPref = .h24
    var onRetryWeather: () -> Void = {}

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            SkyView(phase: event.phase)

            VStack(alignment: .leading, spacing: 0) {
                topRow
                Spacer(minLength: 24)
                countdownBlock
                Spacer(minLength: 20)
                ratingBar
            }
            .padding(20)
        }
        .frame(minHeight: 392)
        .clipShape(RoundedRectangle(cornerRadius: Theme.Radius.hero, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: Theme.Radius.hero, style: .continuous)
                .strokeBorder(Color.white.opacity(0.10), lineWidth: Theme.Line.border)
        )
    }

    // MARK: 顶部：胶囊 + 大时间

    private var topRow: some View {
        HStack(alignment: .top) {
            HStack(spacing: 6) {
                Image(systemName: Icon.symbol(event.kind.iconName))
                    .font(.system(size: 13, weight: .semibold))
                Text("下一刻 · \(event.name)")
                    .font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(.white)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .ghGlass()

            Spacer()

            Text(TimeFormat.clock(event.start, timeFormat))
                .font(.ghDisplay(22, weight: .bold))
                .monospacedDigit()
                .foregroundStyle(.white)
        }
    }

    // MARK: 中部：倒计时（每秒递减）

    private var countdownBlock: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("距\(event.name)还有")
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.white.opacity(0.85))

            TimelineView(.periodic(from: Date(), by: 1)) { context in
                Text(TimeFormat.countdown(from: context.date, to: event.start))
                    .font(.ghDisplay(58, weight: .bold))
                    .monospacedDigit()
                    .tracking(-2)
                    .foregroundStyle(.white)
                    .shadow(color: .black.opacity(0.25), radius: 8, y: 2)
            }
        }
    }

    // MARK: 底部：评分 + 一句话建议

    private var ratingBar: some View {
        HStack(spacing: 12) {
            switch weatherState {
            case .ready:
                if let rating {
                    RatingView(value: rating.value, size: 16, color: .ghStarGold)
                    Rectangle().fill(.white.opacity(0.25)).frame(width: 1, height: 22)
                    Text(rating.advice)
                        .font(.system(size: 13.5, weight: .medium))
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)
                }
            case .loading, .idle:
                ProgressView().tint(.white).scaleEffect(0.8)
                Text("评分计算中…")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(.white.opacity(0.85))
            case .failed:
                Image(systemName: Icon.symbol("warn"))
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.9))
                Text("评分暂不可用 · 点此重试")
                    .font(.system(size: 13.5, weight: .medium))
                    .foregroundStyle(.white)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .ghDarkGlass()
        .contentShape(Rectangle())
        .onTapGesture { if case .failed = weatherState { onRetryWeather() } }
    }
}
