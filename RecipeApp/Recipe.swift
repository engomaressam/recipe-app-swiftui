import Foundation

/// One recipe. The `id` is a short key that never changes between launches, so the
/// favorites saved on the device still point at the right recipes after a restart.
struct Recipe: Identifiable, Hashable {
    let id: String
    let name: String
    let description: String
    let ingredients: [String]
    let imageName: String   // name of the image set in Assets.xcassets
}

extension Recipe {
    /// The recipes the app ships with.
    static let samples: [Recipe] = [
        Recipe(id: "spaghetti", name: "Spaghetti Carbonara", description: "Classic Italian pasta", ingredients: ["Pasta", "Eggs", "Bacon", "Cheese"], imageName: "spaghetti"),
        Recipe(id: "salad", name: "Greek Salad", description: "Fresh Mediterranean", ingredients: ["Tomato", "Cucumber", "Feta", "Olives"], imageName: "salad"),
        Recipe(id: "chicken", name: "Chicken Tikka Masala", description: "Creamy Indian curry", ingredients: ["Chicken", "Spices", "Cream", "Tomato"], imageName: "chicken"),
        Recipe(id: "pancakes", name: "Blueberry Pancakes", description: "Fluffy breakfast", ingredients: ["Flour", "Milk", "Eggs", "Blueberries"], imageName: "pancakes"),
        Recipe(id: "ramen", name: "Miso Ramen", description: "Savory noodle soup", ingredients: ["Noodles", "Miso", "Broth", "Egg"], imageName: "ramen"),
        Recipe(id: "toast", name: "Avocado Toast", description: "Simple brunch", ingredients: ["Bread", "Avocado", "Salt", "Lemon"], imageName: "toast")
    ]

    /// The favorites on first launch, before the user has changed anything.
    static let defaultFavoriteIDs: Set<String> = ["spaghetti", "chicken", "toast"]
}
