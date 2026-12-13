import SwiftUI

/// The detail screen of one recipe: large photo, name, description, favorite status,
/// ingredients and a button that adds or removes the recipe from the favorites.
/// The parent owns the data; this view reports the button tap through `onToggle`.
struct RecipeDetailView: View {
    let recipe: Recipe
    let isFavorite: Bool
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
                Image(systemName: isFavorite ? "heart.fill" : "heart")
                    .foregroundStyle(isFavorite ? .red : .gray)
                    .accessibilityHidden(true)

                Text(isFavorite ? "In your favorites" : "Not in your favorites")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(isFavorite ? .red : .secondary)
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
                    isFavorite ? "Remove from Favorites" : "Add to Favorites",
                    systemImage: isFavorite ? "heart.fill" : "heart"
                )
            }
            .tint(.red)
            .buttonStyle(.bordered)
        }
        .padding()
        .navigationTitle("Details")
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        RecipeDetailView(recipe: Recipe.samples[4], isFavorite: false, onToggle: {})
    }
}
