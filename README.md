# Kiraya Central 🏡

Kiraya Central is a modern, production-grade real estate rental and property listing application built with **Flutter**. It provides seamless property discovery, verified rentals, direct owner communication, and a comprehensive property management and listing wizard.

---

## 🏗️ Architecture & Project Structure

The project follows a **Feature-First / Clean Architecture** modular pattern, separating business logic, presentation, and core utilities for maintainability and scalability.

```text
lib/
├── app/                  # App setup, GoRouter configuration, theme tokens, & shell navigation
├── core/                 # Constants (AppStrings, AppAssets), errors, network, utilities, & storage
├── features/             # Feature modules (Authentication, Favorites, Home, Onboarding, Profile, Property Details, Property Listing, Search, Services, Splash)
│   └── <feature>/
│       ├── data/         # Datasources, models, repositories
│       ├── domain/       # Entities, usecases, repository contracts
│       └── presentation/ # Controllers (GetX), screens, widgets, providers
├── shared/               # Reusable shared models, widgets (AppButton, AppTextField, ListingCards, etc.)
└── main.dart             # App entry point
```

---

## 🚀 Tech Stack & Libraries

- **Framework**: Flutter (Dart SDK `^3.14.0`)
- **State Management**: GetX (`get`) & Flutter Riverpod (`flutter_riverpod`)
- **Routing & Navigation**: GoRouter (`go_router`)
- **Theming & Typography**: Custom design system (`AppColors`, `AppTextStyles`, Material 3)
- **Centralized Strings**: Fully localized / extracted constants via `AppStrings`
- **Branding & Assets**: `flutter_launcher_icons` & `flutter_native_splash` (centered padded logo with pure white background `#FFFFFF`)

---

## ✨ Key Features

1. **Onboarding & Authentication**:
   - Immersive onboarding walkthroughs.
   - Email & password sign-in. The session is kept in the phone's secure storage.
   - Google Sign-in & Account Creation wizard with role selection (Tenant/Buyer vs. Owner) and form validation.
2. **Home Dashboard**:
   - Rent/Buy segmented mode toggle with unclipped finishing borders.
   - City selector.
   - Category filters & featured property carousels.
3. **Property Discovery & Search**:
   - Interactive search bar, recent search suggestions, and popular locality chips.
   - Advanced filters (price range, BHK, furnishing, bathrooms) via bottom sheet.
   - Map view & detailed search results list.
4. **Property Details & Visit Scheduling**:
   - Image gallery slider with photo counter.
   - Comprehensive overview (price, BHK, baths, carpet area, furnishing, year built, amenities).
   - Direct owner contact actions (Call, WhatsApp) & interactive visit scheduling modal.
5. **Property Listing Wizard**:
   - 6-step publishing flow (Property type, Location, Price & size, Details & amenities, Photos, Review & publish).
   - Photos and videos, draft saving and submission confirmation, with Razorpay payment when a listing has a fee.
   - The same form edits a published listing.
6. **Profile & Services**:
   - Guest & User profile management, saved properties (favorites), own listings and visit requests.
   - Properties managed by Kiraya Central: visit photos and videos, reports and documents.
   - Rent estimate (one a day).
   - Home services (Property management, tenant finding & verification, rental agreements, rent collection, NRI services).

---

## 🛠️ Getting Started

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) installed (`flutter --version` >= 3.14.0)
- Dart SDK
- Android Studio / VS Code with Flutter extensions

### Installation & Setup

1. **Clone the repository**:
   ```bash
   git clone https://github.com/chinmaireddy-work/kiraya_central.git
   cd kiraya_central
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Run tests**:
   ```bash
   flutter test
   ```

4. **Run the application**:
   ```bash
   flutter run
   ```

---

## 🎨 Branding & Splash Screen Configuration

- **App Launcher Icons**: Configured via `flutter_launcher_icons` using a centered, padded logo on a solid white background (`#FFFFFF`).
- **Native Splash Screen**: Configured via `flutter_native_splash` for smooth launch transitions across Android (including Android 12+) and iOS.

To regenerate icons and splash screens after asset updates:
```bash
flutter pub run flutter_launcher_icons
flutter pub run flutter_native_splash:create
```

---

## 🧪 Testing

The test suite includes comprehensive unit tests, state management tests, and layout overflow/widget verification tests:
```bash
flutter test
```

---

## 📄 License

Private and confidential. © Kiraya Central.
