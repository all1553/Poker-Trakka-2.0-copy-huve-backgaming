//
//  AllSessionsView.swift
//  Poker tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

struct AllSessionsView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Query private var sessions: [PokerSession]
    @AppStorage("selectedCurrency") private var selectedCurrency = "USD"
    @State private var searchText = ""
    @State private var filterType = "all"
    @State private var showingNewSession = false
    @State private var editingSession: PokerSession?
    
    private var filteredSessions: [PokerSession] {
        var filtered = sessions
        
        // Apply search filter
        if !searchText.isEmpty {
            filtered = filtered.filter { session in
                session.gameType.localizedCaseInsensitiveContains(searchText) ||
                session.location.localizedCaseInsensitiveContains(searchText) ||
                session.notes.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Apply type filter
        switch filterType {
        case "wins":
            filtered = filtered.filter { $0.isWin }
        case "losses":
            filtered = filtered.filter { !$0.isWin }
        default:
            break
        }
        
        return filtered.sorted { $0.date > $1.date }
    }
    
    var body: some View {
        NavigationView {
            VStack {
                // Search Bar
                SearchBar(text: $searchText)
                    .padding(.horizontal)
                
                // Filter Picker
                Picker("Filter", selection: $filterType) {
                    Text(languageManager.localizedString("all")).tag("all")
                    Text(languageManager.localizedString("wins")).tag("wins")
                    Text(languageManager.localizedString("losses")).tag("losses")
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // Sessions List
                if filteredSessions.isEmpty {
                    VStack(spacing: 20) {
                        Spacer()
                        
                        Image(systemName: "gamecontroller")
                            .font(.system(size: 60))
                            .foregroundColor(.secondary)
                        
                        Text(searchText.isEmpty ? languageManager.localizedString("no_sessions") : languageManager.localizedString("no_sessions_found"))
                            .font(.headline)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                    }
                } else {
                    List {
                        ForEach(filteredSessions) { session in
                            SessionDetailRow(session: session)
                                .onTapGesture {
                                    editingSession = session
                                }
                                .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                    Button(languageManager.localizedString("delete")) {
                                        modelContext.delete(session)
                                        try? modelContext.save()
                                    }
                                    .tint(.red)
                                    
                                    Button(languageManager.localizedString("edit")) {
                                        editingSession = session
                                    }
                                    .tint(.blue)
                                }
                        }
                    }
                    .listStyle(PlainListStyle())
                }
            }
            .navigationTitle(languageManager.localizedString("sessions"))
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("add")) {
                        showingNewSession = true
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
        .sheet(isPresented: $showingNewSession) {
            NewSessionView()
        }
        .sheet(item: $editingSession) { session in
            EditSessionView(session: session)
        }
    }
}

struct SessionDetailRow: View {
    let session: PokerSession
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(session.gameType.isEmpty ? languageManager.localizedString("custom") : session.gameType)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(String(format: "%.2f", session.netResult))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(session.netResult >= 0 ? colorblindManager.greenColor() : colorblindManager.redColor())
            }
            
            if !session.location.isEmpty {
                Text(session.location)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Text(session.formattedDate)
                .font(.caption)
                .foregroundColor(.secondary)
            
            if !session.notes.isEmpty {
                Text(session.notes)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    AllSessionsView()
        .modelContainer(for: [PokerSession.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
