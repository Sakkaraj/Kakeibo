//
//  SettingsView.swift
//  Kakeibo
//
//  Created by Sakkaraj Tuwajit on 17/11/26.
//

import SwiftUI

struct SettingsView: View {
    @AppStorage("appTheme") private var theme: AppTheme = .system
    @AppStorage("receiptLanguage") private var receiptLanguage: ReceiptLanguage = .fromDevice
    
    var body: some View {
        Form {
            Picker("Appearance", selection: $theme) {
                ForEach(AppTheme.allCases) {option in
                    Text(option.label).tag(option)
                }
            }
            Picker("Receipt language", selection: $receiptLanguage) {
                ForEach(ReceiptLanguage.allCases) { language in
                    Text(language.label).tag(language)
                }
            }
        }
        .navigationTitle("Settings")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        SettingsView()
    }
}
