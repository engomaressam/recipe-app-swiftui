import XCTest

/// UI tests that walk the app the way a user would and check what each screen shows.
///
/// Several tests also save a Simulator screenshot at each step. The screenshots are
/// attached to the test report; when the environment variable SCREENSHOT_DIR is set
/// (run xcodebuild with TEST_RUNNER_SCREENSHOT_DIR=<folder>), they are also written to
/// that folder as PNG files, with SCREENSHOT_SUFFIX (for example "-dark") added to the name.
///
/// Every test launches the app with -resetFavorites, so it starts from the default favorites.
final class RecipeAppUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
    }

    // MARK: - The four project screens

    @MainActor
    func testProjectScreens() throws {
        let app = launchApp()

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
        XCTAssertTrue(app.staticTexts["Not in your favorites"].exists, "status text missing")
        XCTAssertTrue(app.buttons["Add to Favorites"].exists, "toggle button missing")
        snap("03-recipe-detail")

        // 4. Toggle: icon, status text and button label all change
        app.buttons["Add to Favorites"].tap()
        XCTAssertTrue(app.staticTexts["In your favorites"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Remove from Favorites"].exists)
        XCTAssertFalse(app.staticTexts["Not in your favorites"].exists)
        XCTAssertFalse(app.buttons["Add to Favorites"].exists)
        snap("04-favorite-toggled")
    }

    // MARK: - State shared between the screens

    @MainActor
    func testToggleOnDetailShowsInList() throws {
        let app = launchApp()
        XCTAssertTrue(heart(app, "Miso Ramen").waitForExistence(timeout: 15))
        XCTAssertEqual(heart(app, "Miso Ramen").label, "Add Miso Ramen to favorites")

        row(app, "Miso Ramen").tap()
        let add = app.buttons["Add to Favorites"]
        XCTAssertTrue(add.waitForExistence(timeout: 5))
        add.tap()
        XCTAssertTrue(app.buttons["Remove from Favorites"].waitForExistence(timeout: 5))

        app.navigationBars["Details"].buttons.element(boundBy: 0).tap()
        XCTAssertTrue(app.navigationBars["My Recipes"].waitForExistence(timeout: 5))
        XCTAssertTrue(waitForLabel(heart(app, "Miso Ramen"), "Remove Miso Ramen from favorites"))
        snap("05-list-after-detail-toggle")
    }

    @MainActor
    func testRowHeartTogglesWithoutOpeningRecipe() throws {
        let app = launchApp()
        XCTAssertTrue(heart(app, "Blueberry Pancakes").waitForExistence(timeout: 15))
        XCTAssertEqual(heart(app, "Blueberry Pancakes").label, "Add Blueberry Pancakes to favorites")

        heart(app, "Blueberry Pancakes").tap()
        XCTAssertTrue(waitForLabel(heart(app, "Blueberry Pancakes"), "Remove Blueberry Pancakes from favorites"))
        Thread.sleep(forTimeInterval: 1.0)
        XCTAssertTrue(app.navigationBars["My Recipes"].exists, "tapping the heart should not open the recipe")
        XCTAssertFalse(app.navigationBars["Details"].exists, "tapping the heart should not open the recipe")

        heart(app, "Blueberry Pancakes").tap()
        XCTAssertTrue(waitForLabel(heart(app, "Blueberry Pancakes"), "Add Blueberry Pancakes to favorites"))
    }

    @MainActor
    func testSearchWithNoMatchShowsEmptyState() throws {
        let app = launchApp()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 15))
        search.tap()
        search.typeText("Lasagna")
        XCTAssertFalse(row(app, "Spaghetti Carbonara").exists)
        XCTAssertTrue(app.staticTexts["No Results for \u{201C}Lasagna\u{201D}"].waitForExistence(timeout: 5))
    }

    // MARK: - Beyond the course project

    @MainActor
    func testSearchMatchesIngredients() throws {
        let app = launchApp()
        let search = app.searchFields.firstMatch
        XCTAssertTrue(search.waitForExistence(timeout: 15))
        search.tap()
        search.typeText("egg")
        for name in ["Spaghetti Carbonara", "Blueberry Pancakes", "Miso Ramen"] {
            XCTAssertTrue(row(app, name).waitForExistence(timeout: 5), "\(name) has eggs and should be listed")
        }
        for name in ["Greek Salad", "Chicken Tikka Masala", "Avocado Toast"] {
            XCTAssertFalse(row(app, name).exists, "\(name) has no eggs")
        }
        XCTAssertTrue(anyLabel(app, containing: "Contains eggs").exists, "the row should say which ingredient matched")
        snap("06-ingredient-search")
    }

    @MainActor
    func testFavoritesOnlyFilter() throws {
        let app = launchApp()
        let showFavorites = app.buttons["Show favorites only"]
        XCTAssertTrue(showFavorites.waitForExistence(timeout: 15))
        showFavorites.tap()
        XCTAssertTrue(app.buttons["Show all recipes"].waitForExistence(timeout: 5))

        let favorites = ["Spaghetti Carbonara", "Chicken Tikka Masala", "Avocado Toast"]
        for name in favorites {
            XCTAssertTrue(row(app, name).waitForExistence(timeout: 5), "\(name) is a favorite and should stay")
        }
        for name in ["Greek Salad", "Blueberry Pancakes", "Miso Ramen"] {
            XCTAssertFalse(row(app, name).exists, "\(name) is not a favorite")
        }
        snap("07-favorites-only")

        // Removing the favorites one by one empties the list and shows a hint
        for name in favorites {
            heart(app, name).tap()
            XCTAssertTrue(waitForGone(heart(app, name)), "\(name) should leave the favorites list")
        }
        XCTAssertTrue(app.staticTexts["No favorites yet"].waitForExistence(timeout: 5))

        app.buttons["Show all recipes"].tap()
        XCTAssertTrue(row(app, "Greek Salad").waitForExistence(timeout: 5))
        XCTAssertEqual(heart(app, "Avocado Toast").label, "Add Avocado Toast to favorites")
    }

    @MainActor
    func testFavoritesAreSavedBetweenLaunches() throws {
        let app = launchApp()
        XCTAssertTrue(heart(app, "Greek Salad").waitForExistence(timeout: 15))
        XCTAssertEqual(heart(app, "Greek Salad").label, "Add Greek Salad to favorites")
        heart(app, "Greek Salad").tap()
        XCTAssertTrue(waitForLabel(heart(app, "Greek Salad"), "Remove Greek Salad from favorites"))

        Thread.sleep(forTimeInterval: 1.0)   // give UserDefaults a moment to store the change
        app.terminate()
        app.launchArguments = []             // relaunch without the reset
        app.launch()
        XCTAssertTrue(heart(app, "Greek Salad").waitForExistence(timeout: 15))
        XCTAssertEqual(heart(app, "Greek Salad").label, "Remove Greek Salad from favorites")
    }

    // MARK: - Helpers

    /// Launches the app from the default favorites (see RecipeAppApp.init).
    @MainActor
    private func launchApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["-resetFavorites"]
        app.launch()
        return app
    }

    /// Waits until an element is gone.
    @MainActor
    private func waitForGone(_ element: XCUIElement, timeout: TimeInterval = 5) -> Bool {
        let deadline = Date().addingTimeInterval(timeout)
        while Date() < deadline {
            if !element.exists {
                return true
            }
            Thread.sleep(forTimeInterval: 0.2)
        }
        return false
    }

    /// Any element whose label contains the text. In a List the texts of a row are merged
    /// into the row's own label, so they are not always separate static texts.
    @MainActor
    private func anyLabel(_ app: XCUIApplication, containing text: String) -> XCUIElement {
        app.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text)).firstMatch
    }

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

    /// The heart button in a recipe's row, found by its accessibility label.
    @MainActor
    private func heart(_ app: XCUIApplication, _ name: String) -> XCUIElement {
        app.buttons.matching(NSPredicate(
            format: "label == %@ OR label == %@",
            "Add \(name) to favorites", "Remove \(name) from favorites"
        )).firstMatch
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
        let name = name + (ProcessInfo.processInfo.environment["SCREENSHOT_SUFFIX"] ?? "")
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
