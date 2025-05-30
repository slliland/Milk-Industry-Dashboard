//
//  KPIBox.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

import SwiftUI

private struct KPIBox: View {
    let title: String
    let value: String
    let icon: String

    var body: some View {
        VStack(alignment: .center, spacing: 8) {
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
        // no more .frame(maxWidth: .infinity)
    }
}
