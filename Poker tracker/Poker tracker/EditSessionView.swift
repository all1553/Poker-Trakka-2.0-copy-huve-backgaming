//
//  EditSessionView.swift
//  Poker tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct EditSessionView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    let session: PokerSession
    @State private var date: Date
    @State private var winAmount: String
    @State private var lossAmount: String
    @State private var gameType: String
    @State private var customGameType: String
    @State private var location: String
    @State private var notes: String
    @State private var currency: String
    @State private var isDebt: Bool
    @State private var debtAmount: String
    @State private var debtReason: String
    @State private var debtType: String
    @State private var isPaid: Bool
    @State private var settlementDate: Date
    
    private let gameTypes = ["Cash Game", "Tournament", "Sit & Go", "Multi Table", "Online Cash", "Online Tournament"]
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    private let debtTypes = ["Personal", "Business", "Gambling", "Other"]
    
    init(session: PokerSession) {
        self.session = session
        self._date = State(initialValue: session.date)
        self._winAmount = State(initialValue: String(session.winAmount))
        self._lossAmount = State(initialValue: String(session.lossAmount))
        self._gameType = State(initialValue: session.gameType)
        self._customGameType = State(initialValue: "")
        self._location = State(initialValue: session.location)
        self._notes = State(initialValue: session.notes)
        self._currency = State(initialValue: session.currency)
        self._isDebt = State(initialValue: session.isDebt)
        self._debtAmount = State(initialValue: String(session.debtAmount))
        self._debtReason = State(initialValue: session.debtReason)
        self._debtType = State(initialValue: session.debtType)
        self._isPaid = State(initialValue: session.isPaid)
        self._settlementDate = State(initialValue: session.settlementDate ?? Date())
    }
    
    private var netResult: Double {
        let win = Double(winAmount) ?? 0
        let loss = Double(lossAmount) ?? 0
        return win - loss
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(languageManager.localizedString("session_details")) {
                    DatePicker(languageManager.localizedString("date_time"), selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    HStack {
                        Text(languageManager.localizedString("win_amount"))
                        Spacer()
                        TextField("0.00", text: $winAmount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    HStack {
                        Text(languageManager.localizedString("loss_amount"))
                        Spacer()
                        TextField("0.00", text: $lossAmount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    if !winAmount.isEmpty || !lossAmount.isEmpty {
                        HStack {
                            Text(languageManager.localizedString("net_result"))
                            Spacer()
                            Text(String(format: "%.2f", netResult))
                                .foregroundColor(netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor())
                        }
                    }
                }
                
                Section(languageManager.localizedString("game_type")) {
                    Picker(languageManager.localizedString("game_type"), selection: $gameType) {
                        Text(languageManager.localizedString("select_game_type")).tag("")
                        ForEach(gameTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                        Text(languageManager.localizedString("custom")).tag("custom")
                    }
                    
                    if gameType == "custom" {
                        TextField(languageManager.localizedString("custom_game_type"), text: $customGameType)
                    }
                }
                
                Section(languageManager.localizedString("additional_info")) {
                    TextField(languageManager.localizedString("location"), text: $location)
                    
                    TextField(languageManager.localizedString("notes"), text: $notes, axis: .vertical)
                        .lineLimit(3...6)
                }
                
                Section(languageManager.localizedString("currency")) {
                    Picker(languageManager.localizedString("currency"), selection: $currency) {
                        ForEach(currencies, id: \.self) { curr in
                            Text("\(curr) - \(languageManager.localizedCurrencyName(curr))").tag(curr)
                        }
                    }
                }
                
                Section(languageManager.localizedString("debt_info")) {
                    Toggle(languageManager.localizedString("is_debt"), isOn: $isDebt)
                    
                    if isDebt {
                        HStack {
                            Text(languageManager.localizedString("debt_amount"))
                            Spacer()
                            TextField("0.00", text: $debtAmount)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        TextField(languageManager.localizedString("debt_reason"), text: $debtReason)
                        
                        Picker(languageManager.localizedString("debt_type"), selection: $debtType) {
                            Text(languageManager.localizedString("select_debt_type")).tag("")
                            ForEach(debtTypes, id: \.self) { type in
                                Text(type).tag(type)
                            }
                        }
                        
                        Toggle(languageManager.localizedString("paid"), isOn: $isPaid)
                        
                        if isPaid {
                            DatePicker(languageManager.localizedString("settlement_date"), selection: $settlementDate, displayedComponents: .date)
                        }
                    }
                }
                
                Section {
                    Button(languageManager.localizedString("delete_session")) {
                        modelContext.delete(session)
                        try? modelContext.save()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle(languageManager.localizedString("edit_session"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString("cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("save")) {
                        saveSession()
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
    }
    
    private func saveSession() {
        let finalGameType = gameType == "custom" ? customGameType : gameType
        
        session.date = date
        session.winAmount = Double(winAmount) ?? 0
        session.lossAmount = Double(lossAmount) ?? 0
        session.gameType = finalGameType
        session.location = location
        session.notes = notes
        session.currency = currency
        session.isDebt = isDebt
        session.debtAmount = Double(debtAmount) ?? 0
        session.debtReason = debtReason
        session.debtType = debtType
        session.isPaid = isPaid
        session.settlementDate = isPaid ? settlementDate : nil
        
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    EditSessionView(session: PokerSession())
        .modelContainer(for: [PokerSession.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
