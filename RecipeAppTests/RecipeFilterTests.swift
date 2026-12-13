import XCTest
@testable import RecipeApp

/// Unit tests for the search and favorites filter of the list screen.
final class RecipeFilterTests: XCTestCase {

    private let recipes = Recipe.samples

    private func names(_ query: String, favoritesOnly: Bool = false, favorites: Set<Recipe.ID> = []) -> [String] {
        RecipeFilter.apply(to: recipes, query: query, favoritesOnly: favoritesOnly, favorites: favorites).map(\.name)
    }

    private func recipe(_ id: Recipe.ID) -> Recipe {
        recipes.first { $0.id == id }!
    }

    func testEmptyOrBlankSearchKeepsEveryRecipeInOrder() {
        XCTAssertEqual(RecipeFilter.apply(to: recipes, query: "", favoritesOnly: false, favorites: []), recipes)
        XCTAssertEqual(RecipeFilter.apply(to: recipes, query: "  \n", favoritesOnly: false, favorites: []), recipes)
    }

    func testNameMatchIgnoresCaseAndSurroundingSpaces() {
        XCTAssertEqual(names("rAmEn"), ["Miso Ramen"])
        XCTAssertEqual(names("  toast "), ["Avocado Toast"])
    }

    func testIngredientMatchFindsEveryRecipeWithIt() {
        XCTAssertEqual(names("egg"), ["Spaghetti Carbonara", "Blueberry Pancakes", "Miso Ramen"])
        XCTAssertEqual(names("tomato"), ["Greek Salad", "Chicken Tikka Masala"])
    }

    func testAccentsAreIgnored() {
        XCTAssertEqual(names("f\u{E9}ta"), ["Greek Salad"])
    }

    func testNoMatchGivesAnEmptyList() {
        XCTAssertEqual(names("Lasagna"), [])
    }

    func testFavoritesOnlyKeepsOnlyFavorites() {
        XCTAssertEqual(names("", favoritesOnly: true, favorites: ["toast", "salad"]), ["Greek Salad", "Avocado Toast"])
        XCTAssertEqual(names("", favoritesOnly: true, favorites: []), [])
    }

    func testFavoritesAreIgnoredWhenTheFilterIsOff() {
        XCTAssertEqual(names("", favoritesOnly: false, favorites: ["toast"]).count, recipes.count)
    }

    func testSearchAndFavoritesOnlyCombine() {
        XCTAssertEqual(names("egg", favoritesOnly: true, favorites: ["spaghetti", "pancakes", "salad"]),
                       ["Spaghetti Carbonara", "Blueberry Pancakes"])
    }

    func testMatchingIngredientIsGivenOnlyWhenTheNameDoesNotMatch() {
        XCTAssertEqual(RecipeFilter.matchingIngredient(of: recipe("spaghetti"), query: "egg"), "Eggs")
        XCTAssertEqual(RecipeFilter.matchingIngredient(of: recipe("ramen"), query: "EGG"), "Egg")
        XCTAssertNil(RecipeFilter.matchingIngredient(of: recipe("ramen"), query: "ramen"))
        XCTAssertNil(RecipeFilter.matchingIngredient(of: recipe("ramen"), query: ""))
        XCTAssertNil(RecipeFilter.matchingIngredient(of: recipe("toast"), query: "egg"))
    }
}

/// Unit tests for how the favorites are saved.
final class FavoriteStorageTests: XCTestCase {

    func testEncodeIsSortedAndDecodeRoundTrips() {
        let ids: Set<Recipe.ID> = ["toast", "chicken", "spaghetti"]
        XCTAssertEqual(FavoriteStorage.encode(ids), "chicken,spaghetti,toast")
        XCTAssertEqual(FavoriteStorage.decode(FavoriteStorage.encode(ids)), ids)
    }

    func testNoFavoritesIsAnEmptyStringAndBack() {
        XCTAssertEqual(FavoriteStorage.encode([]), "")
        XCTAssertEqual(FavoriteStorage.decode(""), [])
    }

    func testDecodeSkipsBlanksAndSpaces() {
        XCTAssertEqual(FavoriteStorage.decode(" toast, ,salad ,"), ["toast", "salad"])
    }

    func testSampleIDsAreUniqueAndTheDefaultsExist() {
        let ids = Recipe.samples.map(\.id)
        XCTAssertEqual(Set(ids).count, ids.count, "recipe ids must be unique")
        XCTAssertTrue(Recipe.defaultFavoriteIDs.isSubset(of: Set(ids)))
    }
}
