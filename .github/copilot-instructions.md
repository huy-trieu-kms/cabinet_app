# Copilot Instructions for `cabinet_app`

## Project Overview

- **Architecture:** MVVM (Model-View-ViewModel) with feature-based modularity. Core logic is separated into `core`, `features`, `domain`, and `presentation` layers.
- **State Management:** Uses [Riverpod](https://riverpod.dev/) for dependency injection and state management.
- **Routing:** [GoRouter](https://pub.dev/packages/go_router) is used for navigation, with routes defined in `lib/routing/app_router.dart` and constants in `lib/core/constants/router.dart`.
- **Error Handling:** Global error state via `ErrorProvider` (see `lib/core/error/error_provider.dart`), surfaced as snackbars in `AppScaffold`.

## Directory Structure

- `lib/core/` – Constants, network, error, logging, models, storage, utils
- `lib/features/` – Feature modules (e.g., `auth`, `home`, `document`, etc.)
- `lib/routing/` – App-wide routing logic
- `lib/widgets/` – Reusable UI components
- `lib/theme/` – App theming
- `test/` – Widget and unit tests

## Key Patterns & Conventions

- **Feature Modules:** Each feature (e.g., `auth`, `home`) contains its own presentation, providers, and data logic for isolation and scalability.
- **App Scaffold:** All main pages are wrapped in `AppScaffold` (`lib/widgets/app_scaffold.dart`) for consistent layout and navigation.
- **Bottom Navigation:** Controlled via `bottomNavIndexProvider` and routes in `AppScaffold`.
- **Error Handling:** Use `ErrorProvider` to set/clear global errors; errors are shown as snackbars.
- **Routing:** Use route constants from `lib/core/constants/router.dart` and names from `lib/core/constants/string.dart`.
- **State Management:** Prefer Riverpod providers for all shared state and dependency injection.

## Build, Test, and Debug

- **Build:**
  - Run: `flutter run` (for development)
  - Build APK: `flutter build apk`
  - Build iOS: `flutter build ios`
- **Test:**
  - Run all tests: `flutter test`
  - Widget tests are in `test/widget_test.dart`
- **Analyze:**
  - Static analysis: `flutter analyze` (uses `analysis_options.yaml`)

## External Dependencies

- See `pubspec.yaml` for all dependencies (Riverpod, GoRouter, Dio, SharedPreferences, etc.).
- Environment variables via `flutter_dotenv`.

## Integration Points

- **Network:** All network logic is in `lib/core/network/`.
- **State:** Riverpod providers are defined per feature and in core for global state.
- **Routing:** Centralized in `lib/routing/app_router.dart`.

## Example: Adding a New Feature

1. Create a new folder in `lib/features/your_feature/`.
2. Add `presentation/`, `providers/`, and any data/model files.
3. Register routes in `lib/routing/app_router.dart`.
4. Use Riverpod for state and dependency management.

## Linting & Style

- Follows `flutter_lints` (see `analysis_options.yaml`).
- Prefer single quotes, avoid print statements (see linter rules).

---

**For questions or unclear conventions, review `README.md` and key files listed above, or ask for clarification.**
