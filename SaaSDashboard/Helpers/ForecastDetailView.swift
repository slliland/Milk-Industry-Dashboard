//
//  ForecastDetailView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

import SwiftUI
import Charts

struct ForecastDetailView: View {
    @ObservedObject var service: ForecastService
    
    var body: some View {
        NavigationView {
            ScrollView([.horizontal, .vertical]) {
                if #available(iOS 16.0, *) {
                    Chart {
                        ForEach(service.points) { pt in
                            if let date = pt.date,
                               let yhat = pt.yhat,
                               let low = pt.yhat_lower,
                               let high = pt.yhat_upper {
                                LineMark(
                                    x: .value("Date", date),
                                    y: .value("Forecast", yhat)
                                )
                                .interpolationMethod(.catmullRom)
                                
                                AreaMark(
                                    x: .value("Date", date),
                                    yStart: .value("Lower", low),
                                    yEnd:   .value("Upper", high)
                                )
                                .opacity(0.2)
                            }
                        }
                    }
                    .frame(
                        width: max(
                            CGFloat(service.points.count) * 40,
                            UIScreen.main.bounds.width
                        ),
                        height: 300
                    )
                } else {
                    Text("Upgrade to iOS 16 for charts")
                        .multilineTextAlignment(.center)
                        .padding()
                }
            }
            .navigationTitle("Full Forecast")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Close") {
                        // Dismiss the modal
                        UIApplication.shared.windows.first?.rootViewController?
                            .dismiss(animated: true, completion: nil)
                    }
                }
            }
        }
    }
}
