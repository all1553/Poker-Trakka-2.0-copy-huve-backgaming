//
//  PokerSession.swift
//  Poker tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation
import SwiftData

@Model
final class PokerSession {
    var id: UUID
    var date: Date
    var winAmount: Double
    var lossAmount: Double
    var gameType: String
    var location: String
    var notes: String
    var currency: String
    var isDebt: Bool
    var debtAmount: Double
    var debtReason: String
    var debtType: String
    var isPaid: Bool
    var settlementDate: Date?
    
    var netResult: Double {
        return winAmount - lossAmount
    }
    
    var isWin: Bool {
        return netResult > 0
    }
    
    var formattedDate: String {
        let formatter = LanguageManager.shared.localizedDateFormatter()
        return formatter.string(from: date)
    }
    
    init(date: Date = Date(), winAmount: Double = 0, lossAmount: Double = 0, gameType: String = "", location: String = "", notes: String = "", currency: String = "USD", isDebt: Bool = false, debtAmount: Double = 0, debtReason: String = "", debtType: String = "", isPaid: Bool = false, settlementDate: Date? = nil) {
        self.id = UUID()
        self.date = date
        self.winAmount = winAmount
        self.lossAmount = lossAmount
        self.gameType = gameType
        self.location = location
        self.notes = notes
        self.currency = currency
        self.isDebt = isDebt
        self.debtAmount = debtAmount
        self.debtReason = debtReason
        self.debtType = debtType
        self.isPaid = isPaid
        self.settlementDate = settlementDate
    }
}
