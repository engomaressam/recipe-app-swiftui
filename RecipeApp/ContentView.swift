import SwiftUI

// MARK: - Model

/// One recipe. `Identifiable` lets `List` and `ForEach` tell the rows apart by `id`.
struct Recipe: Identifiable {
    let id = UUID()
    let name: String
    let description: String
    let ingredients: [String]
    let imageName: String   // name of the image set in Assets.xcassets
    var isFavorite: Bool
}

// MARK: - Recipe list screen

struct ContentView: View {
    /// Text typed in the search bar.
    @State private var searchText = ""

    /// The single source of truth for the app. The row and detail views never change it
    /// themselves: they report a tap through their `onToggle` callback.
    @State private var recipes: [Recipe] = [
        Recipe(name: "Spaghetti Carbonara", description: "Classic Italian pasta", ingredients: ["Pasta", "Eggs", "Bacon", "Cheese"], imageName: "spaghetti", isFavorite: true),
        Recipe(name: "Greek Salad", description: "Fresh Mediterranean", ingredients: ["Tomato", "Cucumber", "Feta", "Olives"], imageName: "salad", isFavorite: false),
        Recipe(name: "Chicken Tikka Masala", description: "Creamy Indian curry", ingredients: ["Chicken", "Spices", "Cream", "Tomato"], imageName: "chicken", isFavorite: true),
        Recipe(name: "Blueberry Pancakes", description: "Fluffy breakfast", ingredients: ["Flour", "Milk", "Eggs", "Blueberries"], imageName: "pancakes", isFavorite: false),
        Recipe(name: "Miso Ramen", description: "Savory noodle soup", ingredients: ["Noodles", "Miso", "Broth", "Egg"], imageName: "ramen", isFavorite: false),
        Recipe(name: "Avocado Toast", description: "Simple brunch", ingredients: ["Bread", "Avocado", "Salt", "Lemon"], imageName: "toast", isFavorite: true)
    ]

    /// Recipes whose name contains the search text, ignoring case.
    /// An empty search shows every recipe.
    var filteredRecipes: [Recipe] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines)
        if query.isEmpty {
            return recipes
        } else {
            return recipes.filter {
                $0.name.localizedCaseInsensitiveContains(query)
            }
        }
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(filteredRecipes) { recipe in
                    NavigationLink(value: recipe.id) {
                        RecipeRowView(
                            recipe: recipe,
                            onToggle: { toggleFavorite(recipe) }
                        )
                    }
                }
            }
            .overlay {
                if filteredRecipes.isEmpty {
                    ContentUnavailableView.search(text: searchText)
                }
            }
            .navigationTitle("My Recipes")
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search recipes"
            )
            // The detail screen reads the recipe from `recipes` by its id, so it is
            // rebuilt from the current state after every toggle and both screens agree.
            .navigationDestination(for: Recipe.ID.self) { id in
                if let recipe = recipes.first(where: { $0.id == id }) {
                    RecipeDetailView(
                        recipe: recipe,
                        onToggle: { toggleFavorite(recipe) }
                    )
                }
            }
        }
    }

    /// Flips the favorite flag of one recipe in the @State array.
    /// SwiftUI then redraws every view that shows that recipe.
    private func toggleFavorite(_ recipe: Recipe) {
        if let index = recipes.firstIndex(where: { $0.id == recipe.id }) {
            recipes[index].isFavorite.toggle()
        }
    }
}

#Preview {
    ContentView()
}
