//
//  SettingsView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct SettingsView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @AppStorage("appearanceMode") private var appearanceMode = "system"
    @AppStorage("textAdjustments") private var textAdjustments = false
    @State private var showingDeleteAlert = false
    @State private var showingRateEditor = false
    @State private var selectedCurrencyForEdit = "EUR"
    @State private var customRate = "0.92"
    @State private var showExchangeRates = false
    
    private let gameTypes = ["Cash Game", "Tournament", "Sit & Go", "Multi Table", "Online Cash", "Online Tournament"]
    private let locations = ["Las Vegas", "Monte Carlo", "Macau", "Atlantic City", "Online", "Home Game"]
    private let testCurrencies = ["USD", "EUR", "GBP", "AED"]
    private let currencies = ["USD", "EUR", "GBP", "AED", "JPY", "CAD", "AUD", "CHF", "AMD"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(languageManager.localizedString("language")) {
                    Picker(languageManager.localizedString("language"), selection: Binding(
                        get: { languageManager.currentLanguage },
                        set: { languageManager.setLanguage($0) }
                    )) {
                        Text("English").tag("en")
                        Text("Հայերեն").tag("hy")
                    }
                }
                
                Section(languageManager.localizedString("currency")) {
                    Picker(languageManager.localizedString("currency"), selection: $selectedCurrency) {
                        ForEach(currencies, id: \.self) { currency in
                            Text("\(currency) - \(languageManager.localizedCurrencyName(currency))").tag(currency)
                        }
                    }
                    
                    Toggle("Show Exchange Rates", isOn: $showExchangeRates)
                    
                    Button("Customize Exchange Rates") {
                        showingRateEditor = true
                    }
                }
                
                if showExchangeRates {
                    Section("Exchange Rates (per 1 USD)") {
                        ForEach(currencies.filter { $0 != "USD" }, id: \.self) { currency in
                            let rate = ExchangeRateManager.shared.getRate(for: currency)
                            HStack {
                                Text(currency)
                                Spacer()
                                Text(String(format: "%.4f", rate))
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                }
                
                Section(languageManager.localizedString("appearance")) {
                    Picker(languageManager.localizedString("appearance"), selection: $appearanceMode) {
                        Text(languageManager.localizedString("light_mode")).tag("light")
                        Text(languageManager.localizedString("dark_mode")).tag("dark")
                        Text(languageManager.localizedString("system")).tag("system")
                    }
                    .pickerStyle(.segmented)
                    
                    Toggle(languageManager.localizedString("colorblind_mode"), isOn: Binding(
                        get: { colorblindManager.isColorblindMode },
                        set: { _ in colorblindManager.toggleColorblindMode() }
                    ))
                }
                
                Section("Text Adjustments") {
                    Toggle("Text Adjustments", isOn: $textAdjustments)
                }
                
                Section(languageManager.localizedString("data_management")) {
                    Button("Add Test Data") {
                        addTestData()
                    }
                    .foregroundColor(.green)
                    
                    Button(languageManager.localizedString("delete_all_data")) {
                        showingDeleteAlert = true
                    }
                    .foregroundColor(.red)
                }
                
                Section(languageManager.localizedString("app_info")) {
                    HStack {
                        Text(languageManager.localizedString("version"))
                        Spacer()
                        Text("1.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle(languageManager.localizedString("settings"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .alert(languageManager.localizedString("confirm_delete_all"), isPresented: $showingDeleteAlert) {
            Button(languageManager.localizedString("cancel"), role: .cancel) { }
            Button(languageManager.localizedString("delete"), role: .destructive) {
                deleteAllData()
            }
        } message: {
            Text(languageManager.localizedString("confirm_delete_all_message"))
        }
        .sheet(isPresented: $showingRateEditor) {
            CurrencyRateEditorView()
        }
    }
    
    private func addTestData() {
        // Add random test sessions
        for i in 0..<10 {
            let session = Session(
                date: Calendar.current.date(byAdding: .day, value: -i, to: Date()) ?? Date(),
                winAmount: Double.random(in: 50...500),
                lossAmount: Double.random(in: 0...200),
                gameType: gameTypes.randomElement() ?? "Cash Game",
                location: locations.randomElement() ?? "Las Vegas",
                notes: "Test session \(i + 1)",
                currency: testCurrencies.randomElement() ?? "USD"
            )
            modelContext.insert(session)
        }
        
        // Add random test expenses
        for i in 0..<5 {
            let expense = Expense(
                date: Calendar.current.date(byAdding: .day, value: -i, to: Date()) ?? Date(),
                amount: Double.random(in: 20...200),
                reason: "Test expense \(i + 1)",
                currency: currencies.randomElement() ?? "USD"
            )
            modelContext.insert(expense)
        }
        
        // Add random test debts
        for i in 0..<3 {
            let debt = Debt(
                date: Calendar.current.date(byAdding: .day, value: -i * 2, to: Date()) ?? Date(),
                amount: Double.random(in: 200...1000),
                reason: "Test debt \(i + 1)",
                debtType: ["I owe", "They owe"].randomElement() ?? "I owe",
                isPaid: i == 0,
                settlementDate: i == 0 ? Date() : nil,
                currency: testCurrencies.randomElement() ?? "USD"
            )
            modelContext.insert(debt)
        }
        
        try? modelContext.save()
    }
    
    private func deleteAllData() {
        // Delete all sessions
        let sessions = try? modelContext.fetch(FetchDescriptor<Session>())
        sessions?.forEach { modelContext.delete($0) }
        
        // Delete all expenses
        let expenses = try? modelContext.fetch(FetchDescriptor<Expense>())
        expenses?.forEach { modelContext.delete($0) }
        
        // Delete all debts
        let debts = try? modelContext.fetch(FetchDescriptor<Debt>())
        debts?.forEach { modelContext.delete($0) }
        
        // Delete all decisions
        let decisions = try? modelContext.fetch(FetchDescriptor<Decision>())
        decisions?.forEach { modelContext.delete($0) }
        
        try? modelContext.save()
    }
}

#Preview {
    SettingsView()
        .modelContainer(for: [Session.self, Expense.self, Debt.self, Decision.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
