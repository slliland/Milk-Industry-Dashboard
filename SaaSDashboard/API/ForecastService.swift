//
//  ForecastService.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

// ForecastService.swift

import Foundation
import Combine

// 1. Allow yhat, yhat_lower, yhat_upper to be optional
struct ForecastPoint: Identifiable, Decodable {
    let id = UUID()
    let ds: String
    let yhat: Double?
    let yhat_lower: Double?
    let yhat_upper: Double?

    var date: Date? {
        // parse only true dates
        ISO8601DateFormatter().date(from: ds + "T00:00:00Z")
    }
}

class ForecastService: ObservableObject {
    @Published var points: [ForecastPoint] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    private var cancellables = Set<AnyCancellable>()

    func loadForecast(brand: Int = 1, region: Int = 1, months: Int = 12) {
        isLoading = true
        errorMessage = nil

        guard let url = URL(string:
            "http://localhost:4000/api/forecast?brand=\(brand)&region=\(region)&months=\(months)"
        ) else {
            self.errorMessage = "Invalid URL"
            return
        }

        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [ForecastPoint].self, decoder: JSONDecoder())
            .map { raw in
                // 2. Filter out header + any with missing data
                raw.filter {
                    $0.ds.lowercased() != "ds" &&
                    $0.yhat != nil &&
                    $0.yhat_lower != nil &&
                    $0.yhat_upper != nil &&
                    $0.date != nil
                }
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                self.isLoading = false
                if case let .failure(error) = completion {
                    self.errorMessage = error.localizedDescription
                }
            } receiveValue: { valid in
                self.points = valid
            }
            .store(in: &cancellables)
    }
}
