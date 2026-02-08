//
//  DiaryStore.swift
//  MyDiary
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import Foundation
import Combine

@MainActor
class DiaryStore: ObservableObject {
    @Published var entries: [DiaryEntry] = []
    
    private let storageKey = "diaryEntries"
    
    init() {
        loadEntries()
    }
    
    // Load entries from UserDefaults
    func loadEntries() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([DiaryEntry].self, from: data) {
            entries = decoded.sorted { $0.date > $1.date }
        }
    }
    
    // Save entries to UserDefaults
    func saveEntries() {
        if let encoded = try? JSONEncoder().encode(entries) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    // Add a new entry
    func addEntry(_ entry: DiaryEntry) {
        entries.append(entry)
        entries.sort { $0.date > $1.date }
        saveEntries()
    }
    
    // Update an existing entry
    func updateEntry(_ entry: DiaryEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index] = entry
            entries.sort { $0.date > $1.date }
            saveEntries()
        }
    }
    
    // Delete an entry
    func deleteEntry(_ entry: DiaryEntry) {
        entries.removeAll { $0.id == entry.id }
        saveEntries()
    }
    
    // Toggle favorite status
    func toggleFavorite(_ entry: DiaryEntry) {
        if let index = entries.firstIndex(where: { $0.id == entry.id }) {
            entries[index].isFavorite.toggle()
            saveEntries()
        }
    }
}
