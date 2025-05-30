//
//  ForecastView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

// ForecastView.swift

import SwiftUI
import Charts    // iOS 16+

struct ForecastView: View {
    @StateObject private var service = ForecastService()

    var body: some View {
        NavigationView {
            Group {
                if service.isLoading {
                    ProgressView("Loading…")
                } else if let error = service.errorMessage {
                    Text("Error: \(error)")
                        .foregroundColor(.red)
                } else {
                    if #available(iOS 16.0, *) {
                        Chart {
                            // 3. Only iterate over points we've validated
                            ForEach(service.points) { pt in
                                let date = pt.date!
                                LineMark(
                                    x: .value("Date", date),
                                    y: .value("Forecast", pt.yhat!)
                                )
                                .interpolationMethod(.catmullRom)

                                AreaMark(
                                    x: .value("Date", date),
                                    yStart: .value("Lower", pt.yhat_lower!),
                                    yEnd: .value("Upper", pt.yhat_upper!)
                                )
                                .opacity(0.2)
                            }
                        }
                        .chartXAxis {
                            AxisMarks(values: .automatic(desiredCount: 6))
                        }
                        .chartYAxis {
                            AxisMarks(position: .leading)
                        }
                    } else {
                        Text("Charts require iOS 16+. Please upgrade.")
                            .multilineTextAlignment(.center)
                            .padding()
                    }
                }
            }
            .navigationTitle("Sales Forecast")
            .onAppear { service.loadForecast() }
        }
    }
}
