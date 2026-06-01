//
//  SearchLocationView.swift
//  GoldenHour
//
//  搜索城市 / 地点添加收藏。用 MapKit 的 MKLocalSearch 做真实地名搜索 + 取坐标。
//  对应原型 screens-more.jsx 的 ScreenSearch（原型为静态结果，这里接真实搜索）。
//
//  @author liucs17
//

import SwiftUI
import MapKit

struct SearchLocationView: View {
    @Environment(AppStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var query = ""
    @State private var results: [SearchResult] = []
    @State private var searchTask: Task<Void, Never>?
    @FocusState private var focused: Bool

    struct SearchResult: Identifiable {
        let id = UUID()
        let name: String
        let region: String
        let latitude: Double
        let longitude: Double
    }

    var body: some View {
        ZStack {
            Color.ghBackground.ignoresSafeArea()
            VStack(spacing: 0) {
                searchBar
                if results.isEmpty {
                    hint
                } else {
                    resultsList
                }
                Spacer()
            }
        }
        .navigationBarHidden(true)
        .onAppear { focused = true }
    }

    private var searchBar: some View {
        HStack(spacing: 10) {
            HStack(spacing: 9) {
                Image(systemName: Icon.symbol("search")).font(.system(size: 17)).foregroundStyle(.ghFaint)
                TextField("", text: $query, prompt: Text("搜索城市 / 地点").foregroundStyle(.ghMuted))
                    .font(.system(size: 15)).foregroundStyle(.ghText)
                    .focused($focused)
                    .tint(.ghAccent)
                    .submitLabel(.search)
                    .onChange(of: query) { _, q in scheduleSearch(q) }
            }
            .padding(.horizontal, 13).padding(.vertical, 11)
            .ghCard(radius: 12)

            Button("取消") { dismiss() }
                .font(.system(size: 15.5, weight: .semibold)).foregroundStyle(.ghAccent)
        }
        .padding(.horizontal, Theme.Space.content)
        .padding(.top, Theme.Space.padTop)
        .padding(.bottom, 8)
    }

    private var hint: some View {
        VStack(spacing: 8) {
            Image(systemName: Icon.symbol("search")).font(.system(size: 30, weight: .light))
                .foregroundStyle(.ghFaint)
            Text("搜索城市、景点或地标添加为收藏")
                .font(.system(size: 13.5)).foregroundStyle(.ghMuted)
        }
        .frame(maxWidth: .infinity).padding(.top, 60)
    }

    private var resultsList: some View {
        VStack(spacing: 0) {
            ForEach(Array(results.enumerated()), id: \.element.id) { index, r in
                Button { add(r) } label: {
                    HStack(spacing: 12) {
                        Image(systemName: Icon.symbol("pin")).font(.system(size: 18)).foregroundStyle(.ghMuted)
                        VStack(alignment: .leading, spacing: 1) {
                            Text(r.name).font(.system(size: 15.5, weight: .semibold)).foregroundStyle(.ghText)
                            if !r.region.isEmpty {
                                Text(r.region).font(.system(size: 12.5)).foregroundStyle(.ghMuted)
                            }
                        }
                        Spacer()
                        Image(systemName: Icon.symbol("plus")).font(.system(size: 16))
                            .foregroundStyle(.ghAccent)
                            .frame(width: 28, height: 28)
                            .background(Color.ghAccentSoft, in: Circle())
                    }
                    .padding(.horizontal, 18).padding(.vertical, 14)
                }
                .buttonStyle(.plain)
                if index < results.count - 1 {
                    Divider().background(Color.ghCardBorder).padding(.leading, 48)
                }
            }
        }
        .ghCard()
        .padding(.horizontal, Theme.Space.content)
        .padding(.top, 8)
    }

    // MARK: 搜索（防抖）

    private func scheduleSearch(_ q: String) {
        searchTask?.cancel()
        let trimmed = q.trimmingCharacters(in: .whitespaces)
        guard trimmed.count >= 1 else { results = []; return }
        searchTask = Task {
            try? await Task.sleep(nanoseconds: 300_000_000)
            if Task.isCancelled { return }
            await runSearch(trimmed)
        }
    }

    private func runSearch(_ q: String) async {
        let request = MKLocalSearch.Request()
        request.naturalLanguageQuery = q
        guard let response = try? await MKLocalSearch(request: request).start() else { return }
        let mapped = response.mapItems.prefix(12).map { item -> SearchResult in
            let pm = item.placemark
            let name = item.name ?? pm.name ?? "未知地点"
            let region = [pm.administrativeArea, pm.locality]
                .compactMap { $0 }.filter { $0 != name }.joined(separator: " · ")
            return SearchResult(name: name, region: region,
                                latitude: pm.coordinate.latitude, longitude: pm.coordinate.longitude)
        }
        if !Task.isCancelled { results = mapped }
    }

    private func add(_ r: SearchResult) {
        store.addFavorite(SavedLocation(name: r.name, region: r.region,
                                        latitude: r.latitude, longitude: r.longitude))
        dismiss()
    }
}
