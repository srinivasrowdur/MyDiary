//
//  MyDiaryTests.swift
//  MyDiaryTests
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import Testing
import Foundation
@testable import MyDiary

// MARK: - DiaryEntry Model Tests

@Suite("DiaryEntry Model Tests")
struct DiaryEntryTests {
    
    @Test("DiaryEntry should be created with all properties")
    func testDiaryEntryCreation() {
        let date = Date()
        let entry = DiaryEntry(
            title: "Test Title",
            content: "Test Content",
            date: date,
            isFavorite: true
        )
        
        #expect(entry.title == "Test Title")
        #expect(entry.content == "Test Content")
        #expect(entry.date == date)
        #expect(entry.isFavorite == true)
        #expect(entry.id != UUID())
    }
    
    @Test("DiaryEntry should have unique IDs")
    func testUniqueIDs() {
        let entry1 = DiaryEntry(title: "Entry 1", content: "Content 1", date: Date())
        let entry2 = DiaryEntry(title: "Entry 2", content: "Content 2", date: Date())
        
        #expect(entry1.id != entry2.id)
    }
    
    @Test("DiaryEntry should default isFavorite to false")
    func testDefaultFavoriteValue() {
        let entry = DiaryEntry(title: "Test", content: "Test", date: Date())
        
        #expect(entry.isFavorite == false)
    }
    
    @Test("DiaryEntry should format date correctly")
    func testFormattedDate() {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .short
        
        let date = Date()
        let entry = DiaryEntry(title: "Test", content: "Test", date: date)
        let expectedFormat = dateFormatter.string(from: date)
        
        #expect(entry.formattedDate == expectedFormat)
    }
    
    @Test("DiaryEntry should be encodable and decodable")
    func testCodable() throws {
        let originalEntry = DiaryEntry(
            title: "Codable Test",
            content: "Testing Codable conformance",
            date: Date(),
            isFavorite: true
        )
        
        let encoder = JSONEncoder()
        let data = try encoder.encode(originalEntry)
        
        let decoder = JSONDecoder()
        let decodedEntry = try decoder.decode(DiaryEntry.self, from: data)
        
        #expect(decodedEntry.id == originalEntry.id)
        #expect(decodedEntry.title == originalEntry.title)
        #expect(decodedEntry.content == originalEntry.content)
        #expect(decodedEntry.isFavorite == originalEntry.isFavorite)
    }
}

// MARK: - DiaryStore Tests

@Suite("DiaryStore Tests")
@MainActor
struct DiaryStoreTests {
    
    // Helper function to create a clean store for each test
    func createFreshStore() -> DiaryStore {
        // Clear UserDefaults before each test
        UserDefaults.standard.removeObject(forKey: "diaryEntries")
        return DiaryStore()
    }
    
    @Test("DiaryStore should initialize with empty entries")
    func testInitialization() {
        let store = createFreshStore()
        #expect(store.entries.isEmpty)
    }
    
    @Test("DiaryStore should add entry correctly")
    func testAddEntry() {
        let store = createFreshStore()
        let entry = DiaryEntry(
            title: "Test Entry",
            content: "Test Content",
            date: Date()
        )
        
        store.addEntry(entry)
        
        #expect(store.entries.count == 1)
        #expect(store.entries.first?.title == "Test Entry")
        #expect(store.entries.first?.content == "Test Content")
    }
    
    @Test("DiaryStore should add multiple entries")
    func testAddMultipleEntries() {
        let store = createFreshStore()
        
        let entry1 = DiaryEntry(title: "Entry 1", content: "Content 1", date: Date())
        let entry2 = DiaryEntry(title: "Entry 2", content: "Content 2", date: Date())
        let entry3 = DiaryEntry(title: "Entry 3", content: "Content 3", date: Date())
        
        store.addEntry(entry1)
        store.addEntry(entry2)
        store.addEntry(entry3)
        
        #expect(store.entries.count == 3)
    }
    
    @Test("DiaryStore should sort entries by date descending")
    func testEntriesSortedByDate() {
        let store = createFreshStore()
        
        let oldDate = Date().addingTimeInterval(-86400) // 1 day ago
        let recentDate = Date()
        
        let oldEntry = DiaryEntry(title: "Old", content: "Old", date: oldDate)
        let recentEntry = DiaryEntry(title: "Recent", content: "Recent", date: recentDate)
        
        // Add older entry first
        store.addEntry(oldEntry)
        store.addEntry(recentEntry)
        
        // Most recent should be first
        #expect(store.entries.first?.title == "Recent")
        #expect(store.entries.last?.title == "Old")
    }
    
