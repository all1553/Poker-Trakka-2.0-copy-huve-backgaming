//
//  AddDecisionView.swift
//  Backgammon tracker
//
//  Created by Alex Mirzikinian on 26/10/2025.
//

import SwiftUI
import SwiftData
import PhotosUI
import UIKit

struct AddDecisionView: View {
    @EnvironmentObject var languageManager: LanguageManager
    @EnvironmentObject var colorblindManager: ColorblindManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.dismiss) var dismiss
    
    @State private var date = Date()
    @State private var title = ""
    @State private var selectedItem: PhotosPickerItem?
    @State private var mediaData: Data?
    @State private var isVideo = false
    @State private var status = "pending"
    
    private let statusOptions = ["pending", "completed"]
    
    var body: some View {
        NavigationView {
            Form {
                Section(languageManager.localizedString("decision_details")) {
                    DatePicker(languageManager.localizedString("decision_date"), selection: $date, displayedComponents: [.date, .hourAndMinute])
                    
                    TextField(languageManager.localizedString("decision_title"), text: $title)
                    
                    Picker(languageManager.localizedString("status"), selection: $status) {
                        ForEach(statusOptions, id: \.self) { status in
                            Text(languageManager.localizedString(status)).tag(status)
                        }
                    }
                }
                
                Section(languageManager.localizedString("media")) {
                    PhotosPicker(selection: $selectedItem, matching: .any(of: [.images, .videos])) {
                        HStack {
                            Image(systemName: isVideo ? "video.fill" : "photo.fill")
                                .foregroundColor(colorblindManager.yellowColor())
                            
                            Text(isVideo ? languageManager.localizedString("video") : languageManager.localizedString("photo"))
                            
                            Spacer()
                            
                            if selectedItem != nil {
                                Image(systemName: "checkmark.circle.fill")
                                    .foregroundColor(.green)
                            }
                        }
                    }
                    .onChange(of: selectedItem) { _, newItem in
                        Task {
                            if let newItem = newItem {
                                if let data = try? await newItem.loadTransferable(type: Data.self) {
                                    mediaData = data
                                    isVideo = newItem.supportedContentTypes.contains(.movie)
                                }
                            }
                        }
                    }
                    
                    if let mediaData = mediaData {
                        if isVideo {
                            Text(languageManager.localizedString("video_selected"))
                                .foregroundColor(.green)
                        } else {
                            if let uiImage = UIImage(data: mediaData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(maxHeight: 200)
                            }
                        }
                    }
                }
            }
            .navigationTitle(languageManager.localizedString("add_decision"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(languageManager.localizedString("cancel")) {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(languageManager.localizedString("save")) {
                        saveDecision()
                    }
                    .foregroundColor(colorblindManager.yellowColor())
                }
            }
        }
    }
    
    private func saveDecision() {
        let decision = Decision(
            date: date,
            title: title,
            mediaData: mediaData,
            isVideo: isVideo,
            status: status
        )
        
        modelContext.insert(decision)
        try? modelContext.save()
        dismiss()
    }
}

#Preview {
    AddDecisionView()
        .modelContainer(for: [Decision.self], inMemory: true)
        .environmentObject(LanguageManager.shared)
        .environmentObject(ColorblindManager.shared)
}
