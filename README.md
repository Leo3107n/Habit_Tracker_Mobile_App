# 🌿 Habit Tracker Pro

A production-ready, offline-first mobile application built with Flutter that helps users build better routines, track daily progress, and analyze long-term habits. 

The project strictly adheres to **Clean Architecture** principles and implements robust state management using **Riverpod**, dependency injection with **GetIt**, and local database storage with **SQLite**.

---

## 🚀 Key Features

- **Habit Management**: Create, edit, and delete habits with customizable titles, descriptions, categories, colors, icons, and frequencies (Daily, Weekly, Monthly, Custom).
- **Interactive Checklists**: Easily toggle habit completion for any date.
- **Calendar & Heatmap**: Visualize daily completions over the month with an interactive calendar heatmap. Click any day to view completed habits inside a dynamic bottom sheet.
- **Rich Analytics Dashboard**: Track total completions, current streaks, all-time best streaks, and overall completion rates. Includes weekly and monthly charts built using `fl_chart`.
- **User Settings & Customization**:
  - **Dynamic Theme Mode**: Smooth switching between Light Mode, Dark Mode, and System Default.
  - **Daily Reminders**: Enable daily notification reminders with a custom time picker.
  - **Completed Habits Visibility**: Toggle whether completed habits remain visible in the list.
  - **Haptic Feedback**: Haptic vibrations on habit completions for an engaging user experience.
- **Offline-First & Local-First**: Fast loading times with instant persistence in a local SQLite database.

---

## 🏛️ Clean Architecture

The codebase is structured into four distinct layers (Core, Domain, Data, Presentation) to maintain separation of concerns, maximize testability, and facilitate future scaling (such as adding Firebase Cloud Sync).

```mermaid
graph TD
    UI[Presentation / Widgets] --> Providers[Presentation / Providers]
    Providers --> UseCases[Domain / Use Cases]
    UseCases --> RepositoriesInterface[Domain / Repositories Interfaces]
    RepositoriesImpl[Data / Repositories Implementation] -. Implements .-> RepositoriesInterface
    RepositoriesImpl --> DataSources[Data / Data Sources]
    DataSources --> SQLite[(SQLite DB / SharedPrefs)]
```

### Directory Layout

```text
lib/
├── app.dart                   # MaterialApp.router configuration
├── main.dart                  # Application entry point, DB & DI initialization
├── core/                      # Shared code, utilities, themes, and configuration
│   ├── constants/             # Constants for styles, paths, assets, and strings
│   ├── di/                    # Dependency injection (GetIt container registration)
│   ├── enums/                 # Domain-wide enums (e.g., HabitFrequency)
│   ├── errors/                # Error handling classes (e.g., Failure)
│   ├── extensions/            # Extension methods (e.g., Date formatting helpers)
│   ├── router/                # GoRouter navigation configuration
│   └── theme/                 # Dark/Light theme specifications and dimensions
├── domain/                    # Enterprise & Application business rules (pure Dart)
│   ├── entities/              # Business models (e.g., Habit, Completion)
│   ├── repositories/          # Abstract repository contracts
│   └── usecases/              # Individual business logic interactors (e.g., ToggleCompletion)
├── data/                      # Data adapters and implementations
│   ├── datasources/           # Local databases (SQLite & Shared Preferences wrapper)
│   ├── models/                # Data models extending Domain entities with JSON/DB parsing
│   └── repositories/          # Concrete implementations of Domain repositories
├── presentation/              # UI Components, templates, and state managers
│   ├── pages/                 # Full screens (Home, Analytics, Calendar, Settings, Auth, Splash)
│   ├── providers/             # Riverpod providers managing UI state
│   └── widgets/               # Reusable UI widgets (cards, buttons, custom heatmaps)
└── services/                  # Native platform integrations (e.g., NotificationService)
```

---

## ⚙️ Technologies & Libraries

