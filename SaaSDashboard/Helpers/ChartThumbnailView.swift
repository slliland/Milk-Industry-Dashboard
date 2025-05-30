//
//  ChartThumbnailView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

//
//  ChartThumbnailView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

import SwiftUI
import Charts    // iOS 16+

struct ChartThumbnailView: View {
    @StateObject private var service = ForecastService()
    @State private var showFull = false
    
    var body: some View {
        Group {
            if service.isLoading {
                ProgressView()
                    .frame(height: 100)
            } else if service.points.isEmpty {
                Text("No data")
                    .frame(height: 100)
            } else {
                if #available(iOS 16.0, *) {
                    // Thumbnail: fixed height, clipped
                    Chart {
                        ForEach(service.points) { pt in
                            if let date = pt.date,
                               let yhat = pt.yhat {
                                LineMark(
                                    x: .value("Date", date),
                                    y: .value("Forecast", yhat)
                                )
                                .interpolationMethod(.catmullRom)
                            }
                        }
                    }
                    .frame(height: 100)
                    .clipped()
                    .onTapGesture { showFull = true }
                    .sheet(isPresented: $showFull) {
                        ForecastDetailView(service: service)
                    }
                } else {
                    // Fallback for iOS <16
                    Text("Preview requires iOS 16+")
                        .frame(height: 100)
                }
            }
        }
        .onAppear { service.loadForecast() }
    }
}
