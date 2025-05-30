//  DashboardViewModel.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 05/23/25.
//  Updated 06/xx/25 – fixed translation & grouping errors

import Foundation
import Combine
import SwiftUI

final class DashboardViewModel: ObservableObject {
    // Raw data from API
    @Published var brands:  [Brand]  = []
    @Published var regions: [Region] = []
    @Published var periods: [Period] = []
    @Published var scores:  [Score]  = []

    // Processed series
    @Published var sales: [Sale] = []
    @Published var yearSales: [String: [Sale]] = [:]

    // Insights
    @Published var topProduct: (name: String, salesCount: Int) = ("–", 0)

    // Loading state
    @Published var isLoading = false

    private var cancellables = Set<AnyCancellable>()

    // Toggle from Settings
    @AppStorage("translateDataEnabled") private var translateEnabled = false

    init() {
        loadAll()
    }

    func loadAll() {
        isLoading = true

        // 1) Fetch brands, regions, periods
        Publishers.Zip3(
            APIService.shared.fetchBrands(),
            APIService.shared.fetchRegions(),
            APIService.shared.fetchPeriods()
        )
        .flatMap { [weak self] brands, regions, periods -> AnyPublisher<[Score], Error> in
            guard let self = self else {
                return Just([]).setFailureType(to: Error.self).eraseToAnyPublisher()
            }

            // Store raw decoded data
            self.brands = brands
            self.regions = regions
            self.periods = periods

            // Now fetch scores
            return APIService.shared.fetchScores()
        }
        .receive(on: DispatchQueue.main)
        .sink { [weak self] completion in
            guard let self = self else { return }
            self.isLoading = false
            if case .failure(let err) = completion {
                print("❌ VM API error:", err)
            }
        } receiveValue: { [weak self] fetchedScores in
            guard let self = self else { return }
            self.scores = fetchedScores
            self.computeSales()
            self.computeInsights()
        }
        .store(in: &cancellables)
    }

    private func computeSales() {
        // Filter nationwide
        let national = scores.filter { $0.region == "全国" }

        // Group by period code (lowercased)
        let totalsAll = Dictionary(
            grouping: national,
            by: { $0.period.lowercased() }
        )
        .mapValues { arr in
            arr.reduce(0) { $0 + $1.numericScore }
        }

        // Sort periods by ID
        let sortedPeriods = periods.sorted { $0.id < $1.id }

        // Build `sales` array
        var allData: [Sale] = []
        for per in sortedPeriods {
            let key = per.code.lowercased()
            guard let total = totalsAll[key] else { continue }
            let label = translateEnabled
                ? TranslationService.shared.translateMonth(String(per.label.prefix(3)))
                : per.label
            allData.append(.init(
                sales: CGFloat(total),
                weekDay: label,
                periodCode: key
            ))
        }
        sales = allData

        // Now similarly for “高端奶”
        let highEndScores = scores.filter {
            $0.region == "全国" && $0.brand == "高端奶"
        }
        let totalsHigh = Dictionary(
            grouping: highEndScores,
            by: { $0.period.lowercased() }
        )
        .mapValues { arr in
            arr.reduce(0) { $0 + $1.numericScore }
        }

        var highData: [Sale] = []
        for per in sortedPeriods {
            let key = per.code.lowercased()
            guard let total = totalsHigh[key] else { continue }
            let label = translateEnabled
                ? TranslationService.shared.translateMonth(String(per.label.prefix(3)))
                : per.label
            highData.append(.init(
                sales: CGFloat(total),
                weekDay: label,
                periodCode: key
            ))
        }

        // Group high-end by year suffix
        yearSales = Dictionary(
            grouping: highData,
            by: { String($0.periodCode.suffix(2)) }
        )
    }

    private func computeInsights() {
        // Exclude 高端奶
        let filtered = scores.filter {
            $0.region == "全国" && $0.brand != "高端奶"
        }

        // Group by brand name
        let byBrand = Dictionary(
            grouping: filtered,
            by: { $0.brand }
        )
        .mapValues { arr in
            arr.reduce(0) { $0 + Int($1.numericScore) }
        }

        // Pick top
        if let (brand, count) = byBrand.max(by: { $0.value < $1.value }) {
            let display = translateEnabled
                ? TranslationService.shared.translateBrand(brand)
                : brand
            topProduct = (display, count)
        } else {
            topProduct = ("–", 0)
        }
    }
}
