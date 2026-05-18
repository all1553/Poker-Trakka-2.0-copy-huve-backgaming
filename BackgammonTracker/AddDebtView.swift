//
//  AddDebtView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct AddDebtView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    
    @State private var amount = ""
    @State private var reason = ""
    @State private var debtType = "I owe"
    @State private var currency = "USD"
    @State private var date = Date()
    
    private let debtTypes = ["I owe", "They owe"]
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    
    var body: some View {
        NavigationView {
            Form {
                Section("Debt Details") {
                    TextField("Amount", text: $amount)
                        .keyboardType(.decimalPad)
                    
                    TextField("Reason", text: $reason)
                    
                    Picker("Debt Type", selection: $debtType) {
                        ForEach(debtTypes, id: \.self) { type in
                            Text(type).tag(type)
                        }
                    }
                    
                    Picker("Currency", selection: $currency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text("\(currency) - \(languageManager.localizedCurrencyName(currency))").tag(currency)
                        }
                    }
                    
                    DatePicker("Date", selection: $date, displayedComponents: .date)
                }
            }
            .navigationTitle("Add Debt")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Save") {
                        saveDebt()
                    }
                    .disabled(amount.isEmpty || reason.isEmpty)
                }
            }
        }
    }
    
    private func saveDebt() {
        guard let amountValue = Double(amount) else { return }
        
        let debt = Debt(
            date: date,
            amount: amountValue,
            reason: reason,
            debtType: debtType,
            currency: currency
        )
        
        modelContext.insert(debt)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddDebtView()
        .modelContainer(for: [Debt.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
