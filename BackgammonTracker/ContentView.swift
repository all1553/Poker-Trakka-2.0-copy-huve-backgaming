//
//  ContentView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData
import PhotosUI

struct ContentView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @AppStorage("appearanceMode") private var appearanceMode = "system"
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            HomeView()
                .tabItem {
                    Image(systemName: "house.fill")
                    Text(languageManager.localizedString("home"))
                }
                .tag(0)
            
            StatisticsView()
                .tabItem {
                    Image(systemName: "chart.bar.fill")
                    Text(languageManager.localizedString("statistics"))
                }
                .tag(1)
            
            ExpensesView()
                .tabItem {
                    Image(systemName: "creditcard.fill")
                    Text(languageManager.localizedString("expenses"))
                }
                .tag(2)
            
            AllSessionsView()
                .tabItem {
                    Image(systemName: "list.bullet")
                    Text(languageManager.localizedString("sessions"))
                }
                .tag(3)
        }
        .accentColor(colorblindManager.yellowColor())
        .preferredColorScheme(appearanceMode == "light" ? .light : (appearanceMode == "dark" ? .dark : nil))
    }
}

// MARK: - HomeView
struct HomeView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [Session]
    @Query private var expenses: [Expense]
    @Query private var debts: [Debt]
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @AppStorage("appearanceMode") private var appearanceMode = "system"
    @AppStorage("textAdjustments") private var textAdjustments = false
    @State private var showingNewSession = false
    @State private var showingAddExpense = false
    @State private var showingDebtManagement = false
    @State private var showingAddDecision = false
    @State private var showingSettings = false
    
    private var totalExpenses: Double {
        expenses.reduce(0) { $0 + $1.amount }
    }
    
    private var totalSessions: Int {
        sessions.count
    }
    
    private var totalNetResult: Double {
        sessions.reduce(0) { $0 + $1.netResult }
    }
    
    private var winRate: Double {
        guard !sessions.isEmpty else { return 0 }
        let winningSessions = sessions.filter { $0.isWin }.count
        return (Double(winningSessions) / Double(sessions.count)) * 100
    }
    
    private var totalDebts: Double {
        debts.filter { !$0.isPaid }.reduce(0) { $0 + $1.amount }
    }
    
    private var iOweAmount: Double {
        debts.filter { !$0.isPaid && $0.debtType == "I owe" }.reduce(0) { $0 + $1.amount }
    }
    
    private var theyOweAmount: Double {
        debts.filter { !$0.isPaid && $0.debtType == "They owe" }.reduce(0) { $0 + $1.amount }
    }
    
    private var netResult: Double {
        theyOweAmount - iOweAmount
    }
    
    private var recentSessions: [Session] {
        Array(sessions.sorted { $0.date > $1.date }.prefix(5))
    }
    
    var body: some View {
        NavigationView {
            ZStack {
            VStack {
                ScrollView {
                    VStack(spacing: textAdjustments ? 10 : 15) {
                        // Header with settings button
                        HStack {
                            HStack(spacing: 12) {
                                // Logo image - logoDark for dark mode, logoLight for light mode
                                Image(appearanceMode == "dark" ? "logoDark" : "logoLight")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: appearanceMode == "dark"
                                           ? (textAdjustments ? 90 : 120)
                                           : (textAdjustments ? 120 : 150))
                                    .padding(.horizontal, appearanceMode == "dark" ? 10 : 16) // extra padding in light mode to prevent edge clipping
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .background(appearanceMode == "dark" ? Color.black : Color.white) // match image background
                            
                            Spacer()
                            
                            Button(action: {
                                showingSettings = true
                            }) {
                                Image(systemName: "gearshape.fill")
                                    .font(.system(size: 20))
                                    .foregroundColor(colorblindManager.yellowColor())
                                    .padding(8)
                                    .background(Color(.systemGray6))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 15)
                        
                        Divider()
                            .padding(.horizontal, 20)
                        
                        // Single Profit/Loss Card
                        VStack(spacing: 10) {
                            HStack(spacing: 10) {
                                CompactStatCard(
                                    title: "Profit/Loss",
                                    value: String(format: "%.1f", totalNetResult),
                                    color: totalNetResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor()
                                )
                            }
                        }
                        .padding(.horizontal, 20)
                        
                        Divider()
                            .padding(.horizontal, 20)
                        
                        // Quick Actions
                        VStack(alignment: .leading, spacing: 12) {
                            Text(languageManager.localizedString("quick_actions"))
                                .font(textAdjustments ? .subheadline : .headline)
                                .padding(.horizontal, 20)
                        
                        VStack(spacing: 10) {
                            QuickActionButton(
                                title: languageManager.localizedString("new_session"),
                                icon: "plus.circle.fill",
                                color: colorblindManager.yellowColor()
                            ) {
                                showingNewSession = true
                            }
                            
                            QuickActionButton(
                                title: languageManager.localizedString("add_expense"),
                                icon: "creditcard.fill",
                                color: colorblindManager.redColor()
                            ) {
                                showingAddExpense = true
                            }
                            
                            QuickActionButton(
                                title: "Debt Management",
                                icon: "list.bullet.rectangle.fill",
                                color: .purple
                            ) {
                                showingDebtManagement = true
                            }
                            
                            QuickActionButton(
                                title: languageManager.localizedString("add_decision"),
                                icon: "lightbulb.fill",
                                color: colorblindManager.yellowColor()
                            ) {
                                showingAddDecision = true
                            }
                        }
                        .padding(.horizontal, 20)
                    }
                    
                    // Recent Sessions
                    if !recentSessions.isEmpty {
                        VStack(alignment: .leading, spacing: 12) {
                            Divider()
                                .padding(.horizontal, 20)
                            
                            Text(languageManager.localizedString("recent_sessions"))
                                .font(textAdjustments ? .subheadline : .headline)
                                .padding(.horizontal, 20)
                            
                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 10) {
                                    ForEach(recentSessions) { session in
                                        SessionRow(session: session)
                                            .frame(width: 280)
                                    }
                                }
                                .padding(.horizontal, 20)
                            }
                        }
                        .padding(.bottom, 20)
                    }
                    
                    }
                    
                    Spacer(minLength: 20)
                }
                }
            }
            .navigationTitle("")
            .navigationBarHidden(true)
        }
        .sheet(isPresented: $showingNewSession) {
            NewSessionView()
        }
        .sheet(isPresented: $showingAddExpense) {
            AddExpenseView()
        }
        .sheet(isPresented: $showingDebtManagement) {
            DebtManagementView()
        }
        .sheet(isPresented: $showingAddDecision) {
            AddDecisionView()
        }
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

