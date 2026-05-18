//
//  CurrencyRateEditorView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI

struct CurrencyRateEditorView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    
    private let currencies = ["EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    @State private var selectedCurrency = "EUR"
    @State private var customRate = ""
    @State private var showingSaveAlert = false
    
    var body: some View {
        NavigationView {
            Form {
                Section("Select Currency to Edit") {
                    Picker("Currency", selection: $selectedCurrency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text(currency).tag(currency)
                        }
                    }
                }
                
                Section("Current Exchange Rate") {
                    HStack {
                        Text("1 USD =")
                        Spacer()
                        Text(String(format: "%.4f %@", ExchangeRateManager.shared.getRate(for: selectedCurrency), selectedCurrency))
                            .foregroundColor(.secondary)
                    }
                }
                
                Section("Custom Rate (per 1 USD)") {
                    HStack {
                        Text("1 USD =")
                        TextField("0.92", text: $customRate)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                        Text(selectedCurrency)
                    }
                }
                
                Section {
                    Button("Save Custom Rate") {
                        if let rate = Double(customRate) {
                            ExchangeRateManager.shared.saveCustomRate(currency: selectedCurrency, rate: rate)
                            showingSaveAlert = true
                        }
                    }
                    .foregroundColor(.blue)
                    .disabled(customRate.isEmpty || Double(customRate) == nil)
                    
                    Button("Reset to Default") {
                        if let defaultRate = getDefaultRate(for: selectedCurrency) {
                            ExchangeRateManager.shared.saveCustomRate(currency: selectedCurrency, rate: defaultRate)
                            showingSaveAlert = true
                        }
                    }
                    .foregroundColor(.orange)
                }
            }
            .navigationTitle("Currency Rates")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                let currentRate = ExchangeRateManager.shared.getRate(for: selectedCurrency)
                customRate = String(format: "%.4f", currentRate)
            }
            .onChange(of: selectedCurrency) { _, newCurrency in
                let currentRate = ExchangeRateManager.shared.getRate(for: newCurrency)
                customRate = String(format: "%.4f", currentRate)
            }
            .alert("Rate Saved", isPresented: $showingSaveAlert) {
                Button("OK") { }
            } message: {
                Text("Custom exchange rate for \(selectedCurrency) has been saved.")
            }
        }
    }
    
    private func getDefaultRate(for currency: String) -> Double? {
        let defaults: [String: Double] = [
            "EUR": 0.92,
            "GBP": 0.79,
            "AED": 3.67,
            "JPY": 149.50,
            "CAD": 1.36,
            "AUD": 1.54,
            "CHF": 0.88,
            "AMD": 402.50
        ]
        return defaults[currency]
    }
}

#Preview {
    CurrencyRateEditorView()
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
