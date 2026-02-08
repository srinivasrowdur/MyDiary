//
//  EntryDetailView.swift
//  MyDiary
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import SwiftUI

struct EntryDetailView: View {
    @ObservedObject var store: DiaryStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    let entry: DiaryEntry
    @State private var isEditing = false
    @State private var editedTitle: String
    @State private var editedContent: String
    @State private var editedIsFavorite: Bool
    @State private var showingDeleteAlert = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title, content
    }
    
    init(store: DiaryStore, entry: DiaryEntry) {
        self.store = store
        self.entry = entry
        _editedTitle = State(initialValue: entry.title)
        _editedContent = State(initialValue: entry.content)
        _editedIsFavorite = State(initialValue: entry.isFavorite)
    }
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Title section
                    if isEditing {
                        TextField("Title", text: $editedTitle)
                            .font(.title2)
                            .fontWeight(.bold)
                            .textFieldStyle(.roundedBorder)
                            .focused($focusedField, equals: .title)
                    } else {
                        Text(entry.title)
                            .font(horizontalSizeClass == .regular ? .largeTitle : .title2)
                            .fontWeight(.bold)
                    }
                    
                    // Metadata section
                    HStack {
                        Label(entry.formattedDate, systemImage: "calendar")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                        
                        Spacer()
                        
                        Button {
                            toggleFavorite()
                        } label: {
                            Label(
                                editedIsFavorite ? "Remove from Favorites" : "Add to Favorites",
                                systemImage: editedIsFavorite ? "heart.fill" : "heart"
                            )
                            .foregroundStyle(editedIsFavorite ? .red : .secondary)
                            .font(.title3)
                            .labelStyle(.iconOnly)
                        }
                        .buttonStyle(.borderless)
                        .keyboardShortcut("f", modifiers: .command)
                    }
                    
                    Divider()
                    
                    // Content section
                    if isEditing {
                        VStack(alignment: .leading) {
                            Text("Content")
                                .font(.headline)
                                .foregroundStyle(.secondary)
                            TextEditor(text: $editedContent)
                                .frame(minHeight: horizontalSizeClass == .regular ? 400 : 300)
                                .padding(8)
                                .background(Color.gray.opacity(0.1))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                .focused($focusedField, equals: .content)
                        }
                    } else {
                        Text(entry.content)
                            .font(.body)
                            .lineSpacing(4)
                    }
                    
                    Spacer(minLength: 40)
                    
                    // Delete button for iPad
                    if horizontalSizeClass == .regular && !isEditing {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Label("Delete Entry", systemImage: "trash")
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.large)
                    }
                }
                .padding(horizontalSizeClass == .regular ? 40 : 16)
                .frame(maxWidth: horizontalSizeClass == .regular ? 800 : .infinity)
            }
            .navigationTitle("Entry Details")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    if horizontalSizeClass == .compact {
                        Button("Close") {
                            dismiss()
                        }
                    }
                }
                
                ToolbarItem(placement: .primaryAction) {
                    if isEditing {
                        Button("Save") {
                            saveChanges()
                        }
                        .keyboardShortcut(.defaultAction)
                        .disabled(editedTitle.isEmpty || editedContent.isEmpty)
                    } else {
                        Button("Edit") {
                            isEditing = true
                        }
                        .keyboardShortcut("e", modifiers: .command)
                    }
                }
                
                ToolbarItem(placement: .destructiveAction) {
                    if !isEditing {
                        Button(role: .destructive) {
                            showingDeleteAlert = true
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                        .keyboardShortcut(.delete, modifiers: .command)
                    }
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .alert("Delete Entry", isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    deleteEntry()
                }
            } message: {
                Text("Are you sure you want to delete this entry? This action cannot be undone.")
            }
        }
    }
    
    private func toggleFavorite() {
        editedIsFavorite.toggle()
        var updatedEntry = entry
        updatedEntry.isFavorite = editedIsFavorite
        store.updateEntry(updatedEntry)
    }
    
    private func saveChanges() {
        var updatedEntry = entry
        updatedEntry.title = editedTitle
        updatedEntry.content = editedContent
        updatedEntry.isFavorite = editedIsFavorite
        store.updateEntry(updatedEntry)
        isEditing = false
        dismiss()
    }
    
    private func deleteEntry() {
        store.deleteEntry(entry)
        dismiss()
    }
}

#Preview {
    EntryDetailView(
        store: DiaryStore(),
        entry: DiaryEntry(
            title: "Sample Entry",
            content: "This is a sample diary entry for preview purposes.",
            date: Date(),
            isFavorite: true
        )
    )
}
