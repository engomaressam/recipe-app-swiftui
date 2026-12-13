import SwiftUI

/// One row of the recipe list: thumbnail, name, short description and a heart button.
/// The same view is reused for every recipe; it only shows what it is given and reports
/// heart taps to its parent through `onToggle`.
struct RecipeRowView: View {
    let recipe: Recipe
    let isFavorite: Bool
    /// The ingredient that matched the search, when the name did not.
    var matchedIngredient: String? = nil
    let onToggle: () -> Void

    var body: some View {
        HStack(spacing: 12) {

            // Thumbnail from Assets.xcassets, with an SF Symbol if the image is missing
            Group {
                if let uiImage = UIImage(named: recipe.imageName) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                } else {
                    Image(systemName: "photo")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(.secondary)
                }
            }
            .frame(width: 44, height: 44)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            VStack(alignment: .leading, spacing: 2) {
                Text(recipe.name)
                    .font(.headline)

                Text(recipe.description)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                if let matchedIngredient {
                    Text("Contains \(matchedIngredient.lowercased())")
                        .font(.caption.weight(.medium))
                        .foregroundStyle(.red)
                }
            }

            Spacer()

            // Favorite toggle: filled red heart for a favorite, gray outline otherwise
            Button {
                onToggle()
            } label: {
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundStyle(isFavorite ? .red : .gray)
            }
            .buttonStyle(.borderless)   // the heart gets its own tap area, so it does not open the recipe
            .accessibilityLabel(isFavorite ? "Remove \(recipe.name) from favorites" : "Add \(recipe.name) to favorites")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        RecipeRowView(recipe: Recipe.samples[1], isFavorite: false, onToggle: {})
        RecipeRowView(recipe: Recipe.samples[5], isFavorite: true, onToggle: {})
        RecipeRowView(recipe: Recipe.samples[0], isFavorite: true, matchedIngredient: "Eggs", onToggle: {})
    }
}
