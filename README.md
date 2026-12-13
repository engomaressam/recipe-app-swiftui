# RecipeApp (SwiftUI)

A small iOS recipe app built with SwiftUI: a searchable list of recipes, a detail screen for each one, and favorites you can toggle from both screens.

## Features

- **Recipe list:** "My Recipes" with a search bar that stays visible. Each row shows a photo thumbnail, the name, a short description and a heart.
- **Real-time search:** the list filters by recipe name as you type, ignoring case. If nothing matches, an empty-state message appears.
- **Detail screen:** a large photo, the description, a favorite status line ("In your favorites" / "Not in your favorites") and the ingredients list.
- **Favorites:** tap the heart on a row, or the Add/Remove button on the detail screen. The heart icon, the status text and the button label change at once, and both screens always agree.

## Screenshots

iPhone 16 simulator, iOS 18.6. The UI tests captured these on the CI runner.

| Recipe list | Search | Detail | After "Add to Favorites" |
|---|---|---|---|
| ![Recipe list](docs/screenshots/list.png) | ![Search for "Ramen"](docs/screenshots/search.png) | ![Greek Salad detail](docs/screenshots/detail.png) | ![Greek Salad added to favorites](docs/screenshots/favorite.png) |

## How it is built

| File | What it holds |
|---|---|
| `RecipeApp/ContentView.swift` | The `Recipe` model (`Identifiable`), the `@State` recipe array and search text, the filtering logic, and the list screen (`NavigationStack`, `List`, `ForEach`, `NavigationLink`, `.searchable`) |
| `RecipeApp/RecipeRowView.swift` | One list row: an `HStack` with the thumbnail from the asset catalog (`UIImage(named:)`), the name and description, and the heart button |
| `RecipeApp/RecipeDetailView.swift` | The detail screen: the large photo, name, description, favorite status, ingredients, and the Add/Remove Favorites button |
| `RecipeApp/Assets.xcassets` | The six recipe photos, the app icon and the accent color |
| `RecipeAppUITests/RecipeAppUITests.swift` | UI tests that walk the app and save a screenshot of each screen |

`ContentView` owns all the data. The row and detail views only display the recipe they are given; when the user taps a heart or the button, they call their `onToggle` callback. The parent then flips `isFavorite` in its `@State` array, and SwiftUI redraws every view that shows that recipe. The detail screen is reached through `navigationDestination(for:)` and looks the recipe up by its id, so it always shows the current state.

## Run it

Requirements: Xcode 16 or later, iOS 17 or later.

1. Open `RecipeApp.xcodeproj` in Xcode.
2. Pick an iPhone simulator (iPhone 16 is the one used here) and press Run (Cmd+R).

The project file is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen). After you change `project.yml`, run `xcodegen generate`.

To run the UI tests from the command line:

```sh
xcodebuild test -project RecipeApp.xcodeproj -scheme RecipeApp \
  -destination "platform=iOS Simulator,name=iPhone 16"
```

## Continuous integration

`.github/workflows/ios.yml` runs on a GitHub macOS runner. It generates the project, boots an iPhone 16 simulator with a clean status bar, builds the app and runs the UI tests. The screenshots the tests take are uploaded as a build artifact.

The four UI tests check:

- the four screens above, step by step, with what each one must show;
- a toggle made on the detail screen appears in the list;
- the heart in a row toggles the favorite without opening the recipe;
- a search with no match shows the empty state.

## Credits

Built as the final project of the *Get Started with iOS App Development* course (IBM, on Coursera).

Recipe photos are from [Unsplash](https://unsplash.com) and used under the [Unsplash License](https://unsplash.com/license).

## License

MIT. See `LICENSE`. The photos keep their own Unsplash License.
