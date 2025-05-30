//  FullscreenChartView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//  Updated 06/xx/25 – simplified for compiler speed and cleaner style

import SwiftUI
import Charts

struct FullscreenChartView: View {
    let yearSales: [String: [Sale]]
    let selectedYears: Set<String>
    let dismiss: () -> Void

    @State private var localSelected = Set<String>()

    var body: some View {
        ZStack {
            // MARK: 1) Blurred Dimmed Backdrop
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .background(.ultraThinMaterial)

            // MARK: 2) Content Card
            VStack(spacing: 24) {
                // Close button
                HStack {
                    Spacer()
                    CloseButton(action: dismiss)
                }

                // Title
                Text("High-End Milk Trends")
                    .font(.title2.bold())
                    .foregroundColor(.black)

                // Year toggles row
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 12) {
                        ForEach(yearSales.keys.sorted(), id: \.self) { year in
                            PillButton(
                                label: "’\(year)",
                                isOn: localSelected.contains(year)
                            ) {
                                if localSelected.contains(year) {
                                    localSelected.remove(year)
                                } else {
                                    localSelected.insert(year)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)
                }

                // Chart area
                ScrollView(.horizontal, showsIndicators: true) {
                    GraphView(
                        yearSales: yearSales,
                        selectedYears: localSelected
                    )
                    .frame(
                        width: UIScreen.main.bounds.width * 1.3,
                        height: UIScreen.main.bounds.height * 0.45
                    )
                }

                Spacer()
            }
            .padding(.vertical, 32)
            .padding(.horizontal, 16)
            .background(CardBackground())
            .onAppear {
                localSelected = selectedYears
            }
            .transition(.move(edge: .bottom))
            .animation(.spring(), value: localSelected)
        }
    }
}

// MARK: Close Button

private struct CloseButton: View {
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: "xmark")
                .font(.title2)
                .foregroundColor(.black)
                .padding(12)
                .background(Color.black.opacity(0.6))
                .clipShape(Circle())
        }
        .padding(.trailing, 8)
    }
}

// MARK: Pill Toggle

private struct PillButton: View {
    let label: String
    let isOn: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(label)
                .font(.subheadline.bold())
                .foregroundColor(isOn ? .black : .primary)
                .padding(.vertical, 8)
                .padding(.horizontal, 16)
        }
        .background {
            if isOn {
                LinearGradient(
                    colors: [Color.pink, Color.orange],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            } else {
                Color.white.opacity(0.2)
            }
        }
        .clipShape(Capsule())
    }
}

// MARK: Card Background

private struct CardBackground: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24, style: .continuous)
            .fill(Color.white.opacity(0.9))
            .background(.ultraThinMaterial)
    }
}
