import XCTest

/// UI tests that walk the app the way a user would and check what each screen shows.
///
/// `testProjectScreens` also saves a Simulator screenshot at each step. The screenshots
/// are attached to the test report; when the environment variable SCREENSHOT_DIR is set
/// (run xcodebuild with TEST_RUNNER_SCREENSHOT_DIR=<folder>), they are also written to
/// that folder as PNG files.
final class RecipeAppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - The four project screens

    @MainActor
    func testProjectScreens() throws {
        let app = XCUIApplication()
        app.launch()

        // 1. Recipe list: title, search bar, rows with image, name, description and heart
        XCTAssertTrue(app.navigationBars["My Recipes"].waitForExistence(timeout: 15))
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.exists, "search bar missing")
        for name in ["Spaghetti Carbonara", "Greek Salad", "Chicken Tikka Masala", "Blueberry Pancakes"] {
            XCTAssertTrue(row(app, name).exists, "\(name) row missing")
        }
        snap("01-recipe-list")

        // 2. Search: only the matching recipe stays in the list
        search.tap()
        search.typeText("Ramen\n")
        XCTAssertTrue(row(app, "Miso Ramen").waitForExistence(timeout: 5))
        for name in ["Spaghetti Carbonara", "Greek Salad", "Chicken Tikka Masala", "Blueberry Pancakes", "Avocado Toast"] {
            XCTAssertFalse(row(app, name).exists, "\(name) should be filtered out")
        }
        XCTAssertEqual(search.value as? String, "Ramen")
        snap("02-search-filtered")

        // Back to the full list
        if app.buttons["Cancel"].exists {
            app.buttons["Cancel"].tap()
        }
        if !row(app, "Greek Salad").waitForExistence(timeout: 3) {
            app.terminate()
            app.launch()
        }
        XCTAssertTrue(row(app, "Greek Salad").waitForExistence(timeout: 10))

        // 3. Detail view of a recipe that is not a favorite yet
        row(app, "Greek Salad").tap()
        XCTAssertTrue(app.navigationBars["Details"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Fresh Mediterranean"].exists)
        for item in ["Tomato", "Cucumber", "Feta", "Olives"] {
            XCTAssertTrue(app.staticTexts["• \(item)"].exists, "ingredient \(item) missing")
        }
        let status = app.staticTexts["favoriteStatus"]
        let toggle = app.buttons["detailFavoriteButton"]
        XCTAssertEqual(status.label, "Not in your favorites")
        XCTAssertEqual(toggle.label, "Add to Favorites")
        snap("03-recipe-detail")

        // 4. Toggle: icon, status text and button label all change
        toggle.tap()
        XCTAssertTrue(waitForLabel(status, "In your favorites"))
        XCTAssertEqual(toggle.label, "Remove from Favorites")
        snap("04-favorite-toggled")
    }

    // MARK: - State shared between the screens

    @MainActor
    func testToggleOnDetailShowsInList() throws {
        let app = XCUIApplication()
        app.launch()
        XCTAssertTrue(row(app, "Miso Ramen").waitForExistence(timeout: 15))

        row(app, "Miso Ramen").tap()
        let toggle = app.buttons["detailFavoriteButton"]
        XCTAssertTrue(toggle.waitForExistence(timeout: 5))
        XCTAssertEqual(toggle.label, "Add to Favorites")
        toggle.tap()
        XCTAssertTrue(waitForLabel(toggle, "Remove from Favorites"))

        app.navigationBars["Details"].buttons.element(boundBy: 0).tap()
        let heart = app.buttons["favoriteButton-Miso Ramen"]
        XCTAssertTrue(heart.waitForExistence(timeout: 5))
        XCTAssertTrue(waitForLabel(heart, "Remove Miso Ramen from favorites"))
        snap("05-list-after-detail-toggle")
    }

    @MainActor
    func testRowHeartTogglesWithoutOpeningRecipe() throws {
        let app = XCUIApplication()
        app.launch()
        let heart = app.buttons["favoriteButton-Blueberry Pancakes"]
        XCTAssertTrue(heart.waitForExistence(timeout: 15))
        XCTAssertEqual(heart.label, "Add Blueberry Pancakes to favorites")

        heart.tap()
        XCTAssertTrue(waitForLabel(heart, "Remove Blueberry Pancakes from favorites"))
        XCTAssertTrue(app.navigationBars["My Recipes"].exists, "tapping the heart should not open the recipe")

        heart.tap()
        XCTAssertTrue(waitForLabel(heart, "Add Blueberry Pancakes to favorites"))
    }

    @MainActor
    func testSearchWithNoMatchShowsEmptyState() throws {
        let app = XCUIApplication()
        app.launch()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 15))
        search.tap()
        search.typeText("Lasagna")
        XCTAssertFalse(row(app, "Spaghetti Carbonara").exists)
        XCTAssertTrue(app.staticTexts["No Results for \u{201C}Lasagna\u{201D}"].waitForExistence(timeout: 5))
    }

    // MARK: - Helpers

    /// Waits until an element shows the given label.
    @MainActor
    private func waitForLabel(_ element: XCUIElement, _ label: String, timeout: TimeInterval = 5) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if element.exists && element.label == label {
                return true
            }
            Thread.sleep(forTimeInterval: 0.2)
        }
        return false
    }

    /// The list row of a recipe: its name label, or the row element whose label starts with it.
    @MainActor
    private func row(_ app: XCUIApplication, _ name: String) -> XCUIElement {
        let text = app.staticTexts[name]
        if text.exists {
            return text
        }
        return app.cells.matching(NSPredicate(format: "label BEGINSWITH %@", name)).firstMatch
    }

    /// Takes a Simulator screenshot, attaches it to the test report and, when SCREENSHOT_DIR
    /// is set, saves it there. It then writes "<name>.ready" and waits a few seconds for
    /// "<name>.done", so a script on the Mac can photograph the Simulator window as well.
    @MainActor
    private func snap(_ name: String) {
        Thread.sleep(forTimeInterval: 1.0)   // let animations settle
        let shot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: shot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)

        guard let dir = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"], !dir.isEmpty else { return }
        let folder = URL(fileURLWithPath: dir, isDirectory: true)
        let files = FileManager.default
        try? files.createDirectory(at: folder, withIntermediateDirectories: true)
        try? shot.pngRepresentation.write(to: folder.appendingPathComponent("\(name).png"))

        let ready = folder.appendingPathComponent("\(name).ready").path
        let done = folder.appendingPathComponent("\(name).done").path
        guard files.createFile(atPath: ready, contents: Data()) else { return }
        let deadline = Date().addingTimeInterval(8)
        while Date() < deadline && !files.fileExists(atPath: done) {
            Thread.sleep(forTimeInterval: 0.2)
        }
    }
}
