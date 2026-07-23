# AGENTS.md - AI Coding Guide for Nativ (Clothing Store App)

## Project Overview

**Nativ** is a Flutter e-commerce application for a clothing store with Arabic support (`متجر الملابس`). It features:
- **Customer side**: Product browsing, shopping cart, checkout, order management
- **Admin side**: Product management dashboard, order processing
- **Backend**: Dual API support (Firebase + HTTP API with fallback)

Stack: Flutter 3.0+, Riverpod (state management), GoRouter (navigation), Firebase (auth/storage/Firestore), http client (API fallback)

---

## Architecture Patterns

### Clean Architecture with Dependency Injection

The codebase strictly follows **Clean Architecture** with three layers:

1. **Domain Layer** (`lib/features/*/domain/`)
   - Pure Dart entities, repositories (interfaces), and use cases
   - Zero external dependencies (no Firebase, no HTTP)
   - Example: `lib/features/products/domain/entities/product.dart` — immutable, Equatable-based

2. **Data Layer** (`lib/features/*/data/`)
   - Repository implementations with `Either<Failure, T>` error handling (from `dartz` package)
   - Multiple data sources (Firebase and HTTP) swappable via providers
   - Models extend domain entities and add serialization (`fromJson/toJson`, `fromFirestore/toFirestore`)
   - Example: `lib/features/products/data/repositories/product_repository_impl.dart` handles Either-chaining

3. **Presentation Layer** (`lib/features/*/presentation/`)
   - Screens and widgets
   - No business logic — always delegate to Riverpod providers or use cases
   - Uses `ConsumerWidget` or `ConsumerStatefulWidget` for reactive state via `ref.watch()`

**Key Entry Point**: `lib/core/di/providers.dart` — **all** dependency injection here, not scattered across features

### Riverpod for State Management & DI

**All providers defined in ONE file**: `lib/core/di/providers.dart`

Provider patterns used:
- `Provider<T>` — immutable singletons (services, repositories, use cases)
- `StateNotifierProvider<T, S>` — mutable state (cart: `CartNotifier`)
- `StreamProvider<T>` — async streams (Firestore real-time listeners)

**When making changes:**
- Need a new service? Add `final myServiceProvider = Provider(...)` in `providers.dart`
- Need feature state? Create `StateNotifier<T>` in feature and expose via `StateNotifierProvider`
- Screens access providers via `ref.watch(someProvider)`

### Dual Data Source Strategy

`lib/features/products/data/datasources/`:
- `IProductRemoteDataSource` — abstract interface
- `FirebaseProductDataSource` — reads from Firestore
- `HttpProductDataSource` — reads from HTTP API (default in `providers.dart`)

**API fallback**: Change `apiBaseUrlProvider` value to switch backends:
```dart
// In providers.dart: default targets Android emulator at http://10.0.2.2:3000
final apiBaseUrlProvider = Provider<String>((_) =>
    const String.fromEnvironment('API_BASE_URL', defaultValue: 'http://10.0.2.2:3000'));
```

### Error Handling with `Either`

All repository methods return `Either<Failure, T>`:
```dart
Either<Failure, List<Product>> getProducts();
```

Failures defined in `lib/core/error/failures.dart`:
- `ServerFailure` — HTTP 5xx
- `NotFoundFailure` — 404
- `AuthFailure` — auth-related
- `CacheFailure` — local storage

**Pattern**: Always check `.fold(onFailure, onSuccess)` in use cases, never throw exceptions

---

## Developer Workflows & Build Commands

### Initial Setup

```powershell
# Install dependencies
flutter pub get

# (Optional) Regenerate code if adding @riverpod or @freezed
flutter pub run build_runner build --delete-conflicting-outputs

# Run on connected device/emulator
flutter run
```

### Firebase Configuration

The app **requires** Firebase setup (even in dev):

1. **First time only**: `flutterfire configure`
   - Generates `lib/firebase_options.dart` (DO NOT edit manually)
   - Adds platform-specific configs (Android, iOS, Web)

