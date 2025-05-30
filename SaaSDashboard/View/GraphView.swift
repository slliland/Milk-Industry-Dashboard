//  GraphView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 05/30/25.
//  Updated 06/xx/25 – horizontal scrolling chart


import SwiftUI
import Charts

struct GraphView: View {
    let yearSales: [String: [Sale]]
    let selectedYears: Set<String>
    var thumbnail: Bool = false   // NEW: toggle thumbnail mode

    // adjust widths/heights based on mode
    private var monthWidth: CGFloat { thumbnail ? 30 : 60 }
    private var chartContentHeight: CGFloat { thumbnail ? 120 : 300 }

    var body: some View {
        Group {
            if #available(iOS 16.0, *) {
                if thumbnail {
                    // Thumbnail: full 12-month chart, no scrolling
                    MonthYearChart(yearSales: yearSales, selectedYears: selectedYears)
                        .frame(
                            width: monthWidth * 12,
                            height: chartContentHeight
                        )
                        .padding(.vertical, 8)
                } else {
                    // Full: scrollable both directions
                    ScrollView([.horizontal, .vertical], showsIndicators: true) {
                        MonthYearChart(yearSales: yearSales, selectedYears: selectedYears)
                            .frame(
                                width: monthWidth * 12,
                                height: chartContentHeight
                            )
                            .padding(.vertical, 16)
                    }
                }
            } else {
                // iOS 15 fallback: simple bar chart
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(flattenedData(), id: \.sale.id) { item in
                            VStack {
                                Rectangle()
                                    .fill(color(for: item.year))
                                    .frame(
                                        width: thumbnail ? 8 : 16,
                                        height: CGFloat(item.sale.sales) / 200_000
                                    )
                                Text(monthAbbrev(for: monthNumber(from: item.sale.periodCode)))
                                    .font(.caption2)
                            }
                        }
                    }
                    .padding(.vertical)
                }
                .frame(height: chartContentHeight)
            }
        }
        .frame(maxHeight: chartContentHeight)
    }

    private func flattenedData() -> [(year: String, sale: Sale)] {
        yearSales
            .filter { selectedYears.contains($0.key) }
            .flatMap { year, sales in
                sales.map { (year: year, sale: $0) }
            }
    }

    private func color(for year: String) -> Color {
        let all = Array(yearSales.keys).sorted()
        guard let idx = all.firstIndex(of: year) else { return .gray }
        let palette: [Color] = [.pink, .green, .blue, .orange]
        return palette[idx % palette.count]
    }

    private func monthNumber(from code: String) -> Int {
        switch code.prefix(3).lowercased() {
        case "jan": return 1; case "feb": return 2
        case "mar": return 3; case "apr": return 4
        case "may": return 5; case "jun": return 6
        case "jul": return 7; case "aug": return 8
        case "sep": return 9; case "oct": return 10
        case "nov": return 11; case "dec": return 12
        default:    return 0
        }
    }

    private func monthAbbrev(for num: Int) -> String {
        let names = ["Jan","Feb","Mar","Apr","May","Jun",
                     "Jul","Aug","Sep","Oct","Nov","Dec"]
        guard num >= 1 && num <= 12 else { return "" }
        return names[num - 1]
    }
}

@available(iOS 16.0, *)
private struct MonthYearChart: View {
    let yearSales: [String: [Sale]]
    let selectedYears: Set<String>

    private var plotData: [(year: String, sale: Sale, month: Int)] {
        var rows: [(String, Sale, Int)] = []
        for (year, sales) in yearSales where selectedYears.contains(year) {
            for sale in sales {
                let m = monthNumber(from: sale.periodCode)
                rows.append((year: year, sale: sale, month: m))
            }
        }
        return rows
    }

    var body: some View {
        Chart {
            ForEach(plotData, id: \.sale.id) { item in
                LineMark(
                    x: .value("Month", item.month),
                    y: .value("Sales", Double(item.sale.sales))
                )
                .foregroundStyle(by: .value("Year", item.year))
                .symbol(by: .value("Year", item.year))
                .interpolationMethod(.catmullRom)
            }
        }
        .chartXAxis {
            AxisMarks(values: Array(1...12)) { val in
                AxisValueLabel(monthAbbrev(for: val.as(Int.self) ?? 0))
            }
        }
        .chartYAxis { AxisMarks() }
        .chartLegend(position: .bottom)
    }

    private func monthNumber(from code: String) -> Int {
        switch code.prefix(3).lowercased() {
        case "jan": return 1; case "feb": return 2
        case "mar": return 3; case "apr": return 4
        case "may": return 5; case "jun": return 6
        case "jul": return 7; case "aug": return 8
        case "sep": return 9; case "oct": return 10
        case "nov": return 11; case "dec": return 12
        default:    return 0
        }
    }

    private func monthAbbrev(for num: Int) -> String {
        let names = ["Jan","Feb","Mar","Apr","May","Jun",
                     "Jul","Aug","Sep","Oct","Nov","Dec"]
        guard num >= 1 && num <= 12 else { return "" }
        return names[num - 1]
    }
}
