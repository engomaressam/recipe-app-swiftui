import SwiftUI

// MARK: - Recipe list screen

struct ContentView: View {
    /// Text typed in the search bar.
    @State private var searchText = ""

    /// The heart button in the navigation bar: show only the favorites.
    @State private var showFavoritesOnly = false

    /// The favorite recipe ids, saved on the device so they survive a restart.
    /// This is the single source of truth for favorites: the row and detail views never
    /// change it themselves, they report a tap through their `onToggle` callback.
    @AppStorage(FavoriteStorage.key) private var storedFavorites = FavoriteStorage.encode(Recipe.defaultFavoriteIDs)

    private let recipes = Recipe.samples

    private var favorites: Set<Recipe.ID> {
        FavoriteStorage.decode(storedFavorites)
    }

    private var visibleRecipes: [Recipe] {
        RecipeFilter.apply(to: recipes, query: searchText, favoritesOnly: showFavoritesOnly, favorites: favorites)
    }

    var body: some View {
        NavigationStack {
            List {
                ForEach(visibleRecipes) { recipe in
                    NavigationLink(value: recipe.id) {
                        RecipeRowView(
                            recipe: recipe,
                            isFavorite: favorites.contains(recipe.id),
                            matchedIngredient: RecipeFilter.matchingIngredient(of: recipe, query: searchText),
                            onToggle: { toggleFavorite(recipe.id) }
                        )
                    }
                }
            }
            .overlay {
                emptyState
            }
            .navigationTitle("My Recipes")
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: "Search recipes or ingredients"
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        withAnimation {
                            showFavoritesOnly.toggle()
                        }
                    } label: {
                        Image(systemName: showFavoritesOnly ? "heart.circle.fill" : "heart.circle")
                            .font(.title3)
                    }
                    .tint(.red)
                    .accessibilityLabel(showFavoritesOnly ? "Show all recipes" : "Show favorites only")
                }
            }
            // The detail screen looks the recipe up by its id and reads the favorite state
            // from `favorites`, so it is rebuilt after every toggle and both screens agree.
            .navigationDestination(for: Recipe.ID.self) { id in
                if let recipe = recipes.first(where: { $0.id == id }) {
                    RecipeDetailView(
                        recipe: recipe,
                        isFavorite: favorites.contains(id),
                        onToggle: { toggleFavorite(id) }
                    )
                }
            }
        }
    }

    /// Shown over the list when nothing is left to show: no search match, or no favorites.
    @ViewBuilder
    private var emptyState: some View {
        if visibleRecipes.isEmpty {
            if searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ContentUnavailableView(
                    "No favorites yet",
                    systemImage: "heart",
                    description: Text("Tap the heart on a recipe to add it here.")
                )
            } else {
                ContentUnavailableView.search(text: searchText)
            }
        }
    }

    /// Adds the recipe to the favorites or removes it, and saves the new set.
    /// SwiftUI then redraws every view that shows that recipe.
    private func toggleFavorite(_ id: Recipe.ID) {
        var ids = favorites
        if ids.contains(id) {
            ids.remove(id)
        } else {
            ids.insert(id)
        }
        withAnimation {
            storedFavorites = FavoriteStorage.encode(ids)
        }
    }
}

#Preview {
    ContentView()
}
