//
//  PageHeader.swift
//  GoldenHour
//
//  Tab 页通用页头（kicker + 大标题）与分区小标题。对应原型的 PageHeader / SubHead。
//
//  @author liucs17
//

import SwiftUI

struct PageHeader<Trailing: View>: View {
    let kicker: String?
    let title: String
    @ViewBuilder var trailing: () -> Trailing

    init(kicker: String? = nil, title: String,
         @ViewBuilder trailing: @escaping () -> Trailing = { EmptyView() }) {
        self.kicker = kicker
        self.title = title
        self.trailing = trailing
    }

    var body: some View {
        HStack(alignment: .bottom) {
            VStack(alignment: .leading, spacing: 5) {
                if let kicker {
                    Text(kicker)
                        .font(.system(size: 12.5, weight: .semibold))
                        .textCase(.uppercase)
                        .tracking(0.6)
                        .foregroundStyle(.ghMuted)
                }
                Text(title)
                    .font(.ghDisplay(34, weight: .bold))
                    .tracking(-0.8)
                    .foregroundStyle(.ghText)
            }
            Spacer()
            trailing()
        }
        .padding(.horizontal, Theme.Space.page)
        .padding(.top, Theme.Space.padTop)
        .padding(.bottom, 4)
    }
}

struct SubHead: View {
    let label: String
    var trailing: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(label)
                .font(.system(size: 13, weight: .bold))
                .textCase(.uppercase)
                .tracking(0.6)
                .foregroundStyle(.ghMuted)
            Spacer()
            if let trailing {
                Text(trailing)
                    .font(.system(size: 11.5))
                    .foregroundStyle(.ghFaint)
            }
        }
        .padding(.horizontal, 24)
        .padding(.top, 24)
        .padding(.bottom, 11)
    }
}
