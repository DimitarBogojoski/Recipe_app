# Recipe App

A Flutter app for browsing recipes, built on the free [TheMealDB API](https://www.themealdb.com/api.php).

## Features

- **Categories:** a list of cards with the category name, image and short description, plus a search field.
- **Meals by category:** a grid of meals (image and name) for the selected category, with search limited to that category.
- **Recipe details:** image, name, category and area, ingredients with measures, instructions, and a YouTube link when available.
- **Random recipe:** a button in the AppBar opens a random full recipe.

## API endpoints

| Purpose | Endpoint |
|---|---|
| All categories | `/categories.php` |
| Meals by category | `/filter.php?c={category}` |
| Search meals by name | `/search.php?s={query}` |
| Recipe details | `/lookup.php?i={id}` |
| Random recipe | `/random.php` |

Base URL: `https://www.themealdb.com/api/json/v1/1`

## Project structure

```
lib/
├── main.dart                     # App entry point, theme
├── models/
│   ├── category.dart             # Category model
│   ├── meal.dart                 # Meal model (id, name, image)
│   └── meal_detail.dart          # Full recipe model
├── services/
│   └── api_service.dart          # All HTTP calls to TheMealDB
├── screens/
│   ├── categories_screen.dart    # Home screen, category search, random button
│   ├── meals_screen.dart         # Meals grid and search for a category
│   └── meal_detail_screen.dart   # Recipe details
└── widgets/
    ├── category_card.dart
    ├── meal_card.dart
    └── search_field.dart
```

## Tech stack

- Flutter (Material 3)
- [`http`](https://pub.dev/packages/http) for API requests
- [`url_launcher`](https://pub.dev/packages/url_launcher) for opening YouTube links

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- VS Code with the Flutter extension (or Android Studio)
- On Windows: **Developer Mode** enabled (required for plugin builds)

### Run

```bash
git clone https://github.com/DimitarBogojoski/Recipe_app
cd recipe_app
flutter pub get
flutter run
```

You can also press `F5` in VS Code and pick a device (emulator, phone, Chrome or Windows).

### Android configuration

`android/app/src/main/AndroidManifest.xml` needs the following before `<application>`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>

<queries>
  <intent>
    <action android:name="android.intent.action.VIEW"/>
    <data android:scheme="https"/>
  </intent>
</queries>
```

## Notes

- `search.php` returns meals from all categories, so results are filtered by `strCategory` to match the selected category.
- Search on the meals screen is debounced (400 ms) to avoid a request on every keystroke.
- Ingredients are built from `strIngredient1..20` and `strMeasure1..20`, skipping empty values.
- The meals grid uses 4 columns with square images; adjust `crossAxisCount` and `childAspectRatio` in `meals_screen.dart` to change the layout.

## Troubleshooting

- **"Building with plugins requires symlink support"** (Windows): enable Developer Mode (`start ms-settings:developers`).
- **"No Material widget found"**: make sure all files import `package:flutter/material.dart` and remove any stray `material_ui` imports or dependency.
- **Old screen after changes:** stop the app and run it again, or run `flutter clean` and `flutter pub get`.

## Credits

Recipe data and images are provided by [TheMealDB](https://www.themealdb.com).

## Sreenshots

![alt text](<screenshots/Screenshot 2026-12-22 203855.png>)
![alt text](<screenshots/Screenshot 2026-12-22 203943.png>)
![alt text](<screenshots/Screenshot 2026-12-22 204021.png>)
![alt text](<screenshots/Screenshot 2026-12-29 170326.png>)
![alt text](<screenshots/Screenshot 2026-12-29 170402.png>)
![alt text](<screenshots/Screenshot 2026-12-29 170428.png>)