//
//  MyDiaryUITests.swift
//  MyDiaryUITests
//
//  Created by Srinivas Rowdur on 08/02/2026.
//

import XCTest

final class MyDiaryUITests: XCTestCase {
    
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    @MainActor
    func testAppLaunch() throws {
        XCTAssertEqual(app.state, .runningForeground)
    }
    
    @MainActor
    func testEmptyState() throws {
        let emptyStateText = app.staticTexts["No Diary Entries"]
        XCTAssertTrue(emptyStateText.exists)
        
        let instructionText = app.staticTexts["Tap the + button to create your first entry"]
        XCTAssertTrue(instructionText.exists)
    }
    
    @MainActor
    func testNavigateToAddEntry() throws {
        // Find and tap the add button
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        // Verify add entry view appears
        let newEntryTitle = app.staticTexts["New Entry"]
        XCTAssertTrue(newEntryTitle.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testCreateNewEntry() throws {
        // Open add entry view
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        // Wait for the form to appear
        let titleField = app.textFields["Entry title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        
        // Fill in the form
        titleField.tap()
        titleField.typeText("My First Entry")
        
        // Find and tap the text editor for content
        let textEditor = app.textViews.firstMatch
        if textEditor.exists {
            textEditor.tap()
            textEditor.typeText("This is my first diary entry content.")
        }
        
        // Save the entry
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.exists)
        saveButton.tap()
        
        // Verify entry appears in list
        let entryTitle = app.staticTexts["My First Entry"]
        XCTAssertTrue(entryTitle.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testEmptyFieldValidation() throws {
        // Open add entry view
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        // Wait for save button
        let saveButton = app.buttons["Save"]
        XCTAssertTrue(saveButton.waitForExistence(timeout: 2))
        
        // Save button should be disabled initially
        XCTAssertFalse(saveButton.isEnabled)
    }
    
    @MainActor
    func testCancelEntry() throws {
        // Open add entry view
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        // Tap cancel
        let cancelButton = app.buttons["Cancel"]
        XCTAssertTrue(cancelButton.waitForExistence(timeout: 2))
        cancelButton.tap()
        
        // Should return to main view
        let navigationTitle = app.staticTexts["My Diary"]
        XCTAssertTrue(navigationTitle.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testMarkEntryAsFavorite() throws {
        // Open add entry view
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        // Fill in form
        let titleField = app.textFields["Entry title"]
        XCTAssertTrue(titleField.waitForExistence(timeout: 2))
        titleField.tap()
        titleField.typeText("Favorite Entry")
        
        let textEditor = app.textViews.firstMatch
        if textEditor.exists {
            textEditor.tap()
            textEditor.typeText("This is a favorite entry.")
        }
        
        // Toggle favorite
        let favoriteToggle = app.switches["Mark as Favorite"]
        if favoriteToggle.exists {
            favoriteToggle.tap()
        }
        
        // Save
        let saveButton = app.buttons["Save"]
        saveButton.tap()
        
        // Verify favorite icon appears
        let heartIcon = app.images.matching(identifier: "heart.fill").firstMatch
        XCTAssertTrue(heartIcon.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testViewEntryDetails() throws {
        // First create an entry
        createTestEntry(title: "Detail Test Entry", content: "Testing detail view.")
        
        // Tap on the entry to view details
        let entryButton = app.buttons["Detail Test Entry"].firstMatch
        if !entryButton.exists {
            app.staticTexts["Detail Test Entry"].firstMatch.tap()
        } else {
            entryButton.tap()
        }
        
        // Verify detail view appears
        let detailTitle = app.staticTexts["Entry Details"]
        XCTAssertTrue(detailTitle.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testEditEntry() throws {
        // Create an entry
        createTestEntry(title: "Original Title", content: "Original content")
        
        // Open the entry
        let entryButton = app.buttons["Original Title"].firstMatch
        if !entryButton.exists {
            app.staticTexts["Original Title"].firstMatch.tap()
        } else {
            entryButton.tap()
        }
        
        // Tap edit button
        let editButton = app.buttons["Edit"]
        XCTAssertTrue(editButton.waitForExistence(timeout: 2))
        editButton.tap()
        
        // Modify the title
        let editTitleField = app.textFields.element(boundBy: 0)
        if editTitleField.exists {
            editTitleField.tap()
            editTitleField.clearText()
            editTitleField.typeText("Updated Title")
        }
        
        // Save changes
        let saveButton = app.buttons["Save"]
        if saveButton.exists {
            saveButton.tap()
        }
    }
    
    @MainActor
    func testDeleteEntryWithSwipe() throws {
        // Create an entry
        createTestEntry(title: "Delete Me", content: "This entry will be deleted")
        
        // Find the entry cell and swipe
        let cells = app.cells
        if cells.count > 0 {
            let firstCell = cells.firstMatch
            firstCell.swipeLeft()
            
            // Tap delete button
            let deleteButton = app.buttons["Delete"]
            if deleteButton.exists {
                deleteButton.tap()
            }
        }
        
        // Verify empty state appears again
        let emptyStateText = app.staticTexts["No Diary Entries"]
        XCTAssertTrue(emptyStateText.waitForExistence(timeout: 2))
    }
    
    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
    
    // MARK: - Helper Methods
    
    @MainActor
    private func createTestEntry(title: String, content: String) {
        let addButton = app.buttons.matching(identifier: "plus").firstMatch
        if !addButton.exists {
            app.navigationBars.buttons.element(boundBy: 0).tap()
        } else {
            addButton.tap()
        }
        
        let titleField = app.textFields["Entry title"]
        _ = titleField.waitForExistence(timeout: 2)
        titleField.tap()
        titleField.typeText(title)
        
        let textEditor = app.textViews.firstMatch
        textEditor.tap()
        textEditor.typeText(content)
        
        app.buttons["Save"].tap()
        
        // Wait for return to main screen
        sleep(1)
    }
}
// Helper extension for clearing text fields
extension XCUIElement {
    func clearText() {
        guard let stringValue = self.value as? String else {
            return
        }
        
        self.tap()
        
        let deleteString = String(repeating: XCUIKeyboardKey.delete.rawValue, count: stringValue.count)
        self.typeText(deleteString)
    }
}

