//
//  ExpensesView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct ExpensesView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Query private var expenses: [Expense]
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @State private var searchText = ""
    @State private var showingAddExpense = false
    @State private var editingExpense: Expense?
    
    private var filteredExpenses: [Expense] {
        if searchText.isEmpty {
            return expenses.sorted { $0.date > $1.date }
        } else {
            return expenses.filter { expense in
                expense.reason.localizedCaseInsensitiveContains(searchText)
            }.sorted { $0.date > $1.date }
        }
    }
    
    private var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // Total Expenses
                HStack {
                    Text(languageManager.localizedString("total_expenses"))
                        .font(.headline)
                    
                    Spacer()
                    
                    Text(String(format: "%.2f %@", totalExpenses, selectedCurrency))
                        .font(.headline)
                        .fontWeight(.bold)
                        .foregroundColor(colorblindManager.redColor())
                }
                .padding(.horizontal)
                
                // Expenses List
                if filteredExpenses.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        
                        Image(systemName: "creditcard")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        Text(searchText.isEmpty ? languageManager.localizedString("no_expenses") : languageManager.localizedString("no_expenses_found"))
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(filteredExpenses) { expense in
                            ExpenseRow(expense: expense)
                                .onTapGesture {
                                    editingExpense = expense
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(languageManager.localizedString("delete")) {
                                        modelContext.delete(expense)
                                        try? modelContext.save()
                                    }
                                    .tint(.red)
                                    
                                    Button(languageManager.localizedString("edit")) {
                                        editingExpense = expense
                                    }
                                    .tint(.blue)
                                }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle(languageManager.localizedString("expenses"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("add")) {
                        showingAddExpense = true
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView()
        }
        .sheet(item: $editingExpense) { expense in
            EditExpenseView(expense: expense)
        }
    }
}

struct ExpenseRow: View {
    let expense: Expense
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(expense.reason.isEmpty ? languageManager.localizedString("no_reason") : expense.reason)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(expense.formattedDate)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(String(format: "%.2f %@", expense.amount, expense.currency))
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(colorblindManager.redColor())
        }
        .padding(.vertical, 4)
    }
}

struct SearchBar: View {
    @Binding var text: String
    @EnvironmentObject var languageManager: LanguageManager
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
            
            TextField(languageManager.localizedString("search"), text: $text)
                .textFieldStyle(PlainTextFieldStyle())
            
            if !text.isEmpty {
                Button(action: { text = "" }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(10)
    }
}

#Preview {
    ExpensesView()
        .modelContainer(for: [Expense.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