2. **Platform files**:
   - `android/app/google-services.json` — from Firebase Console Project Settings
   - `ios/Runner/GoogleService-Info.plist` — (if building iOS)

3. **Anonymous auth fallback** in `main.dart`:
   - App signs in anonymously on startup if no user logged in
   - Allows testing without explicit auth (catches auth errors gracefully)

### Code Generation

This project uses **Riverpod code generation** in dependencies but currently does **NOT** use `@riverpod` annotations. If adding them:

```powershell
# Generate code after adding @riverpod or @freezed annotations
flutter pub run build_runner build --delete-conflicting-outputs

# Watch mode during development
flutter pub run build_runner watch
```

### Testing & Analysis

```powershell
# Analyze code for lint issues
flutter analyze

# Run unit tests
flutter test

# Build APK (Android)
flutter build apk --release

# Build IPA (iOS)
flutter build ios --release
```

---

## Project-Specific Patterns & Conventions

### 1. Route Names Centralization

All routes defined as **constants** in `lib/core/router/app_router.dart`:
```dart
class RouteNames {
  static const home = '/';
  static const productDetail = '/product/:id';
  static const cart = '/cart';
  static const adminDashboard = '/admin/dashboard';
}

// Navigate: context.go(RouteNames.home);
```

**Route protection** via `GoRouter.redirect`:
- Admin routes (`/admin/*`) require `adminAuthProvider` check
- Redirects unauthenticated users to login
- Redirects already-logged-in users away from login screen

### 2. Theming & Localization

**Theme**: `lib/core/theme/app_theme.dart`
- `AppTheme.lightTheme` — main theme (no dark mode yet)
- Applied in `main.dart` with **Cairo font** for Arabic text:
  ```dart
  theme: AppTheme.lightTheme.copyWith(
    textTheme: GoogleFonts.cairoTextTheme(AppTheme.lightTheme.textTheme),
  )
  ```

**Language**: App is **bilingual-ready** but currently Arabic-only UI strings

### 3. Firebase Service Wrapper

`lib/core/firebase/firebase_service.dart` — singleton wrapper:
```dart
final firebaseService = FirebaseService();

// Auth
await firebaseService.signUp(email, password);
await firebaseService.currentUser;

// Firestore
firebaseService.firestore.collection('products').get();

// Storage
final ref = firebaseService.storageRef('products/image.jpg');
await ref.putFile(File(path));
```

**Why wrapper?**: Centralized error handling, easier testing via mock, single place to adjust Firebase config

### 4. Use Case Callable Pattern

Use cases are **single-method** classes implementing `call()`:
```dart
class GetProductsUseCase {
  const GetProductsUseCase(this.repository);
  final IProductRepository repository;
  
  Future<Either<Failure, List<Product>>> call() => repository.getProducts();
}

// Usage in screens: await ref.watch(getProductsUseCaseProvider)()
```

### 5. Admin vs. Customer Authentication

- **Customer**: Anonymous auth (see `main.dart`)
- **Admin**: Email/password via `FirebaseAuth` in `adminAuthProvider`

Check admin status in routes via `adminAuthProvider`:
```dart
final authState = ref.watch(adminAuthProvider);
final isLoggedIn = authState.valueOrNull != null;
```

### 6. Features Directory Structure

Each feature follows strict structure (if you add features):
```
lib/features/example/
├── data/
│   ├── datasources/         (interfaces + implementations)
│   ├── models/              (entity extensions with serialization)
│   └── repositories/        (implements domain interfaces)
├── domain/
│   ├── entities/            (pure Dart, Equatable)
│   ├── repositories/        (interfaces only)
│   └── usecases/            (single-method, callable)
└── presentation/
    ├── screens/             (full-page widgets)
    └── widgets/             (reusable UI components)
```

### 7. Shopping Cart State Management

