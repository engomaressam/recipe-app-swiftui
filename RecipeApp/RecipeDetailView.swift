import SwiftUI

/// The detail screen of one recipe: large photo, name, description, favorite status,
/// ingredients and a button that adds or removes the recipe from the favorites.
/// The parent owns the data; this view reports the button tap through `onToggle`.
struct RecipeDetailView: View {
    let recipe: Recipe
    let onToggle: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {

            // Large photo from Assets.xcassets
            Group {
                if let uiImage = UIImage(named: recipe.imageName) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                } else {
                    Color.gray
                        .aspectRatio(3 / 2, contentMode: .fit)
                }
            }
            .frame(maxWidth: .infinity)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .accessibilityLabel(Text("Photo of \(recipe.name)"))

            Text(recipe.name)
                .font(.largeTitle)
                .bold()

            Text(recipe.description)
                .foregroundStyle(.secondary)

            // Favorite status indicator
            HStack(spacing: 6) {
                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                    .foregroundStyle(recipe.isFavorite ? .red : .gray)
                    .accessibilityHidden(true)

                Text(recipe.isFavorite ? "In your favorites" : "Not in your favorites")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(recipe.isFavorite ? .red : .secondary)
                    .accessibilityIdentifier("favoriteStatus")
            }

            Text("Ingredients")
                .font(.headline)

            VStack(alignment: .leading, spacing: 6) {
                ForEach(recipe.ingredients, id: \.self) { item in
                    Text("• \(item)")
                }
            }

            Spacer()

            // Favorite toggle: icon and label follow the current state
            Button {
                onToggle()
            } label: {
                Label(
                    recipe.isFavorite ? "Remove from Favorites" : "Add to Favorites",
                    systemImage: recipe.isFavorite ? "heart.fill" : "heart"
                )
            }
            .tint(.red)
            .buttonStyle(.bordered)
            .accessibilityIdentifier("detailFavoriteButton")
        }
        .padding()
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(
            recipe: Recipe(name: "Miso Ramen", description: "Savory noodle soup", ingredients: ["Noodles", "Miso", "Broth", "Egg"], imageName: "ramen", isFavorite: false),
            onToggle: {}
        )
    }
}
