//
//  SettingsView.swift
//  SaaSDashboard
//
//  Created by Yujian Song on 5/30/25.
//

import SwiftUI

struct SettingsView: View {
    // Persisted user setting
    @AppStorage("translateDataEnabled") private var translateEnabled: Bool = false

    var body: some View {
        NavigationView {
            Form {
                Section(header: Text("General")) {
                    Toggle(isOn: $translateEnabled) {
                        Label("Translate Data", systemImage: "globe")
                    }
                    .accessibility(identifier: "translateToggle")
                    Text(translateEnabled
                         ? "All Chinese text will be shown in English where available."
                         : "Data will be shown in its original language.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Section(header: Text("About")) {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text(Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0")
                    }
                }
            }
            .navigationTitle("Settings")
        }
    }
}

struct SettingsView_Previews: PreviewProvider {
    static var previews: some View {
        SettingsView()
    }
}
