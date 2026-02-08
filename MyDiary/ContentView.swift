//
//  ContentView.swift
//  MyDiary
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var store = DiaryStore()
    @State private var showingAddEntry = false
    @State private var selectedEntry: DiaryEntry?
    @State private var selectedFilter: EntryFilter = .all
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    var filteredEntries: [DiaryEntry] {
        switch selectedFilter {
        case .all:
            return store.entries
        case .favorites:
            return store.entries.filter { $0.isFavorite }
        case .recent:
            return Array(store.entries.prefix(10))
        }
    }
    
    var body: some View {
        if horizontalSizeClass == .regular {
            // iPad layout with NavigationSplitView
            NavigationSplitView {
                // Sidebar
                List {
                    Section("Filters") {
                        ForEach(EntryFilter.allCases) { filter in
                            Button {
                                selectedFilter = filter
                            } label: {
                                filterLabel(for: filter)
                            }
                            .buttonStyle(.plain)
                            .listRowBackground(selectedFilter == filter ? Color.accentColor.opacity(0.1) : Color.clear)
                        }
                    }
                }
                .navigationTitle("My Diary")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showingAddEntry = true
                        } label: {
                            Label("New Entry", systemImage: "plus")
                        }
                        .keyboardShortcut("n", modifiers: .command)
                    }
                }
            } content: {
                // Entry list
                EntryListView(
                    entries: filteredEntries,
                    selectedEntry: $selectedEntry,
                    deleteAction: deleteEntries
                )
            } detail: {
                // Detail view
                if let entry = selectedEntry {
                    EntryDetailView(store: store, entry: entry)
                } else {
                    EmptyDetailView()
                }
            }
            .sheet(isPresented: $showingAddEntry) {
                AddEntryView(store: store)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
            }
        } else {
            // iPhone layout with NavigationStack
            NavigationStack {
                Group {
                    if store.entries.isEmpty {
                        EmptyStateView()
                    } else {
                        List {
                            ForEach(store.entries) { entry in
                                Button {
                                    selectedEntry = entry
                                } label: {
                                    EntryRow(entry: entry)
                                }
                                .buttonStyle(.plain)
                                .onDrag {
                                    NSItemProvider(object: entry.id.uuidString as NSString)
                                }
                            }
                            .onDelete(perform: deleteEntries)
                        }
                    }
                }
                .navigationTitle("My Diary")
                .toolbar {
                    ToolbarItem(placement: .primaryAction) {
                        Button {
                            showingAddEntry = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .keyboardShortcut("n", modifiers: .command)
                    }
                }
                .sheet(isPresented: $showingAddEntry) {
                    AddEntryView(store: store)
                }
                .sheet(item: $selectedEntry) { entry in
                    EntryDetailView(store: store, entry: entry)
                }
            }
        }
    }
    
    private func deleteEntries(at offsets: IndexSet) {
        for index in offsets {
            store.deleteEntry(filteredEntries[index])
        }
    }
    
    private func filterLabel(for filter: EntryFilter) -> some View {
        let count: Int
        switch filter {
        case .all:
            count = store.entries.count
        case .favorites:
            count = store.entries.filter { $0.isFavorite }.count
        case .recent:
            count = min(10, store.entries.count)
        }
        
        return Label {
            HStack {
                Text(filter.title)
                Spacer()
                Text("\(count)")
                    .foregroundStyle(.secondary)
                    .font(.caption)
            }
        } icon: {
            Image(systemName: filter.icon)
        }
    }
}

// MARK: - Supporting Views

enum EntryFilter: String, CaseIterable, Identifiable {
    case all = "All Entries"
    case favorites = "Favorites"
    case recent = "Recent"
    
    var id: String { rawValue }
    
    var title: String { rawValue }
    
    var icon: String {
        switch self {
        case .all: return "book.closed"
        case .favorites: return "heart.fill"
        case .recent: return "clock"
        }
    }
}

struct EntryListView: View {
    let entries: [DiaryEntry]
    @Binding var selectedEntry: DiaryEntry?
    let deleteAction: (IndexSet) -> Void
    
    var body: some View {
        Group {
            if entries.isEmpty {
                EmptyStateView()
            } else {
                List {
                    ForEach(entries) { entry in
                        Button {
                            selectedEntry = entry
                        } label: {
                            EntryRow(entry: entry)
                        }
                        .buttonStyle(.plain)
                        .onDrag {
                            NSItemProvider(object: entry.id.uuidString as NSString)
                        }
                    }
                    .onDelete(perform: deleteAction)
                }
            }
        }
        .navigationTitle("Entries")
    }
}

struct EmptyStateView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "book.closed")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("No Diary Entries")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Tap the + button to create your first entry")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

struct EmptyDetailView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            Text("Select an Entry")
                .font(.title2)
                .fontWeight(.semibold)
            Text("Choose an entry from the list to view its details")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}

// Row view for each entry in the list
struct EntryRow: View {
    let entry: DiaryEntry
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(entry.title)
                    .font(.headline)
                    .lineLimit(1)
                Spacer()
                if entry.isFavorite {
                    Image(systemName: "heart.fill")
                        .foregroundStyle(.red)
                        .font(.caption)
                }
            }
            Text(entry.content)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(entry.formattedDate)
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    ContentView()
}
