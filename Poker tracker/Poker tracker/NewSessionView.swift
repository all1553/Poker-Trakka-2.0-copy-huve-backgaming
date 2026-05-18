//
//  NewSessionView.swift
//  Poker tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct NewSessionView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    
    @State private var date = Date()
    @State private var winAmount = ""
    @State private var lossAmount = ""
    @State private var gameType = ""
    @State private var customGameType = ""
    @State private var location = ""
    @State private var notes = ""
    @State private var currency = "USD"
    @State private var isDebt = false
    @State private var debtAmount = ""
    @State private var debtReason = ""
    @State private var debtType = "I owe"
    @State private var isPaid = false
    @State private var settlementDate = Date()
    
    private let gameTypes = ["Cash Game", "Tournament", "Sit & Go", "Multi Table", "Online Cash", "Online Tournament"]
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    private let debtTypes = ["I owe", "They owe"]
    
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
                
                Section("Debt Info") {
                    Toggle("Is Debt", isOn: $isDebt)
                    
                    if isDebt {
                        HStack {
                            Text("Debt Amount")
                            Spacer()
                            TextField("0.00", text: $debtAmount)
                                .keyboardType(.decimalPad)
                                .multilineTextAlignment(.trailing)
                        }
                        
                        TextField("Debt Reason", text: $debtReason)
                        
                        Picker("Debt Type", selection: $debtType) {
                            ForEach(debtTypes, id: \.self) { type in
                                Text(type).tag(type)
                            }
                        }
                        
                        Toggle("Paid", isOn: $isPaid)
                        
                        if isPaid {
                            DatePicker("Settlement Date", selection: $settlementDate, displayedComponents: .date)
                        }
                    }
                }
            }
            .navigationTitle(languageManager.localizedString("new_session"))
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
        
        let session = PokerSession(
            date: date,
            winAmount: Double(winAmount) ?? 0,
            lossAmount: Double(lossAmount) ?? 0,
            gameType: finalGameType,
            location: location,
            notes: notes,
            currency: currency,
            isDebt: isDebt,
            debtAmount: Double(debtAmount) ?? 0,
            debtReason: debtReason,
            debtType: debtType,
            isPaid: isPaid,
            settlementDate: isPaid ? settlementDate : nil
        )
        
        modelContext.insert(session)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    NewSessionView()
        .modelContainer(for: [PokerSession.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
