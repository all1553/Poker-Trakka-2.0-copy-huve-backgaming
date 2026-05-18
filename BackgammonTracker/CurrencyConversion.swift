//
//  CurrencyConversion.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation

extension Session {
    func convertedNetResult(to currency: String) -> Double {
        return ExchangeRateManager.shared.convert(netResult, from: self.currency, to: currency)
    }
    
    func formattedCurrency(_ currency: String) -> String {
        let converted = convertedNetResult(to: currency)
        let symbol = ExchangeRateManager.shared.getCurrencySymbol(currency)
        return String(format: "%@%.2f", symbol, converted)
    }
}

extension Expense {
    func convertedAmount(to currency: String) -> Double {
        return ExchangeRateManager.shared.convert(amount, from: self.currency, to: currency)
    }
    
    func formattedCurrency(_ currency: String) -> String {
        let converted = convertedAmount(to: currency)
        let symbol = ExchangeRateManager.shared.getCurrencySymbol(currency)
        return String(format: "%@%.2f", symbol, converted)
    }
}

extension Debt {
    func convertedAmount(to currency: String) -> Double {
        return ExchangeRateManager.shared.convert(amount, from: self.currency, to: currency)
    }
    
    func formattedCurrency(_ currency: String) -> String {
        let converted = convertedAmount(to: currency)
        let symbol = ExchangeRateManager.shared.getCurrencySymbol(currency)
        return String(format: "%@%.2f", symbol, converted)
    }
}
