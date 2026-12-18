# Damdi Tatti — Food Ordering App

Damdi Tatti is a Flutter-based food ordering application designed to provide users with a convenient way to browse meals, manage a shopping cart, place orders, and view their order history.

## Features

- User registration and authentication
- Browse food products by categories
- Product details with images and descriptions
- Search and product discovery
- Add and remove products from the shopping cart
- Manage product quantities
- Checkout and order placement
- Order history
- Light and dark themes
- Persistent cart and theme preferences
- Cloud database integration

## Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application development |
| Dart | Programming language |
| Provider | State management |
| Supabase | Backend, database and authentication |
| PostgreSQL | Database |
| SharedPreferences | Local data persistence |

## Project Structure

```text
lib/
├── models/
│   └── product.dart
├── providers/
│   ├── cart_provider.dart
│   └── theme_provider.dart
├── screens/
│   ├── auth_screen.dart
│   ├── home_screen.dart
│   ├── product_detail_screen.dart
│   ├── cart_screen.dart
│   ├── checkout_screen.dart
│   ├── profile_screen.dart
│   └── order_history_screen.dart
├── services/
│   ├── product_service.dart
│   └── order_service.dart
└── main.dart