- **Framework**: [Flutter SDK](https://flutter.dev) (Dart `>=3.0.0 <4.0.0`)
- **State Management**: [Flutter Riverpod](https://pub.dev/packages/flutter_riverpod) for reactive UI state.
- **Routing**: [Go Router](https://pub.dev/packages/go_router) for declarative routing and shell navigation.
- **Database**: [sqflite](https://pub.dev/packages/sqflite) with [path](https://pub.dev/packages/path) for SQLite integration.
- **Dependency Injection**: [GetIt](https://pub.dev/packages/get_it) for decoupled dependency lookup.
- **Charts**: [fl_chart](https://pub.dev/packages/fl_chart) for weekly and monthly analytics graphs.
- **Utilities**:
  - [google_fonts](https://pub.dev/packages/google_fonts) for premium typography.
  - [flutter_svg](https://pub.dev/packages/flutter_svg) & [lottie](https://pub.dev/packages/lottie) for rich vector and animation assets.
  - [uuid](https://pub.dev/packages/uuid) for unique identifier generation.
  - [fpdart](https://pub.dev/packages/fpdart) for functional error handling (`Either<Failure, Success>`).
  - [equatable](https://pub.dev/packages/equatable) for value-based object equality comparison.

---

## 🗄️ SQLite Database Schema

The local database (`habit_tracker.db`) version `1` consists of two main tables with a cascade-on-delete constraint and targeted queries optimizations.

### 1. `habits` Table
Stores basic metadata for the habits.

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Unique habit UUID |
| `title` | `TEXT` | `NOT NULL` | The habit name |
| `description` | `TEXT` | `NOT NULL DEFAULT ''` | Detailed notes |
| `category_id` | `TEXT` | `NOT NULL` | Category group identifier |
| `color_hex` | `TEXT` | `NOT NULL` | Display theme color |
| `icon_name` | `TEXT` | `NOT NULL` | Icon identifier |
| `frequency_index`| `INTEGER`| `NOT NULL DEFAULT 0` | Index of frequency enum |
| `created_at_ms` | `INTEGER`| `NOT NULL` | Timestamp of creation |
| `is_archived` | `INTEGER`| `NOT NULL DEFAULT 0` | Flag (0 = active, 1 = archived) |

### 2. `completions` Table
Tracks when a habit was marked completed.

| Column | Type | Constraints | Description |
| :--- | :--- | :--- | :--- |
| `id` | `TEXT` | `PRIMARY KEY` | Unique completion UUID |
| `habit_id` | `TEXT` | `NOT NULL`, `FOREIGN KEY` | Reference to parent habit (`ON DELETE CASCADE`) |
| `completed_at_ms`| `INTEGER`| `NOT NULL` | Day/Time when completed |
| `note` | `TEXT` | `NULL` | Optional log comment |

*Note: Database performance is optimized using indexing on `habit_id` (`idx_completions_habit_id`) and `completed_at_ms` (`idx_completions_date`) columns for rapid range queries.*

---

## ⚡ State Management Flow

UI screens interact only with **Riverpod Providers**, which coordinate domain use cases. The use cases then fetch data through repository abstractions.

1. **State Provider**: The UI registers to watch a provider, e.g. `habitListProvider` in [home_page.dart](file:///c:/Users/perao/StudioProjects/habit_tracker_pro/lib/presentation/pages/home/home_page.dart).
2. **Notifier Action**: When the user performs an action (e.g. toggles completion), they call the notifier (`ref.read(completionsForDateProvider.notifier).toggle(...)`).
3. **Domain Invocation**: The notifier invokes a specific use case registered in the dependency injection container, such as `ToggleCompletionUseCase`.
4. **Data Sync**: The use case coordinates with repository layers (e.g. `CompletionRepository`) which triggers SQLite operations, returns functional `Either` outcomes, and updates the local state to trigger UI rebuilds.

---

## 🔧 Future Features & Cloud Sync Setup

The app is built with architecture preparing for Firebase integrations:
- **Authentication**: Stubbed and ready to switch from local dummy auth provider to `firebase_auth` authentication.
- **Remote Data Syncing**: The `HabitRepository` is designed to support a `RemoteDataSource` overlay, letting users sync local SQLite records with `cloud_firestore` once a network connection is established.
- **Push Reminders**: The `NotificationService` can be updated with `flutter_local_notifications` for local scheduling, or Firebase Cloud Messaging (FCM) for push notifications.

---

## 🏁 Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (version `>= 3.0.0`)
- Android Studio / VS Code / Xcode
- A running Android emulator, iOS simulator, or connected physical device

### Installation & Run

1. Clone the repository:
   ```bash
   git clone <repository_url>
   cd habit_tracker_pro
   ```
2. Install dependencies:
   ```bash
   flutter pub get
   ```
3. Run the static analyzer:
   ```bash
   flutter analyze
   ```
4. Run unit and widget tests:
   ```bash
   flutter test
   ```
5. Launch the application:
   ```bash
   flutter run
   ```

---

## 📸 Screenshots

*Check out the [Screenshots/](file:///c:/Users/perao/StudioProjects/habit_tracker_pro/Screenshots) directory for a visual tour of the user interface.*
