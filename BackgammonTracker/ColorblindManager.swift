//
//  ColorblindManager.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import Combine

class ColorblindManager: ObservableObject {
    static let shared = ColorblindManager()
    
    @Published var isColorblindMode: Bool = false
    
    private init() {
        isColorblindMode = UserDefaults.standard.bool(forKey: "colorblindMode")
    }
    
    func toggleColorblindMode() {
        isColorblindMode.toggle()
        UserDefaults.standard.set(isColorblindMode, forKey: "colorblindMode")
    }
    
    func accessibleColor(_ normalColor: Color) -> Color {
        if !isColorblindMode {
            return normalColor
        }
        
        // Convert colors to be more accessible for colorblind users
        switch normalColor {
        case .yellow:
            return .blue
        case .orange:
            return .orange // Keep orange as it's distinguishable
        case .green:
            return .green // Keep green as it's distinguishable
        case .red:
            return .red // Keep red as it's distinguishable
        default:
            return normalColor
        }
    }
    
    func yellowColor() -> Color {
        return accessibleColor(.yellow)
    }
    
    func orangeColor() -> Color {
        return accessibleColor(.orange)
    }
    
    func greenColor() -> Color {
        return accessibleColor(.green)
    }
    
    func redColor() -> Color {
        return accessibleColor(.red)
    }
}
