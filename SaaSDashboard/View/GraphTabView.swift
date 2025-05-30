//  GraphTabView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//  Updated 06/xx/25 – exclude “高端奶” from brand slices


import SwiftUI
import Charts

struct GraphTabView: View {
    @StateObject private var vm = DashboardViewModel()
    @AppStorage("translateDataEnabled") private var translateEnabled = false
    @State private var showingRegionPicker = false
    @State private var showingFullScreen = false

    // 1) All raw region names from VM
    private var rawRegions: [String] {
        vm.regions.map(\.name)
    }
    // 2) Strip off “－…” or “-…” to get each base region
    private var baseRegions: [String] {
        let bases = rawRegions.map { name -> String in
            if let idx = name.firstIndex(where: { $0 == "－" || $0 == "-" }) {
                return String(name[..<idx])
            }
            return name
        }
        return Array(Set(bases)).sorted()
    }

    enum ChannelType: String, CaseIterable, Identifiable {
        case all = "All", modern = "现代渠道", traditional = "传统渠道"
        var id: String { rawValue }
    }

    @State private var selectedBaseRegions: Set<String> = []
    @State private var channelType: ChannelType = .all

    // Expand a base + channel into actual region names
    private func expandedRegions() -> [String] {
        baseRegions.flatMap { base in
            switch channelType {
            case .all:
                return rawRegions.filter { $0.hasPrefix(base) }
            case .modern:
                return rawRegions.filter {
                    $0 == base ||
                    $0 == "\(base)－现代渠道" ||
                    $0 == "\(base)-现代渠道"
                }
            case .traditional:
                return rawRegions.filter {
                    $0 == base ||
                    $0 == "\(base)－传统渠道" ||
                    $0 == "\(base)-传统渠道"
                }
            }
        }
    }

    var body: some View {
        VStack(spacing: 16) {
            // — Region Selection Button —
            HStack {
                Button(action: { showingRegionPicker = true }) {
                    HStack {
                        Image(systemName: "map")
                        Text(
                          selectedBaseRegions.isEmpty
                          ? (translateEnabled ? "Select Regions…" : "请选择区域")
                          : selectedBaseRegions
                              .map { translateEnabled
                                  ? TranslationService.shared.translateRegion($0)
                                  : $0
                              }
                              .joined(separator: ", ")
                        )
                        .lineLimit(1)
                        .truncationMode(.tail)
                    }
                    .padding(8)
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
                Spacer()
            }
            .padding(.horizontal)

            // — Channel Picker —
            Picker("Channel", selection: $channelType) {
                ForEach(ChannelType.allCases) { chan in
                    let title = translateEnabled
                        ? TranslationService.shared.translateChannel(chan.rawValue)
                        : chan.rawValue
                    Text(title).tag(chan)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)

            // — Pie Cards —
            ScrollView {
                VStack(spacing: 24) {
                    ForEach(
                        expandedRegions().filter { fullRegion in
                            let base = String(fullRegion.split(whereSeparator: { $0 == "－" || $0 == "-" }).first!)
                            return selectedBaseRegions.contains(base)
                        },
                        id: \.self
                    ) { region in
                        // instantiate card
                        let card = PieWithLegendCard(
                            region: region,
                            scores: vm.scores,
                            channel: channelType,
                            translateEnabled: translateEnabled
                        )
                        // only show if it actually has data
                        if card.hasData {
                            card
                              .background(Color.white)
                              .cornerRadius(16)
                              .shadow(radius: 4)
                              .padding(.horizontal)
                        }
                    }
                }
                .padding(.vertical)
            }
        }
        .navigationTitle(translateEnabled ? "品牌偏好" : "Brand Preference")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button { showingFullScreen = true } label: {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                }
            }
        }
        .sheet(isPresented: $showingRegionPicker) {
            RegionPickerView(
                baseRegions: baseRegions,
                selected: $selectedBaseRegions,
                translateEnabled: translateEnabled
            )
        }
        .fullScreenCover(isPresented: $showingFullScreen) {
            FullscreenPieView(
                scores: vm.scores,
                regions: Set(expandedRegions()),
                channel: channelType,
                translateEnabled: translateEnabled,
                dismiss: { showingFullScreen = false }
            )
        }
    }
}

// MARK: PieWithLegendCard

struct PieWithLegendCard: View {
    let region: String
    let scores: [Score]
    let channel: GraphTabView.ChannelType
    let translateEnabled: Bool

