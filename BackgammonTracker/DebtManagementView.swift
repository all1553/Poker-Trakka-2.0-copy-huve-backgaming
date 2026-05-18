//
//  DebtManagementView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct DebtManagementView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    
    @Query private var debts: [Debt]
    @State private var showingAddDebt = false
    
    private var unpaidDebts: [Debt] {
        debts.filter { !$0.isPaid }.sorted { $0.date > $1.date }
    }
    
    private var iOweDebts: [Debt] {
        unpaidDebts.filter { $0.debtType == "I owe" }
    }
    
    private var theyOweDebts: [Debt] {
        unpaidDebts.filter { $0.debtType == "They owe" }
    }
    
    var body: some View {
        NavigationView {
            List {
                if !iOweDebts.isEmpty {
                    Section("I Owe") {
                        ForEach(iOweDebts) { debt in
                            DebtRow(debt: debt, onPayCustom: { amount in payCustomDebt(debt, amount: amount) }, onPayFull: { payFullDebt(debt) }, onDelete: { deleteDebt(debt) })
                        }
                    }
                }
                
                if !theyOweDebts.isEmpty {
                    Section("They Owe") {
                        ForEach(theyOweDebts) { debt in
                            DebtRow(debt: debt, onPayCustom: { amount in payCustomDebt(debt, amount: amount) }, onPayFull: { payFullDebt(debt) }, onDelete: { deleteDebt(debt) })
                        }
                    }
                }
                
                if unpaidDebts.isEmpty {
                    Section {
                        Text("No outstanding debts")
                            .foregroundColor(.secondary)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
            }
            .navigationTitle("Debt Management")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Add Debt") {
                        showingAddDebt = true
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddDebt) {
            AddDebtView()
        }
    }
    
    private func payCustomDebt(_ debt: Debt, amount: Double) {
        let remainingAmount = debt.amount - amount
        
        if remainingAmount <= 0 {
            // If payment covers or exceeds the debt, mark as fully paid
            debt.isPaid = true
            debt.settlementDate = Date()
        } else {
            // Create new debt for remaining amount
            let remainingDebt = Debt(
                date: Date(),
                amount: remainingAmount,
                reason: "Remaining: \(debt.reason)",
                debtType: debt.debtType,
                currency: debt.currency
            )
            
            // Mark original debt as paid
            debt.isPaid = true
            debt.settlementDate = Date()
            
            // Add remaining debt
            modelContext.insert(remainingDebt)
        }
        
        try? modelContext.save()
    }
    
    private func payFullDebt(_ debt: Debt) {
        debt.isPaid = true
        debt.settlementDate = Date()
        try? modelContext.save()
    }
    
    private func deleteDebt(_ debt: Debt) {
        modelContext.delete(debt)
        try? modelContext.save()
    }
}

struct DebtRow: View {
    let debt: Debt
    let onPayCustom: (Double) -> Void
    let onPayFull: () -> Void
    let onDelete: () -> Void
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @State private var customAmount = ""
    @State private var showingCustomPayment = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(debt.reason)
                    .font(.headline)
                
                Spacer()
                
                Text(debt.formattedCurrency(selectedCurrency))
                    .font(.headline)
                    .foregroundColor(debt.debtType == "I owe" ? colorblindManager.redColor() : colorblindManager.greenColor())
            }
            
            Text("\(debt.debtType) • \(debt.formattedDate)")
                .font(.caption)
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                Button("Pay Custom") {
                    showingCustomPayment = true
                }
                .buttonStyle(.bordered)
                .foregroundColor(.orange)
                
                Button("Pay Full") {
                    onPayFull()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.green)
                
                Spacer()
                
                Button("Delete") {
                    onDelete()
                }
                .buttonStyle(.bordered)
                .foregroundColor(.red)
            }
            .alert("Custom Payment", isPresented: $showingCustomPayment) {
                TextField("Amount", text: $customAmount)
                    .keyboardType(.decimalPad)
                Button("Pay") {
                    if let amount = Double(customAmount) {
                        onPayCustom(amount)
                        customAmount = ""
                    }
                }
                Button("Cancel", role: .cancel) {
                    customAmount = ""
                }
            } message: {
                Text("Enter amount to pay (remaining: \(debt.formattedCurrency(selectedCurrency)))")
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    DebtManagementView()
        .modelContainer(for: [Debt.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
