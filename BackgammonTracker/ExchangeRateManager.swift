//
//  ExchangeRateManager.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation

class ExchangeRateManager {
    static let shared = ExchangeRateManager()
    
    // Exchange rates to USD (base currency for storage)
    private var exchangeRates: [String: Double] = [
        "USD": 1.0,
        "EUR": 0.92,
        "GBP": 0.79,
        "AED": 3.67,
        "JPY": 149.50,
        "CAD": 1.36,
        "AUD": 1.54,
        "CHF": 0.88,
        "AMD": 402.50
    ]
    
    private let customRatesKey = "customExchangeRates"
    
    private init() {
        loadCustomRates()
    }
    
    private func loadCustomRates() {
        if let data = UserDefaults.standard.data(forKey: customRatesKey),
           let customRates = try? JSONDecoder().decode([String: Double].self, from: data) {
            // Merge custom rates with defaults
            for (currency, rate) in customRates {
                exchangeRates[currency] = rate
            }
        }
    }
    
    func saveCustomRate(currency: String, rate: Double) {
        exchangeRates[currency] = rate
        var customRates: [String: Double] = [:]
        
        if let data = UserDefaults.standard.data(forKey: customRatesKey),
           let existing = try? JSONDecoder().decode([String: Double].self, from: data) {
            customRates = existing
        }
        
        customRates[currency] = rate
        
        if let data = try? JSONEncoder().encode(customRates) {
            UserDefaults.standard.set(data, forKey: customRatesKey)
        }
    }
    
    func getRate(for currency: String) -> Double {
        return exchangeRates[currency] ?? 1.0
    }
    
    func convert(_ amount: Double, from sourceCurrency: String, to targetCurrency: String) -> Double {
        guard let sourceRate = exchangeRates[sourceCurrency],
              let targetRate = exchangeRates[targetCurrency] else {
            return amount
        }
        
        // Convert to USD first, then to target currency
        let amountInUSD = amount / sourceRate
        return amountInUSD * targetRate
    }
    
    func getCurrencySymbol(_ currency: String) -> String {
        switch currency {
        case "USD": return "$"
        case "EUR": return "€"
        case "GBP": return "£"
        case "AED": return "AED "
        case "JPY": return "¥"
        case "CAD": return "C$"
        case "AUD": return "A$"
        case "CHF": return "CHF "
        case "AMD": return "֏"
        default: return "$"
        }
    }
}