// MARK: - Supporting Views
struct StatCard: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

struct CompactStatCard: View {
    let title: String
    let value: String
    let color: Color
    @AppStorage("textAdjustments") private var textAdjustments = false
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(textAdjustments ? .title3 : .title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(textAdjustments ? .caption2 : .subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.8)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, textAdjustments ? 8 : 12)
        .padding(.horizontal, textAdjustments ? 6 : 10)
        .background(Color(.systemGray6))
        .cornerRadius(textAdjustments ? 8 : 12)
    }
}

struct QuickActionButton: View {
    let title: String
    let icon: String
    let color: Color
    let action: () -> Void
    @AppStorage("textAdjustments") private var textAdjustments = false
    
    var body: some View {
        Button(action: action) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .frame(width: textAdjustments ? 20 : 28)
                    .font(textAdjustments ? .body : .title2)
                
                Text(title)
                    .font(textAdjustments ? .caption : .headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .foregroundColor(.secondary)
                    .font(textAdjustments ? .caption2 : .body)
            }
            .padding(textAdjustments ? 8 : 14)
            .background(Color(.systemGray6))
            .cornerRadius(textAdjustments ? 10 : 14)
        }
    }
}

struct SessionRow: View {
    let session: Session
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @AppStorage("textAdjustments") private var textAdjustments = false
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(session.formattedDate)
                    .font(textAdjustments ? .caption2 : .caption)
                    .foregroundColor(.secondary)
                
                Text(session.gameType.isEmpty ? languageManager.localizedString("custom") : session.gameType)
                    .font(textAdjustments ? .caption : .subheadline)
                    .fontWeight(.medium)
                
                if !session.location.isEmpty {
                    Text(session.location)
                        .font(textAdjustments ? .caption2 : .caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            Text(String(format: "%.2f", session.netResult))
                .font(textAdjustments ? .caption : .subheadline)
                .fontWeight(.semibold)
                .foregroundColor(session.netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor())
        }
        .padding(textAdjustments ? 8 : 12)
        .background(Color(.systemGray6))
        .cornerRadius(textAdjustments ? 10 : 12)
    }
}

#Preview {
    ContentView()
        .modelContainer(for: [Session.self, Expense.self, Debt.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
