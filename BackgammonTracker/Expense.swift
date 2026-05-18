//
//  Expense.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation
import SwiftData

@Model
final class Expense {
    var id: UUID
    var date: Date
    var amount: Double
    var reason: String
    var currency: String
    
    var formattedDate: String {
        let formatter = LanguageManager.shared.localizedDateFormatter()
        return formatter.string(from: date)
    }
    
    init(date: Date = Date(), amount: Double = 0, reason: String = "", currency: String = "USD") {
        self.id = UUID()
        self.date = date
        self.amount = amount
        self.reason = reason
        self.currency = currency
    }
}
