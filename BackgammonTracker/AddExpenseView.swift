//
//  AddExpenseView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct AddExpenseView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    
    @State private var date = Date()
    @State private var amount = ""
    @State private var reason = ""
    @State private var currency = "USD"
    
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(languageManager.localizedString("expense_details")) {
                    DatePicker(languageManager.localizedString("expense_date"), selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    HStack {
                        Text(languageManager.localizedString("expense_amount"))
                        Spacer()
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    TextField(languageManager.localizedString("expense_reason"), text: $reason)
                }
                
                Section(languageManager.localizedString("currency")) {
                    Picker(languageManager.localizedString("currency"), selection: $currency) {
                        ForEach(currencies, id: \.self) { curr in
                            Text("\(curr) - \(languageManager.localizedCurrencyName(curr))").tag(curr)
                        }
                    }
                }
            }
            .navigationTitle(languageManager.localizedString("add_expense"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString("cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("save")) {
                        saveExpense()
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
    }
    
    private func saveExpense() {
        let expense = Expense(
            date: date,
            amount: Double(amount) ?? 0,
            reason: reason,
            currency: currency
        )
        
        modelContext.insert(expense)
        try? modelContext.save()
        dismiss()
    }
}

struct EditExpenseView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    let expense: Expense
    @State private var date: Date
    @State private var amount: String
    @State private var reason: String
    @State private var currency: String
    
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    
    init(expense: Expense) {
        self.expense = expense
        self._date = State(initialValue: expense.date)
        self._amount = State(initialValue: String(expense.amount))
        self._reason = State(initialValue: expense.reason)
        self._currency = State(initialValue: expense.currency)
    }
    
    var body: some View {
        NavigationView {
            Form {
                Section(languageManager.localizedString("expense_details")) {
                    DatePicker(languageManager.localizedString("expense_date"), selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    HStack {
                        Text(languageManager.localizedString("expense_amount"))
                        Spacer()
                        TextField("0.00", text: $amount)
                            .keyboardType(.decimalPad)
                            .multilineTextAlignment(.trailing)
                    }
                    
                    TextField(languageManager.localizedString("expense_reason"), text: $reason)
                }
                
                Section(languageManager.localizedString("currency")) {
                    Picker(languageManager.localizedString("currency"), selection: $currency) {
                        ForEach(currencies, id: \.self) { curr in
                            Text("\(curr) - \(languageManager.localizedCurrencyName(curr))").tag(curr)
                        }
                    }
                }
                
                Section {
                    Button(languageManager.localizedString("delete_expense")) {
                        modelContext.delete(expense)
                        try? modelContext.save()
                        dismiss()
                    }
                    .foregroundColor(.red)
                }
            }
            .navigationTitle(languageManager.localizedString("edit_expense"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString("cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("save")) {
                        saveExpense()
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
    }
    
    private func saveExpense() {
        expense.date = date
        expense.amount = Double(amount) ?? 0
        expense.reason = reason
        expense.currency = currency
        
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddExpenseView()
        .modelContainer(for: [Expense.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
