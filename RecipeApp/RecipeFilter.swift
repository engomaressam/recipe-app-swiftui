import Foundation

/// The list screen's search and favorites filter. It is plain Swift with no SwiftUI,
/// so the unit tests in RecipeAppTests can check it directly.
enum RecipeFilter {

    /// The recipes to show, in their original order.
    ///
    /// - The search text matches a recipe's name or any of its ingredients, ignoring case
    ///   and accents. An empty or blank search keeps every recipe.
    /// - With `favoritesOnly` on, only recipes whose id is in `favorites` stay.
    static func apply(to recipes: [Recipe], query: String, favoritesOnly: Bool, favorites: Set<Recipe.ID>) -> [Recipe] {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        return recipes.filter { recipe in
            if favoritesOnly && !favorites.contains(recipe.id) {
                return false
            }
            if query.isEmpty {
                return true
            }
            return matches(recipe.name, query) || recipe.ingredients.contains { matches($0, query) }
        }
    }

    /// The ingredient that made a recipe match when its name did not, so the row can say
    /// why it is in the results. `nil` for an empty search or a match on the name.
    static func matchingIngredient(of recipe: Recipe, query: String) -> String? {
        let query = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !query.isEmpty, !matches(recipe.name, query) else {
            return nil
        }
        return recipe.ingredients.first { matches($0, query) }
    }

    private static func matches(_ text: String, _ query: String) -> Bool {
        text.range(of: query, options: [.caseInsensitive, .diacriticInsensitive]) != nil
    }
}

/// Keeps the favorite recipe ids in UserDefaults as one comma-separated string,
/// the kind of value `@AppStorage` can hold.
enum FavoriteStorage {
    static let key = "favoriteRecipeIDs"

    static func decode(_ raw: String) -> Set<Recipe.ID> {
        Set(raw.split(separator: ",")
            .map { $0.trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty })
    }

    /// Sorted, so the same set always gives the same string.
    static func encode(_ ids: Set<Recipe.ID>) -> String {
        ids.sorted().joined(separator: ",")
    }
}
