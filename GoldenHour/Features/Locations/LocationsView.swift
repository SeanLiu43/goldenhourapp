//
//  LocationsView.swift
//  GoldenHour
//
//  地点：搜索入口 + 当前位置 + 收藏列表（空状态）。卡片背景为该地当前时段天空渐变。
//  对应原型 screens-more.jsx 的 ScreenLocations。
//
//  @author liucs17
//

import SwiftUI

struct LocationsView: View {
    @Environment(AppStore.self) private var store

    var body: some View {
        NavigationStack {
            ZStack {
                Color.ghBackground.ignoresSafeArea()
                ScrollView {
                    VStack(spacing: 0) {
                        PageHeader(kicker: "多地点", title: "地点")

                        NavigationLink { SearchLocationView() } label: { searchBar }
                            .buttonStyle(.plain)
                            .padding(.horizontal, Theme.Space.content)
                            .padding(.top, 14)

                        SubHead(label: "当前位置")
                        currentSection

                        SubHead(label: "收藏地点",
                                trailing: store.favorites.isEmpty ? nil : "\(store.favorites.count) 个")
                        favoritesSection
                    }
                    .padding(.bottom, 24)
                }
            }
            .navigationBarHidden(true)
        }
        .task { await store.resolveLocation() }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: Icon.symbol("search")).font(.system(size: 17)).foregroundStyle(.ghFaint)
            Text("搜索城市 / 地点添加").font(.system(size: 15)).foregroundStyle(.ghMuted)
            Spacer()
        }
        .padding(.horizontal, 14).padding(.vertical, 12)
        .ghCard(radius: 14)
    }

    @ViewBuilder private var currentSection: some View {
        if let place = store.currentPlace {
            NavigationLink {
                LocationDetailView(place: place, title: place.name, region: place.region)
            } label: {
                LocationCardView(place: place, isCurrent: true)
            }
            .buttonStyle(.plain)
            .padding(.horizontal, Theme.Space.content)
        } else {
            HStack(spacing: 10) {
                ProgressView().tint(.ghMuted).scaleEffect(0.8)
                Text("定位中…").font(.system(size: 14)).foregroundStyle(.ghMuted)
                Spacer()
            }
            .padding(16).ghCard().padding(.horizontal, Theme.Space.content)
        }
    }

    @ViewBuilder private var favoritesSection: some View {
        if store.favorites.isEmpty {
            emptyFavorites
        } else {
            VStack(spacing: 9) {
                ForEach(store.favorites) { fav in
                    NavigationLink {
                        LocationDetailView(place: fav.placed, title: fav.name,
                                           region: fav.region, favoriteId: fav.id)
                    } label: {
                        LocationCardView(place: fav.placed)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, Theme.Space.content)
        }
    }

    private var emptyFavorites: some View {
        VStack(spacing: 6) {
            Image(systemName: Icon.symbol("plus"))
                .font(.system(size: 24)).foregroundStyle(.ghAccent)
                .frame(width: 50, height: 50)
                .background(Color.ghAccentSoft, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .padding(.bottom, 8)
            Text("还没有收藏地点").font(.system(size: 15.5, weight: .semibold)).foregroundStyle(.ghText)
            Text("添加常去的拍摄点或旅行目的地，提前掌握每天的光线评分。")
                .font(.system(size: 13)).multilineTextAlignment(.center)
                .foregroundStyle(.ghMuted).padding(.horizontal, 12)
            NavigationLink { SearchLocationView() } label: {
                Text("搜索地点").font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(Color.ghAccent, in: Capsule())
            }
            .padding(.top, 8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 34).padding(.horizontal, 24)
        .background(Color.ghCard, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 22, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 0.5, dash: [4, 4]))
                .foregroundStyle(Color.ghCardBorder)
        )
        .padding(.horizontal, Theme.Space.content)
    }
}

/// 地点卡：天空渐变背景 + 地名 + 评分 + 下一刻时间。
struct LocationCardView: View {
    let place: PlacedCoordinate
    var isCurrent: Bool = false

    @State private var plan: DayPlan?
    @State private var rating: Int?

    var body: some View {
        ZStack {
            SkyView(phase: plan?.hero?.phase ?? plan?.currentPhase ?? .goldenEve, showSun: false)
            LinearGradient(colors: [Color(hex: 0x080a14).opacity(0.62),
                                    Color(hex: 0x080a14).opacity(0.30)],
                           startPoint: .leading, endPoint: .trailing)

            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 6) {
                        if isCurrent {
                            Image(systemName: Icon.symbol("crosshair")).font(.system(size: 14))
                                .foregroundStyle(Color(hex: 0xffd98a))
                        }
                        Text(place.name).font(.system(size: 16.5, weight: .bold)).foregroundStyle(.white)
                    }
                    Text(place.region).font(.system(size: 12.5)).foregroundStyle(.white.opacity(0.74))
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 5) {
                    if let rating {
                        RatingView(value: rating, size: 13, color: Color(hex: 0xffd98a))
                    }
                    if let hero = plan?.hero {
                        Text("\(hero.name) · \(TimeFormat.clock(hero.start))")
                            .font(.system(size: 11.5)).monospacedDigit()
                            .foregroundStyle(.white.opacity(0.82))
                    }
                }
                Image(systemName: Icon.symbol("chevron")).font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(.white.opacity(0.6))
            }
            .padding(.horizontal, 17).padding(.vertical, 15)
        }
        .clipShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(Color.ghCardBorder, lineWidth: Theme.Line.border)
        )
        .task {
            let p = DayPlanner.plan(latitude: place.latitude, longitude: place.longitude, now: Date())
            plan = p
            if let target = p.ratingTargetTime,
               let snap = try? await OpenMeteoClient().snapshot(
                latitude: place.latitude, longitude: place.longitude, at: target) {
                rating = RatingEngine.rate(snap).value
            }
        }
    }
}
