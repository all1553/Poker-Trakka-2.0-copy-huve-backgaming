//
//  Backgammon_trackerApp.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData

@main
struct Backgammon_trackerApp: App {
    @ObservedObject private var languageManager = LanguageManager.shared
    @ObservedObject private var colorblindManager = ColorblindManager.shared
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(languageManager)
                .environmentObject(colorblindManager)
        }
        .modelContainer(for: [Session.self, Expense.self, Debt.self, Decision.self])
    }
}
