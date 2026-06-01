//
//  TimelineList.swift
//  GoldenHour
//
//  今日时刻时间轴：晨光蓝调 → 日出 → 晨光黄金 → … → 日落 → 昏光蓝调。
//  已过时刻淡出，下一个时刻标"即将开始"。对应 screens-main.jsx 的时刻列表。
//
//  @author liucs17
//

import SwiftUI

struct TimelineList: View {
    let events: [SunEvent]
    let now: Date
    var timeFormat: TimeFormatPref = .h24

    private var nextUpcomingId: String? {
        events.filter { $0.start > now }.min(by: { $0.start < $1.start })?.id
    }

    var body: some View {
        VStack(spacing: 0) {
            ForEach(Array(events.enumerated()), id: \.element.id) { index, event in
                row(event)
                if index < events.count - 1 {
                    Divider().background(Color.ghCardBorder).padding(.leading, 60)
                }
            }
        }
        .padding(.vertical, 4)
        .ghCard()
    }

    private func row(_ event: SunEvent) -> some View {
        let isPast = event.isPast(relativeTo: now)
        let isNext = event.id == nextUpcomingId
        return HStack(spacing: 12) {
            iconSquare(event)

            VStack(alignment: .leading, spacing: 2) {
                Text(event.name)
                    .font(.system(size: 15.5, weight: .semibold))
                    .foregroundStyle(.ghText)
                Text(event.english)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.ghFaint)
            }

            Spacer()

            if isNext {
                Text("即将开始")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(.ghAccent)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.ghAccentSoft, in: Capsule())
            }

            Text(timeText(event))
                .font(.ghDisplay(15, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(.ghText)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 11)
        .opacity(isPast ? 0.45 : 1)
    }

    private func iconSquare(_ event: SunEvent) -> some View {
        let (bg, fg) = colors(for: event.kind)
        return Image(systemName: Icon.symbol(event.kind.iconName))
            .font(.system(size: 18, weight: .regular))
            .foregroundStyle(fg)
            .frame(width: 38, height: 38)
            .background(bg, in: RoundedRectangle(cornerRadius: Theme.Radius.iconSquare, style: .continuous))
    }

    private func colors(for kind: SunEventKind) -> (bg: Color, fg: Color) {
        switch kind {
        case .gold: return (Color(hex: 0xf5b860, alpha: 0.18), .ghGold)
        case .blue: return (Color(hex: 0x4a5aa0, alpha: 0.24), Color(hex: 0xa9b6e8))
        case .sun:  return (Color.white.opacity(0.07), .ghText)
        }
    }

    private func timeText(_ event: SunEvent) -> String {
        if let end = event.end, event.kind != .sun {
            return "\(TimeFormat.clock(event.start, timeFormat)) – \(TimeFormat.clock(end, timeFormat))"
        }
        return TimeFormat.clock(event.start, timeFormat)
    }
}
