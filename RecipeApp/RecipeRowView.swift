import SwiftUI

/// One row of the recipe list: thumbnail, name, short description and a heart button.
/// The same view is reused for every recipe; it only shows the recipe it is given and
/// reports heart taps to its parent through `onToggle`.
struct RecipeRowView: View {
    let recipe: Recipe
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
            }

            Spacer()

            // Favorite toggle: filled red heart for a favorite, gray outline otherwise
            Button {
                onToggle()
            } label: {
                Image(systemName: recipe.isFavorite ? "heart.fill" : "heart")
                    .font(.title3)
                    .foregroundStyle(recipe.isFavorite ? .red : .gray)
            }
            .buttonStyle(.borderless)   // the heart gets its own tap area, so it does not open the recipe
            .accessibilityLabel(recipe.isFavorite ? "Remove \(recipe.name) from favorites" : "Add \(recipe.name) to favorites")
            .accessibilityIdentifier("favoriteButton-\(recipe.name)")
        }
        .padding(.vertical, 4)
    }
}

#Preview {
    List {
        RecipeRowView(
            recipe: Recipe(name: "Greek Salad", description: "Fresh Mediterranean", ingredients: ["Tomato", "Cucumber", "Feta", "Olives"], imageName: "salad", isFavorite: false),
            onToggle: {}
        )
        RecipeRowView(
            recipe: Recipe(name: "Avocado Toast", description: "Simple brunch", ingredients: ["Bread", "Avocado", "Salt", "Lemon"], imageName: "toast", isFavorite: true),
            onToggle: {}
        )
    }
}