    @Test("DiaryStore should update entry correctly")
    func testUpdateEntry() {
        let store = createFreshStore()
        let entry = DiaryEntry(
            title: "Original Title",
            content: "Original Content",
            date: Date()
        )
        
        store.addEntry(entry)
        
        var updatedEntry = entry
        updatedEntry.title = "Updated Title"
        updatedEntry.content = "Updated Content"
        
        store.updateEntry(updatedEntry)
        
        #expect(store.entries.count == 1)
        #expect(store.entries.first?.title == "Updated Title")
        #expect(store.entries.first?.content == "Updated Content")
    }
    
    @Test("DiaryStore should delete entry correctly")
    func testDeleteEntry() {
        let store = createFreshStore()
        let entry1 = DiaryEntry(title: "Entry 1", content: "Content 1", date: Date())
        let entry2 = DiaryEntry(title: "Entry 2", content: "Content 2", date: Date())
        
        store.addEntry(entry1)
        store.addEntry(entry2)
        
        #expect(store.entries.count == 2)
        
        store.deleteEntry(entry1)
        
        #expect(store.entries.count == 1)
        #expect(store.entries.first?.title == "Entry 2")
    }
    
    @Test("DiaryStore should toggle favorite status")
    func testToggleFavorite() {
        let store = createFreshStore()
        let entry = DiaryEntry(
            title: "Test",
            content: "Test",
            date: Date(),
            isFavorite: false
        )
        
        store.addEntry(entry)
        #expect(store.entries.first?.isFavorite == false)
        
        store.toggleFavorite(entry)
        #expect(store.entries.first?.isFavorite == true)
        
        // Toggle again
        if let toggledEntry = store.entries.first {
            store.toggleFavorite(toggledEntry)
            #expect(store.entries.first?.isFavorite == false)
        }
    }
    
    @Test("DiaryStore should persist entries to UserDefaults")
    func testPersistence() {
        let store1 = createFreshStore()
        let entry = DiaryEntry(
            title: "Persistent Entry",
            content: "This should persist",
            date: Date()
        )
        
        store1.addEntry(entry)
        
        // Create a new store instance - it should load the saved entry
        let store2 = DiaryStore()
        
        #expect(store2.entries.count == 1)
        #expect(store2.entries.first?.title == "Persistent Entry")
        #expect(store2.entries.first?.content == "This should persist")
    }
    
    @Test("DiaryStore should handle empty persistence gracefully")
    func testEmptyPersistence() {
        let store = createFreshStore()
        
        // Save empty entries
        store.saveEntries()
        
        // Load in new store
        let newStore = DiaryStore()
        #expect(newStore.entries.isEmpty)
    }
    
    @Test("DiaryStore should maintain data integrity after multiple operations")
    func testMultipleOperations() {
        let store = createFreshStore()
        
        // Add entries
        let entry1 = DiaryEntry(title: "Entry 1", content: "Content 1", date: Date())
        let entry2 = DiaryEntry(title: "Entry 2", content: "Content 2", date: Date())
        let entry3 = DiaryEntry(title: "Entry 3", content: "Content 3", date: Date())
        
        store.addEntry(entry1)
        store.addEntry(entry2)
        store.addEntry(entry3)
        
        // Update one
        var updatedEntry2 = entry2
        updatedEntry2.title = "Modified Entry 2"
        store.updateEntry(updatedEntry2)
        
        // Delete one
        store.deleteEntry(entry1)
        
        // Toggle favorite
        store.toggleFavorite(entry3)
        
        // Verify final state
        #expect(store.entries.count == 2)
        
        let titles = store.entries.map { $0.title }
        #expect(titles.contains("Modified Entry 2"))
        #expect(titles.contains("Entry 3"))
        #expect(!titles.contains("Entry 1"))
        
        // Check favorite was toggled
        let entry3InStore = store.entries.first { $0.id == entry3.id }
        #expect(entry3InStore?.isFavorite == true)
    }
}
