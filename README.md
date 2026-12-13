# RecipeApp (SwiftUI)

[![iOS build and tests](https://github.com/engomaressam/recipe-app-swiftui/actions/workflows/ios.yml/badge.svg)](https://github.com/engomaressam/recipe-app-swiftui/actions/workflows/ios.yml)

A small iOS recipe app built with SwiftUI: a list of recipes you can search by name or ingredient, a detail screen for each one, and favorites that you can toggle from both screens and that stay saved on the device.

## Features

- **Recipe list:** "My Recipes", with a search bar that stays visible. Each row shows a photo thumbnail, the name, a short description and a heart.
- **Search by name or ingredient:** the list filters as you type, ignoring case and accents. A recipe found through an ingredient says which one ("Contains eggs"). If nothing matches, an empty-state message appears.
- **Detail screen:** a large photo, the description, a favorite status line ("In your favorites" / "Not in your favorites") and the ingredients list.
- **Favorites:** tap the heart on a row, or the Add/Remove button on the detail screen. The heart, the status text and the button label change at once, and both screens always agree. Favorites are saved on the device, so they are still there after a restart.
- **Favorites only:** the heart button in the navigation bar hides every recipe that is not a favorite. With no favorites left, the list says how to add one.
- **Dark Mode:** every screen follows the system appearance.

## Screenshots

iPhone 16 simulator, iOS 18.6. The UI tests took these on the CI runner.

| Recipe list | Search by ingredient | Favorites only | After "Add to Favorites" |
|---|---|---|---|
| ![Recipe list](docs/screenshots/list.png) | ![Search for "egg" with the matching ingredient under each recipe](docs/screenshots/ingredient-search.png) | ![Only the favorite recipes](docs/screenshots/favorites-only.png) | ![Greek Salad added to favorites](docs/screenshots/favorite.png) |

The same app in Dark Mode:

| Recipe list | Search | Detail | After "Add to Favorites" |
|---|---|---|---|
| ![Recipe list in Dark Mode](docs/screenshots/list-dark.png) | ![Search for "Ramen" in Dark Mode](docs/screenshots/search-dark.png) | ![Greek Salad detail in Dark Mode](docs/screenshots/detail-dark.png) | ![Greek Salad added to favorites in Dark Mode](docs/screenshots/favorite-dark.png) |

## Beyond the course project

The course project asked for the list, a search by name, the detail screen and a favorite toggle held in memory. On top of that I added:

- favorites saved with `@AppStorage`, keyed by a stable recipe id so they survive a restart;
- the favorites-only filter, with its own empty state;
- search across ingredients as well as names, with a hint showing which ingredient matched;
- the filter logic moved into plain Swift (`RecipeFilter`) and covered by unit tests;
- UI tests for every feature, run on every push by GitHub Actions on a macOS runner, including a second pass in Dark Mode;
- the Xcode project generated from a small XcodeGen spec, so it stays reviewable.

## How it is built

| File | What it holds |
|---|---|
| `RecipeApp/Recipe.swift` | The `Recipe` model (`Identifiable`, `Hashable`, with a stable string id), the six sample recipes and the default favorites |
| `RecipeApp/RecipeFilter.swift` | The search and favorites filter, and how the favorite ids are stored (`FavoriteStorage`); plain Swift, no SwiftUI |
| `RecipeApp/ContentView.swift` | The list screen: `NavigationStack`, `List`, `NavigationLink`, `.searchable`, the favorites-only button, the empty states and the saved favorites (`@AppStorage`) |
| `RecipeApp/RecipeRowView.swift` | One list row: the thumbnail from the asset catalog, the name, the description, the matched ingredient and the heart button |
| `RecipeApp/RecipeDetailView.swift` | The detail screen: the large photo, name, description, favorite status, ingredients and the Add/Remove Favorites button |
| `RecipeApp/Assets.xcassets` | The six recipe photos, the app icon and the accent color |
| `RecipeAppTests/RecipeFilterTests.swift` | Unit tests for the filter and the favorites storage |
| `RecipeAppUITests/RecipeAppUITests.swift` | UI tests that walk the app and save a screenshot of each screen |

`ContentView` owns the state. The favorite ids live in one `@AppStorage` value; the row and detail views only display what they are given, and when the user taps a heart or the button they call their `onToggle` callback. The parent updates the stored set, and SwiftUI redraws every view that shows that recipe. The detail screen is reached through `navigationDestination(for:)` and looks the recipe up by its id, so it always shows the current state.

## Tests

On the last CI run: 13 unit tests and 7 UI tests, all passing.

The unit tests check that the search:

- matches names and ingredients, ignoring case, accents and surrounding spaces;
- keeps the original order;
- combines with the favorites-only filter;
- names the matching ingredient only when the name did not match.

They also check that the favorite ids are saved and read back unchanged.

The UI tests check:

- the four main screens, step by step, with what each one must show;
- a toggle made on the detail screen appears in the list;
- the heart in a row toggles the favorite without opening the recipe;
- a search with no match shows the empty state;
- a search for an ingredient lists every recipe that has it and says so in the row;
- the favorites-only filter, down to the empty state when the last favorite is removed;
- a favorite is still there after the app is closed and opened again.

Each UI test launches the app with `-resetFavorites`, so it starts from the default favorites.

## Run it

Requirements: Xcode 16 or later, iOS 17 or later.

1. Open `RecipeApp.xcodeproj` in Xcode.
2. Pick an iPhone simulator (iPhone 16 is the one used here) and press Run (Cmd+R).

The project file is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen). After you change `project.yml` or add a file, run `xcodegen generate`.

To run all the tests from the command line:

```sh
xcodebuild test -project RecipeApp.xcodeproj -scheme RecipeApp \
  -destination "platform=iOS Simulator,name=iPhone 16"
```

## Continuous integration

`.github/workflows/ios.yml` runs on a GitHub macOS runner. It generates the project, boots an iPhone 16 simulator with a clean status bar, builds the app and runs the unit and UI tests. It then switches the simulator to Dark Mode and runs the four main screens again. The screenshots are uploaded as a build artifact.

## Credits

Built as the final project of the *Get Started with iOS App Development* course (IBM, on Coursera).

Recipe photos are from [Unsplash](https://unsplash.com) and used under the [Unsplash License](https://unsplash.com/license).

## License

MIT. See `LICENSE`. The photos keep their own Unsplash License.
