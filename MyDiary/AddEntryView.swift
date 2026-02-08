//
//  AddEntryView.swift
//  MyDiary
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import SwiftUI

struct AddEntryView: View {
    @ObservedObject var store: DiaryStore
    @Environment(\.dismiss) private var dismiss
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    
    @State private var title = ""
    @State private var content = ""
    @State private var isFavorite = false
    @FocusState private var focusedField: Field?
    
    enum Field {
        case title, content
    }
    
    var body: some View {
        NavigationStack {
            Form {
                Section("Title") {
                    TextField("Entry title", text: $title)
                        .focused($focusedField, equals: .title)
                        .submitLabel(.next)
                        .onSubmit {
                            focusedField = .content
                        }
                }
                
                Section("Content") {
                    TextEditor(text: $content)
                        .frame(minHeight: horizontalSizeClass == .regular ? 300 : 200)
                        .focused($focusedField, equals: .content)
                }
                
                Section {
                    Toggle("Mark as Favorite", isOn: $isFavorite)
                }
                
                if horizontalSizeClass == .regular {
                    Section {
                        HStack {
                            Spacer()
                            Button("Cancel") {
                                dismiss()
                            }
                            .keyboardShortcut(.cancelAction)
                            .buttonStyle(.bordered)
                            
                            Button("Save") {
                                saveEntry()
                            }
                            .keyboardShortcut(.defaultAction)
                            .buttonStyle(.borderedProminent)
                            .disabled(title.isEmpty || content.isEmpty)
                        }
                    }
                }
            }
            .formStyle(.grouped)
            .navigationTitle("New Entry")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .keyboardShortcut(.cancelAction)
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        saveEntry()
                    }
                    .keyboardShortcut(.defaultAction)
                    .disabled(title.isEmpty || content.isEmpty)
                }
                
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button("Done") {
                        focusedField = nil
                    }
                }
            }
            .onAppear {
                focusedField = .title
            }
        }
    }
    
    private func saveEntry() {
        let newEntry = DiaryEntry(
            title: title,
            content: content,
            date: Date(),
            isFavorite: isFavorite
        )
        store.addEntry(newEntry)
        dismiss()
    }
}

#Preview {
    AddEntryView(store: DiaryStore())
}
