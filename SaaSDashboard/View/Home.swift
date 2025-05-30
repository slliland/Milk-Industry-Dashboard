//
//  Home.swift
//  SaaSDashboard
//
//  Created by Shameem Reza on 15/3/22.
//  Updated 05/30/25 – KPI summary + thumbnail chart + horizontal margins + blurred header
//

import SwiftUI

struct Home: View {
    @StateObject private var vm = DashboardViewModel()
    @State private var selectedYears: Set<String> = []
    @State private var showingFullScreen = false

    private var totalVolume: CGFloat { vm.sales.reduce(0) { $0 + $1.sales } }
    private var averageVolume: CGFloat {
        guard !vm.sales.isEmpty else { return 0 }
        return totalVolume / CGFloat(vm.sales.count)
    }
    private var years: [String] { vm.yearSales.keys.sorted() }

    var body: some View {
        ZStack {
            Color("BG").ignoresSafeArea()

            if vm.isLoading {
                ProgressView().scaleEffect(1.5)
            } else {
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 18) {
                        header
                        kpiSummary

                        // ── Chart + toggles card with thumbnail ─────────────────
                        ZStack(alignment: .bottomTrailing) {
                            VStack(spacing: 12) {
                                HStack { Spacer()
                                    Text("Sales")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                }

                                // Year toggles
                                ScrollView(.horizontal, showsIndicators: false) {
                                    HStack(spacing: 12) {
                                        ForEach(years, id: \.self) { y in
                                            Button {
                                                if selectedYears.contains(y) {
                                                    selectedYears.remove(y)
                                                } else {
                                                    selectedYears.insert(y)
                                                }
                                            } label: {
                                                Text("’\(y)")
                                                    .font(.caption.bold())
                                                    .padding(.vertical, 6)
                                                    .padding(.horizontal, 12)
                                                    .background(
                                                        selectedYears.contains(y)
                                                            ? Color.accentColor.opacity(0.2)
                                                            : Color.clear
                                                    )
                                                    .cornerRadius(8)
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 4)
                                }

                                // Thumbnail GraphView
                                Button {
                                    showingFullScreen = true
                                } label: {
                                    GraphView(
                                        yearSales: vm.yearSales,
                                        selectedYears: selectedYears,
                                        thumbnail: true
                                    )
                                    .aspectRatio(16/9, contentMode: .fill)
                                    .frame(height: 140)
                                    .clipped()
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                                    )
                                    .cornerRadius(12)
                                }

                                HStack {
                                    Text("Period")
                                        .font(.caption2)
                                        .foregroundColor(.gray)
                                    Spacer()
                                }
                            }
                            .padding()
                            .background(Color.white)
                            .cornerRadius(18)
                            .shadow(color: Color.black.opacity(0.05),
                                    radius: 8, x: 0, y: 4)
                            .padding(.top, 16)

                            // Full-screen expand button
                            Button {
                                showingFullScreen = true
                            } label: {
                                Image(systemName: "arrow.up.left.and.arrow.down.right")
                                    .padding(8)
                                    .background(Color.white.opacity(0.8))
                                    .clipShape(Circle())
                            }
                            .padding(12)
                        }
                        .onAppear {
                            selectedYears = Set(vm.yearSales.keys)
                        }

                        industryInsights
                        topSellingBrand
                    }
                    // ── Horizontal + vertical margins for all cards ────────────────
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                }
            }
        }
        // Full-screen overlay
        .fullScreenCover(isPresented: $showingFullScreen) {
            FullscreenChartView(
                yearSales: vm.yearSales,
                selectedYears: selectedYears,
                dismiss: { showingFullScreen = false }
            )
        }
    }

    // MARK: Blurred Header
    private var header: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 18)
                .fill(.ultraThinMaterial)
                .shadow(radius: 5, x: 0, y: 2)

            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Milk Industry Dashboard")
                        .font(.title.bold())
                    Text("Key metrics & insights")
                        .font(.subheadline)
                        .foregroundColor(.gray)
                }
                Spacer()
                Button { } label: {
                    Image(systemName: "bell")
                        .font(.title2)
                        .foregroundColor(.gray)
                        .overlay(
                            Text("2")
                                .font(.caption2.bold())
                                .foregroundColor(.white)
                                .padding(6)
                                .background(Color.pink)
                                .clipShape(Circle())
                                .offset(x: 10, y: -10)
                        )
                }
                .padding(8)
                .background(.ultraThinMaterial)
                .clipShape(Circle())
            }
            .padding()
        }
        // no maxWidth: respects the parent VStack's padding
    }

    // MARK: KPI Summary
    private var kpiSummary: some View {
        HStack {
            KPIBox(title: "Total Volume",
                   value: "\(Int(totalVolume))",
                   icon: "sum")
            Spacer()
            KPIBox(title: "Avg. Volume",
                   value: "\(Int(averageVolume))",
                   icon: "chart.bar")
            Spacer()
            KPIBox(title: "Top Brand",
                   value: vm.topProduct.name,
                   icon: "star.fill")
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
        .padding(.bottom, -25)
    }
    
    // MARK: Industry Insights
    private var industryInsights: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Industry Insights")
                .font(.headline)

            if vm.sales.count >= 2 {
                let prev = vm.sales[vm.sales.count - 2].sales
                let last = vm.sales.last!.sales
                let mom = (last - prev) / prev * 100
                let momString = String(format: "%.1f%%", mom)

                Text("• MoM Sales Change: \(momString)")
                    .fontWeight(.bold)
                    .foregroundColor(mom >= 0 ? .green : .red)
            }

            if let latest = vm.sales.last {
                Text("• Latest \(latest.weekDay) volume: \(Int(latest.sales))")
                    .fontWeight(.bold)
            }

            if let best = vm.sales
                .enumerated()
                .dropFirst()
                .map({ idx, sale in
                    let prior = vm.sales[idx - 1].sales
                    return (day: sale.weekDay, change: (sale.sales - prior) / prior * 100)
                })
                .max(by: { lhs, rhs in
                    lhs.change < rhs.change
                })
            {
                let bestString = String(format: "%.1f%%", best.change)
                Text("• Fastest-growing: \(best.day) (\(bestString))")
                    .fontWeight(.bold)
            }
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
    }

    // MARK: Top Selling Brand
    private var topSellingBrand: some View {
        VStack {
            HStack {
                Text("Top Selling Brand")
                    .font(.callout.bold())
                Spacer()
            }
            HStack(spacing: 15) {
                Image(systemName: "bag.fill")
                    .font(.title2)
                    .foregroundColor(.pink)
                    .padding(12)
                    .background(Color.gray.opacity(0.25))
                    .clipShape(Circle())
                VStack(alignment: .leading, spacing: 6) {
                    Text(vm.topProduct.name)
                        .fontWeight(.bold)
                    Text("\(vm.topProduct.salesCount) units")
                        .font(.caption2)
                        .foregroundColor(.gray)
                }
                Spacer()
            }
            .padding(.top, 8)
        }
        .padding()
        .background(Color.white)
        .cornerRadius(18)
    }
}

// MARK: Reusable KPI box
private struct KPIBox: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.pink)
                .padding(8)
                .background(Color.gray.opacity(0.2))
                .clipShape(Circle())
            Text(value)
                .font(.title3.bold())
            Text(title)
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

struct Home_Previews: PreviewProvider {
    static var previews: some View {
        Home()
    }
}
