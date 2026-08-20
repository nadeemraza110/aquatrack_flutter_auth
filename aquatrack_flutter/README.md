# AquaTrack — Auth Module (Flutter)

This is the **authentication-only** slice of the AquaTrack app: Splash →
Login / Sign Up (Customer or Plant Owner) → a placeholder Home screen once
logged in. Everything past login is intentionally left as a stub — build
out the rest of the screens on top of `HomePlaceholderScreen` once ready.

## What's wired up

- **JWT access + refresh token** flow against your Spring Boot backend
  (`/api/auth/login`, `/api/auth/register/customer`,
  `/api/auth/register/plant-owner`, `/api/auth/refresh`)
- Tokens stored in `flutter_secure_storage` (Keystore/Keychain), never in
  plain SharedPreferences
- A `Dio` interceptor that:
  - attaches `Authorization: Bearer <token>` to every request except
    `/auth/**`
  - on a `401`, calls `/api/auth/refresh` once, retries the original
    request, and only logs the user out if the refresh itself fails
  - de-dupes concurrent refresh calls so simultaneous 401s don't fire
    multiple refresh requests
- Splash screen silently tries to restore a session on app start using the
  stored refresh token
- Form validation matching the backend's `@Size`/`@Email` constraints
  (username 5–20 chars, password 8–20 chars, phone 11 digits)

## 1. Configure the backend URL

Edit `lib/core/config/api_config.dart`:

```dart
static const String baseUrl = 'http://10.0.2.2:8080/api';
```

- Android emulator → keep `10.0.2.2` (maps to your machine's `localhost`)
- iOS simulator → use `http://127.0.0.1:8080/api` or `localhost`
- Physical device → use your machine's LAN IP, e.g.
  `http://192.168.100.5:8080/api` (matches the CORS origin already in your
  `SecurityConfig`)

## 2. Install dependencies

```bash
flutter pub get
```

## 3. Run

```bash
flutter run
```

## Project structure

```
lib/
  core/
    config/api_config.dart        base URL + endpoint paths
    network/dio_client.dart       Dio + auth header + refresh interceptor
    storage/secure_storage.dart   token & session persistence
    theme/app_theme.dart          brand colors, shared widget theming
  features/
    auth/
      models/auth_models.dart     request/response DTOs, UserRole enum
      data/auth_api_service.dart  raw HTTP calls
      data/auth_repository.dart   API calls + session persistence
      providers/auth_provider.dart  app-wide auth state (ChangeNotifier)
      screens/
        splash_screen.dart
        login_screen.dart
        signup_screen.dart        role toggle: Customer / Plant Owner
    home/
      screens/home_placeholder_screen.dart   stub post-login screen
  app.dart                        MaterialApp + provider wiring
  main.dart
```

## Next steps

- Swap `HomePlaceholderScreen` for real role-based navigation (Customer /
  Plant Owner / Admin each land somewhere different per the mockups)
- Add a `UserRole`-based router once those screens exist
- Consider adding biometric re-auth if the app needs it later
