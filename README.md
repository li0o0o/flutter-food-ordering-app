# Flutter Food Ordering App

A Flutter food ordering app with an animated auth flow and a complete ordering journey.

**Flow:** Login → Register → OTP verification → Menu → Item details (sizes) → Cart → Checkout → Order success

## Features
- Animated login / register / OTP screens with a unified theme (`lib/theme/app_theme.dart`)
- Shared auth shell widget so all auth screens look consistent
- Menu with categories, item sizes and prices (`lib/models/menu_item.dart`)
- Cart with quantity controls and delivery fee
- Checkout and order success screens
- Mock OTP service for development (`lib/services/otp_service.dart`) — swap in a backend provider for production
- MySQL schema for the backend in `mysql_schema.sql` (users, sessions, OTP codes, categories, menu items/sizes, addresses, orders, order items)

## Run
```bash
flutter pub get
flutter run
```
Note: platform folders (android/ios) are generated with `flutter create --platforms=android,ios .` if needed.
The OTP code in test mode is shown in a yellow banner on the OTP screen.

## Backend note
Flutter should not connect to MySQL directly. Put a backend API (Laravel / Node.js / PHP) between the app and the database: Flutter → API (HTTPS + token) → MySQL.
