//
//  StatisticsView.swift
//  Poker tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct StatisticsView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Query private var sessions: [PokerSession]
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @AppStorage("dateFilter") private var dateFilter = "all_time"
    @State private var selectedDetail: StatDetail? = nil
    
    private var filteredSessions: [PokerSession] {
        let now = Date()
        let calendar = Calendar.current
        
        switch dateFilter {
        case "this_week":
            let startOfWeek = calendar.dateInterval(of: .weekOfYear, for: now)?.start ?? now
            return sessions.filter { $0.date >= startOfWeek }
        case "this_month":
            let startOfMonth = calendar.dateInterval(of: .month, for: now)?.start ?? now
            return sessions.filter { $0.date >= startOfMonth }
        default:
            return sessions
        }
    }
    
    private var totalSessions: Int {
        filteredSessions.count
    }
    
    private var winRate: Double {
        guard !filteredSessions.isEmpty else { return 0 }
        let wins = filteredSessions.filter { $0.isWin }.count
        return Double(wins) / Double(filteredSessions.count) * 100
    }
    
    private var winsCount: Int {
        filteredSessions.filter { $0.isWin }.count
    }
    
    private var lossesCount: Int {
        max(0, filteredSessions.count - winsCount)
    }
    
    private var totalProfit: Double {
        filteredSessions.filter { $0.isWin }.reduce(0) { $0 + $1.netResult }
    }
    
    private var totalLoss: Double {
        filteredSessions.filter { !$0.isWin }.reduce(0) { $0 + abs($1.netResult) }
    }
    
    private var netResult: Double {
        totalProfit - totalLoss
    }
    
    private var bestWin: Double {
        filteredSessions.map { $0.netResult }.max() ?? 0
    }
    
    private var worstLoss: Double {
        filteredSessions.map { $0.netResult }.min() ?? 0
    }
    
    private var averageWin: Double {
        let wins = filteredSessions.filter { $0.isWin }
        guard !wins.isEmpty else { return 0 }
        return wins.reduce(0) { $0 + $1.netResult } / Double(wins.count)
    }
    
    private var averageLoss: Double {
        let losses = filteredSessions.filter { !$0.isWin }
        guard !losses.isEmpty else { return 0 }
        return losses.reduce(0) { $0 + abs($1.netResult) } / Double(losses.count)
    }
    
    private var averagePerSession: Double {
        guard totalSessions > 0 else { return 0 }
        return netResult / Double(totalSessions)
    }
    
    private var currentStreak: Int {
        var streak = 0
        let sortedSessions = filteredSessions.sorted { $0.date > $1.date }
        
        for session in sortedSessions {
            if session.isWin {
                streak += 1
            } else {
                break
            }
        }
        
        return streak
    }
    
    private var longestStreak: Int {
        var maxStreak = 0
        var currentStreak = 0
        let sortedSessions = filteredSessions.sorted { $0.date < $1.date }
        
        for session in sortedSessions {
            if session.isWin {
                currentStreak += 1
                maxStreak = max(maxStreak, currentStreak)
            } else {
                currentStreak = 0
            }
        }
        
        return maxStreak
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Date Filter Picker
                    Picker("Filter", selection: $dateFilter) {
                        Text(languageManager.localizedString("all_time")).tag("all_time")
                        Text(languageManager.localizedString("this_week")).tag("this_week")
                        Text(languageManager.localizedString("this_month")).tag("this_month")
                    }
                    .pickerStyle(.segmented)
                    .padding(.horizontal)
                    
                    // Main Stats Grid
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 15) {
                        // Summary card
                        Button {
                            let summary = "Total Sessions: \(totalSessions)\n" +
                                          "Wins: \(winsCount)\n" +
                                          "Losses: \(lossesCount)\n" +
                                          String(format: "Win Rate: %.1f%%\n", winRate) +
                                          String(format: "Net Result: %.2f\n", netResult) +
                                          String(format: "Avg/Session: %.2f\n", averagePerSession) +
                                          String(format: "Best Win: %.2f\n", bestWin) +
                                          String(format: "Worst Loss: %.2f", worstLoss)
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("statistics"),
                                value: String(format: "%.2f", netResult),
                                explanation: summary
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("summary"),
                                value: String(format: "%.2f", netResult),
                                color: netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("total_sessions"),
                                value: "\(totalSessions)",
                                explanation: "Count of sessions in the selected date range."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("total_sessions"),
                                value: "\(totalSessions)",
                                color: .blue
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("win_rate"),
                                value: String(format: "%.1f%%", winRate),
                                explanation: "Wins / Total sessions × 100."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("win_rate"),
                                value: String(format: "%.1f%%", winRate),
                                color: winRate >= 50 ? colorblindManager.greenColor() : colorblindManager.redColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("net_result"),
                                value: String(format: "%.2f", netResult),
                                explanation: "Total Profit − Total Loss. Positive is profit; negative is loss."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("net_result"),
                                value: String(format: "%.2f", netResult),
                                color: netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("best_win"),
                                value: String(format: "%.2f", bestWin),
                                explanation: "Highest single-session profit."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("best_win"),
                                value: String(format: "%.2f", bestWin),
                                color: colorblindManager.greenColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("worst_loss"),
                                value: String(format: "%.2f", worstLoss),
                                explanation: "Lowest single-session net result (most negative)."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("worst_loss"),
                                value: String(format: "%.2f", worstLoss),
                                color: colorblindManager.redColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("average_win"),
                                value: String(format: "%.2f", averageWin),
                                explanation: "Average profit across winning sessions."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("average_win"),
                                value: String(format: "%.2f", averageWin),
                                color: colorblindManager.greenColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("average_loss"),
                                value: String(format: "%.2f", averageLoss),
                                explanation: "Average loss across losing sessions."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("average_loss"),
                                value: String(format: "%.2f", averageLoss),
                                color: colorblindManager.redColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("current_streak"),
                                value: "\(currentStreak)",
                                explanation: "Number of consecutive wins ending today."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("current_streak"),
                                value: "\(currentStreak)",
                                color: colorblindManager.greenColor()
                            )
                        }
                        
                        Button {
                            selectedDetail = StatDetail(
                                title: languageManager.localizedString("longest_streak"),
                                value: "\(longestStreak)",
                                explanation: "Longest sequence of consecutive wins."
                            )
                        } label: {
                            StatisticCard(
                                title: languageManager.localizedString("longest_streak"),
                                value: "\(longestStreak)",
                                color: colorblindManager.greenColor()
                            )
                        }
                    }
                    .padding(.horizontal)
                    
                    // Breakdown for selected period (All time / This week / This month)
                    VStack(alignment: .leading, spacing: 12) {
                        Text(languageManager.localizedString("summary"))
                            .font(.headline)
                            .padding(.horizontal)
                        
                        VStack(spacing: 8) {
                            HStack { Text("Total Sessions"); Spacer(); Text("\(totalSessions)").foregroundColor(.secondary) }
                            HStack { Text("Wins"); Spacer(); Text("\(winsCount)").foregroundColor(.secondary) }
                            HStack { Text("Losses"); Spacer(); Text("\(lossesCount)").foregroundColor(.secondary) }
                            HStack { Text("Win Rate"); Spacer(); Text(String(format: "%.1f%%", winRate)).foregroundColor(.secondary) }
                            HStack { Text("Net Result"); Spacer(); Text(String(format: "%.2f", netResult)).foregroundColor(netResult >= 0 ? .green : .red) }
                            HStack { Text("Avg/Session"); Spacer(); Text(String(format: "%.2f", averagePerSession)).foregroundColor(.secondary) }
                            HStack { Text("Best Win"); Spacer(); Text(String(format: "%.2f", bestWin)).foregroundColor(.secondary) }
                            HStack { Text("Worst Loss"); Spacer(); Text(String(format: "%.2f", worstLoss)).foregroundColor(.secondary) }
                        }
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                        .padding(.horizontal)
                    }
                    
                    // Sessions list for selected period
                    VStack(alignment: .leading, spacing: 8) {
                        Text(languageManager.localizedString("sessions"))
                            .font(.headline)
                            .padding(.horizontal)
                        
                        ForEach(filteredSessions.sorted { $0.date > $1.date }) { s in
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(s.formattedDate).font(.caption).foregroundColor(.secondary)
                                    Text(s.gameType.isEmpty ? languageManager.localizedString("custom") : s.gameType)
                                        .font(.subheadline).fontWeight(.medium)
                                }
                                Spacer()
                                Text(String(format: "%.2f", s.netResult))
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                    .foregroundColor(s.netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor())
                            }
                            .padding(.horizontal)
                            .padding(.vertical, 10)
                            .background(Color(.systemGray6))
                            .cornerRadius(10)
                            .padding(.horizontal)
                        }
                        .padding(.bottom, 24)
                    }
                    
                    Spacer(minLength: 100)
                }
            }
            .navigationTitle(languageManager.localizedString("statistics"))
            .sheet(item: $selectedDetail) { detail in
                StatDetailView(detail: detail)
            }
        }
    }
}

struct StatDetail: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let explanation: String
}

struct StatDetailView: View {
    let detail: StatDetail
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 16) {
                HStack {
                    Text(detail.title)
                        .font(.headline)
                    Spacer()
                    Text(detail.value)
                        .font(.headline)
                }
                .padding(.bottom, 4)
                
                Text(detail.explanation)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
            .padding()
            .navigationTitle("Info")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
    }
}

struct StatisticCard: View {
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

#Preview {
    StatisticsView()
        .modelContainer(for: [PokerSession.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
