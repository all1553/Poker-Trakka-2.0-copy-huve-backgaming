//
//  Decision.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import Foundation
import SwiftData

@Model
final class Decision {
    var id: UUID
    var date: Date
    var title: String
    var mediaData: Data?
    var isVideo: Bool
    var status: String // "pending" or "completed"
    
    var formattedDate: String {
        let formatter = LanguageManager.shared.localizedDateFormatter()
        return formatter.string(from: date)
    }
    
    init(date: Date = Date(), title: String = "", mediaData: Data? = nil, isVideo: Bool = false, status: String = "pending") {
        self.id = UUID()
        self.date = date
        self.title = title
        self.mediaData = mediaData
        self.isVideo = isVideo
        self.status = status
    }
}
