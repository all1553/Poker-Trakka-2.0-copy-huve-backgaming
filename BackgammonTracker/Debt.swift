//
//  Debt.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation
import SwiftData

@Model
final class Debt {
    var id: UUID
    var date: Date
    var amount: Double
    var reason: String
    var debtType: String // "I owe" or "They owe"
    var isPaid: Bool
    var settlementDate: Date?
    var currency: String
    
    init(date: Date = Date(), amount: Double = 0, reason: String = "", debtType: String = "I owe", isPaid: Bool = false, settlementDate: Date? = nil, currency: String = "USD") {
        self.id = UUID()
        self.date = date
        self.amount = amount
        self.reason = reason
        self.debtType = debtType
        self.isPaid = isPaid
        self.settlementDate = settlementDate
        self.currency = currency
    }
    
    var formattedDate: String {
        let formatter = LanguageManager.shared.localizedDateFormatter()
        return formatter.string(from: date)
    }
}
