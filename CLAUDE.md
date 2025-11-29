# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview
Meal Planner - A Flutter application for meal planning and recipe management.

## Tech Stack
- Flutter 3.24.3
- Dart 3.5.3
- Material Design 3 (useMaterial3: true)

## Planned Architecture
- Feature-first folder structure
- Repository pattern for data access
- Clean separation: UI → Controllers → Repositories → Data Sources
- State management: Provider/Riverpod (to be added)
- Local storage: SQLite (sqflite) (to be added)

## Current State
The codebase is currently a fresh Flutter template with the default counter app. The architecture described above represents the planned structure as development proceeds.

## Development Commands

### Running the App
```bash
# Run on default device
flutter run

# Run on specific device
flutter devices                    # List available devices
flutter run -d <device-id>        # Run on specific device
flutter run -d chrome             # Run in Chrome (web)
flutter run -d macos              # Run on macOS
```

### Testing
```bash
# Run all tests
flutter test

# Run a specific test file
flutter test test/widget_test.dart

# Run tests with coverage
flutter test --coverage
```

### Code Quality
```bash
# Analyze code (run static analysis)
flutter analyze

# Format code
dart format .

# Fix auto-fixable linter issues
dart fix --apply
```

### Building
```bash
# Build for Android
flutter build apk               # Debug APK
flutter build apk --release     # Release APK
flutter build appbundle         # Android App Bundle

# Build for iOS (requires macOS)
flutter build ios               # Debug build
flutter build ios --release     # Release build

# Build for macOS
flutter build macos

# Build for web
flutter build web
```

### Dependencies
```bash
# Get dependencies
flutter pub get

# Update dependencies
flutter pub upgrade

# Add a new dependency
flutter pub add <package_name>

# Add a dev dependency
flutter pub add --dev <package_name>
```

### Cleaning
```bash
# Clean build artifacts
flutter clean

# Clean and reinstall dependencies
flutter clean && flutter pub get
```

## Code Conventions
- Use const constructors wherever possible for better performance
- Prefer named parameters for widgets with 3+ parameters
- Error handling should use Result types or sealed classes (when implemented)
- Follow flutter_lints rules (configured in analysis_options.yaml)
- Use meaningful variable and function names
- Keep widgets small and focused

## Project Structure
```
lib/
  main.dart           # App entry point
test/
  widget_test.dart    # Widget tests
```

As the project develops, the structure will evolve to:
```
lib/
  features/           # Feature-based modules
    <feature>/
      data/          # Data sources, repositories
      domain/        # Business logic, models
      presentation/  # UI, widgets, controllers
  core/              # Shared utilities, constants
  main.dart          # App entry point
```
