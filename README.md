# Flutter Food Ordering App 🍔

Hi, I'm Islam Rafat, a Flutter developer from Cairo, Egypt. I built this app to practice a complete food ordering flow in Flutter — from signing up to placing an order.

## What the app does

The flow is simple:

**Login → Register → OTP verification → Menu → Item details → Cart → Checkout → Order success**

- Animated login, register and OTP screens
- Menu with categories (burgers, pizza, fries, drinks)
- Every item has sizes with different prices, like Small / Medium / Large
- Cart where you can change quantities, with a delivery fee added at checkout
- Checkout screen and an order success screen

## How I built it

- **Flutter & Dart** with Material 3
- I kept all colors and corner radius in one place (`lib/theme/app_theme.dart`) so the whole app looks consistent, and I made a shared widget for the auth screens (`lib/widgets/auth_scaffold.dart`) instead of repeating the same layout in every page.
- State for the cart is handled with a simple `ChangeNotifier` (`lib/models/cart_controller.dart`) — no need for a big state management package in an app this size.
- The OTP part sits behind an interface (`lib/services/otp_service.dart`). Right now it uses a mock service for development, so the code is shown in a yellow banner on the OTP screen. When I connect a real SMS provider, I only need to change one line.

## Database design

I also designed the MySQL schema for the backend in [`mysql_schema.sql`](mysql_schema.sql): users, sessions, OTP codes, categories, menu items and their sizes, addresses, orders and order items — all linked with foreign keys.

One thing I learned while designing it: the app should never connect to MySQL directly. The plan is Flutter → backend API (Laravel / Node.js / PHP) → MySQL, with the API handling password hashing, OTP sending and order totals.

## Run it

```bash
flutter pub get
flutter run
```

If the platform folders are missing, generate them first:

```bash
flutter create --platforms=android,ios .
```

## About me

I'm a mobile developer with 3+ years of professional Flutter experience, working on e-commerce, delivery, booking and live-streaming apps. You can find me on [LinkedIn](https://www.linkedin.com/in/islam-rafat-16541b257/).