`lib/core/di/providers.dart` → `CartNotifier` (StateNotifier):
```dart
final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>(
  (ref) => CartNotifier(),
);

// In widgets:
ref.watch(cartProvider);           // watch for changes
ref.read(cartProvider.notifier);   // mutate cart
```

**Important**: Always use immutable updates (`.copyWith()`, List/Map spreads)

### 8. Data Models & Serialization Strategy

Models handle **dual serialization**:
```dart
class ProductModel extends Product {
  // From HTTP JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) { ... }
  Map<String, dynamic> toJson() { ... }
  
  // From Firestore
  factory ProductModel.fromFirestore(DocumentSnapshot doc) { ... }
  Map<String, dynamic> toFirestore() { ... }
}
```

Choose serialization method based on data source in repository

---

## Integration Points & External Dependencies

### Firebase Integration

- **Auth**: Email/password only (admin login)
- **Firestore**: Products, Orders collections
- **Storage**: Product images
- **Rules**: See `FIREBASE_SETUP.md` for security rules

When modifying Firestore schema, update corresponding models and repositories

### HTTP API Integration

- **Base URL**: `http://10.0.2.2:3000` (Android emulator default)
- **Override**: Set `API_BASE_URL` environment variable at build time
- **Expected endpoints**: `/products`, `/products/:id`, etc.
- **Response format**: Match `ProductModel.fromJson()` structure

### External Services

- **WhatsApp**: `lib/core/services/whatsapp_service.dart`
  - Sends order details via WhatsApp URL scheme
  - Business phone: `lib/core/constants/whatsapp_config.dart`
- **Image Picker**: `image_picker` package for admin product uploads

### Key Package Conventions

| Package | Role | Pattern |
|---------|------|---------|
| `flutter_riverpod` | DI + State | All providers in `core/di/providers.dart` |
| `go_router` | Navigation | Routes in `core/router/app_router.dart`, use `RouteNames` constants |
| `dartz` | Error handling | All repos return `Either<Failure, T>` |
| `cloud_firestore` | Firebase DB | Access via `FirebaseService` wrapper or `firestoreProvider` |
| `firebase_auth` | Auth | Access via `FirebaseService` wrapper or `firebaseAuthProvider` |
| `google_fonts` | Fonts | Cairo font applied globally in `main.dart` theme |

---

## Common Tasks & Where to Make Changes

| Task | Files to Edit |
|------|----------------|
| Add new route | `core/router/app_router.dart` (add RouteNames const + GoRoute) |
| Add new feature | Create feature folder with domain/data/presentation layers |
| Add new provider | `core/di/providers.dart` only |
| Modify Firestore schema | `data/models/*.dart` (update serialization methods) |
| Change API endpoint | `core/di/providers.dart` (apiBaseUrlProvider) |
| Adjust theme colors | `core/theme/app_theme.dart` |
| Fix Firestore rules | See `FIREBASE_SETUP.md` |
| Add admin permission check | Modify `adminAuthProvider` or route redirect logic |

---

## Critical Code Patterns to Follow

1. **Never put business logic in widgets** → use providers and use cases
2. **Never use `BuildContext` to access Riverpod** → use `WidgetRef` instead
3. **Never create providers outside `providers.dart`** → dependency graph must be centralized
4. **Never throw exceptions in repositories** → return `Either<Failure, T>` always
5. **Always use immutable entities** → extend Equatable, use `const` constructors
6. **Always handle Either results** → `.fold(onFailure, onSuccess)` in use cases
7. **Always test with Android emulator at `http://10.0.2.2:3000`** (not `localhost`)

---

## Debugging Tips

- **Hot reload works**: Most changes hot-reload, but provider/routing changes need full restart
- **Check anonymous auth**: If Firestore read fails, verify `main.dart` anonymous sign-in succeeded
- **HTTP request issues**: Check `API_BASE_URL` environment variable and network connectivity
- **Riverpod DevTools**: Add `riverpod_generator` package for better provider generation (currently not used)
- **Firebase emulator**: Available but not configured; requires `firebase emulators:start`

