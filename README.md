# MyDiary

A native iOS diary application built with SwiftUI, featuring local storage and comprehensive iPad support.

## Features

### Core Functionality
- ✅ Create, Read, Update, Delete (CRUD) diary entries
- ✅ Mark entries as favorites
- ✅ Local persistence using UserDefaults
- ✅ Automatic date formatting
- ✅ Entries sorted by date (newest first)

### iPad-Optimized Features
- ✅ Three-column NavigationSplitView layout
- ✅ Sidebar with filters (All, Favorites, Recent)
- ✅ Adaptive sheet sizes
- ✅ Keyboard shortcuts (Cmd+N, Cmd+E, Cmd+F, Cmd+Delete)
- ✅ Drag and drop support
- ✅ Enhanced typography and spacing for larger screens
- ✅ Focus management for keyboard navigation

### User Interface
- 📱 Optimized for iPhone with NavigationStack
- 💻 Optimized for iPad with NavigationSplitView
- 🎨 Native iOS design patterns
- 🌗 Supports system appearance (Light/Dark mode)
- ♿️ Accessibility support with Dynamic Type

## Technical Stack

- **Language**: Swift
- **Framework**: SwiftUI
- **Platform**: iOS 17.0+
- **Architecture**: MVVM pattern
- **Storage**: UserDefaults (Codable)
- **Testing**: Swift Testing framework

## Project Structure

```
MyDiary/
├── MyDiary/
│   ├── MyDiaryApp.swift          # App entry point
│   ├── ContentView.swift          # Main view with adaptive layouts
│   ├── AddEntryView.swift         # Create new entries
│   ├── EntryDetailView.swift     # View and edit entries
│   ├── DiaryEntry.swift           # Data model
│   └── DiaryStore.swift           # Data persistence layer
├── MyDiaryTests/
│   └── MyDiaryTests.swift         # Unit tests (15 tests)
└── MyDiaryUITests/
    └── MyDiaryUITests.swift       # UI tests (10+ tests)
```

## Testing

### Unit Tests
- ✅ 15 passing unit tests
- Coverage for DiaryEntry model
- Coverage for DiaryStore operations
- Data persistence validation

### UI Tests
- ✅ 10+ UI tests
- Complete user journey testing
- CRUD operations validation
- Cross-device compatibility

Run tests with: `Cmd+U` or `xcodebuild test`

## Requirements

- Xcode 16.0+
- iOS 17.0+
- iPhone and iPad support

## Installation

1. Clone the repository
2. Open `MyDiary.xcodeproj` in Xcode
3. Select your target device
4. Build and run (Cmd+R)

## Keyboard Shortcuts (iPad)

| Shortcut | Action |
|----------|--------|
| Cmd+N | Create new entry |
| Cmd+E | Edit current entry |
| Cmd+F | Toggle favorite |
| Cmd+Delete | Delete entry |
| Cmd+S | Save changes |
| Esc | Cancel action |

## License

Copyright © 2026 Srinivas Rowdur. All rights reserved.

## Author

Created by Srinivas Rowdur with assistance from Claude Code.