    /// Raw brand/value pairs — **excluding** `高端奶`
    private var rawSlices: [(cn: String, value: Double)] {
        let filtered = scores.filter {
            $0.region == region &&
            $0.brand != "高端奶" &&
            (channel == .all || $0.region.contains(channel.rawValue))
        }
        return Dictionary(grouping: filtered, by: \.brand)
            .mapValues { $0.reduce(0) { $0 + $1.numericScore } }
            .map { ($0.key, $0.value) }
    }

    /// Translate + sort
    private var slices: [(brand: String, value: Double)] {
        rawSlices
            .map { cn, total in
                let name = translateEnabled
                    ? TranslationService.shared.translateBrand(cn)
                    : cn
                return (brand: name, value: total)
            }
            .sorted { $0.value > $1.value }
    }

    /// Distinct color per brand
    private var brandColors: [String: Color] {
        let palette: [Color] = [.pink, .green, .blue, .orange, .purple, .yellow]
        return Dictionary(uniqueKeysWithValues:
            slices.enumerated().map { idx, slice in
                (slice.brand, palette[idx % palette.count])
            }
        )
    }

    /// Expose empty check
    var hasData: Bool { !rawSlices.isEmpty }

    var body: some View {
        VStack(spacing: 12) {
            Text(translateEnabled
                    ? TranslationService.shared.translateRegion(region)
                    : region)
                .font(.headline)

            if #available(iOS 16.0, *) {
                Chart {
                    ForEach(slices, id: \.brand) { slice in
                        if #available(iOS 17.0, *) {
                            SectorMark(
                                angle: .value("Value", slice.value),
                                innerRadius: .ratio(0.4),
                                angularInset: 1
                            )
                            .foregroundStyle(brandColors[slice.brand]!)
                        }
                    }
                }
                .chartLegend(.hidden)
                .frame(height: 180)
            } else {
                Text("iOS 16+ required")
            }

            // legend
            VStack(alignment: .leading, spacing: 6) {
                ForEach(slices, id: \.brand) { slice in
                    HStack {
                        Rectangle()
                            .fill(brandColors[slice.brand]!)
                            .frame(width: 16, height: 16)
                            .cornerRadius(2)
                        Text(slice.brand)
                            .font(.caption)
                        Spacer()
                        Text("\(Int(slice.value))")
                            .font(.caption2.monospacedDigit())
                            .foregroundColor(.gray)
                    }
                }
            }
            .padding(.horizontal)
            .padding(.bottom, 12)
        }
        .padding(.top, 12)
    }
}

// MARK: RegionPickerView

struct RegionPickerView: View {
    let baseRegions: [String]
    @Binding var selected: Set<String>
    let translateEnabled: Bool
    @Environment(\.presentationMode) var presentationMode

    private let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(baseRegions, id: \.self) { base in
                        let isOn = selected.contains(base)
                        Button(action: {
                            if isOn { selected.remove(base) }
                            else    { selected.insert(base) }
                        }) {
                            Text(
                                translateEnabled
                                    ? TranslationService.shared.translateRegion(base)
                                    : base
                            )
                            .font(.body)
                            .foregroundColor(isOn ? .white : .primary)
                            .padding(10)
                            .background(isOn ? Color.accentColor : Color.gray.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle(translateEnabled ? "Choose Regions": "选择区域")
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(translateEnabled ? "Done" : "完成") {
                        presentationMode.wrappedValue.dismiss()
                    }
                }
            }
        }
    }
}


// MARK: RegionToggleBar

private struct RegionToggleBar: View {
    let options: [String]
    @Binding var selected: Set<String>
    let translateEnabled: Bool

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(options, id: \.self) { region in
                    let title = translateEnabled
                        ? TranslationService.shared.translateRegion(region)
                        : region
                    let isOn = selected.contains(region)
                    Button {
                        if isOn { selected.remove(region) }
                        else    { selected.insert(region) }
                    } label: {
                        Text(title)
                            .font(.caption2.bold())
                            .foregroundColor(isOn ? .white : .primary)
                            .padding(.vertical, 6)
                            .padding(.horizontal, 12)
                            .background(
                                Capsule().fill(
                                    isOn
                                        ? Color.accentColor
                                        : Color.gray.opacity(0.2)
                                )
                            )
                    }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: FullscreenPieView

struct FullscreenPieView: View {
    let scores: [Score]
    let regions: Set<String>
    let channel: GraphTabView.ChannelType
    let translateEnabled: Bool
    let dismiss: () -> Void

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    ForEach(Array(regions), id: \.self) { region in
                        PieWithLegendCard(
                            region: region,
                            scores: scores,
                            channel: channel,
                            translateEnabled: translateEnabled
                        )
                        .frame(height: 300)
                    }
                }
                .padding()
            }
            .navigationTitle("Full-Screen Pies")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done", action: dismiss)
                }
            }
        }
    }
}
