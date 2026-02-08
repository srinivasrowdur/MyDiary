//
//  DiaryEntry.swift
//  MyDiary
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import Foundation

struct DiaryEntry: Identifiable, Codable, Hashable {
    var id = UUID()
    var title: String
    var content: String
    var date: Date
    var isFavorite: Bool = false
    
    // Computed property for formatted date display
    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    // Hashable conformance
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: DiaryEntry, rhs: DiaryEntry) -> Bool {
        lhs.id == rhs.id
    }
}
