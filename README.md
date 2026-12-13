# Flutter Task Manager

A task management application built with **Flutter and Dart** that helps users organize tasks, manage priorities, set reminders, and track their progress.

## Features

- **Task Management:** Create, edit, delete, and organize tasks.
- **Task Priorities:** Assign low, medium, or high priority to tasks.
- **Favorites:** Mark important tasks as favorites.
- **Task Categories:** View all, today's, upcoming, and completed tasks.
- **Search:** Quickly find tasks using the search feature.
- **Statistics:** Track task completion and productivity.
- **Reminders:** Schedule local notifications for tasks.
- **Theme Customization:** Switch between light, dark, and system themes.
- **Local Storage:** Save tasks locally using SQLite.
- **Data Management:** Clear completed tasks or reset all app data.

## Technologies Used

- **Flutter** – Cross-platform UI development.
- **Dart** – Programming language.
- **Riverpod** – State management.
- **SQLite (sqflite)** – Local database storage.
- **SharedPreferences** – Persisting user settings.
- **flutter_local_notifications** – Local task reminders.


## Architecture

The app follows a repository-based architecture that separates the UI, state management, and data access layers.

```mermaid
flowchart TD
    A["UI Layer<br/>Pages and Widgets"]
    B["State Management<br/>Riverpod - TaskNotifier"]
    C["Repository Interface<br/>TaskRepositories"]
    D["Repository Implementation<br/>TaskDatabaseImplt"]
    E["Database Helper<br/>TaskDataBase"]
    F[("SQLite Database")]

    A -->|"User actions"| B
    B -->|"Data operations"| C
    C --> D
    D --> E
    E --> F

    F -.->|"Retrieved data"| E
    E -.-> D
    D -.-> C
    C -.-> B
    B -.->|"Updated state"| A
```

### Data Flow

1. **UI Layer:** Displays tasks and receives user interactions.
2. **State Management:** Riverpod's `TaskNotifier` manages application state and handles task operations.
3. **Repository Layer:** The `TaskRepositories` interface defines data operations, while `TaskDatabaseImplt` implements them.
4. **Database Layer:** `TaskDataBase` handles SQLite database operations and persistent task storage.

This separation makes the code easier to maintain and allows the data source implementation to be changed without directly modifying the UI.

## Technical Highlights

- **State Management:** Used Riverpod's `AsyncNotifier` to manage asynchronous task state.
- **Repository Pattern:** Separated data operations from UI logic using a repository interface and implementation.
- **Data Persistence:** Used SQLite to store tasks locally, with SharedPreferences for saving the notification preference.
- **Serialized Database Writes:** Implemented a write queue to prevent overlapping database operations.
- **Optimistic Updates:** Updated the UI immediately for certain task operations and handled failures by restoring data.
- **Local Notifications:** Integrated scheduled task reminders using `flutter_local_notifications`.
- **Theme Management:** Implemented light, dark, and system theme options.

## Getting Started

### Prerequisites

Before running the project, make sure you have installed:

- [Flutter SDK](https://docs.flutter.dev/get-started/install)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio or VS Code

### Installation

1. Clone the repository:

   ```bash
   git clone https://github.com/ale-parv/flutter-task-manager.git
   ```

2. Navigate to the project directory:

   ```bash
   cd flutter-task-manager
   ```

3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Run the application:

   ```bash
   flutter run
   ```
## Screenshots

### Home Page
![Home Page](screenshots/home_dark.png)

### Add Task
![Add Task](screenshots/add_task_light.png)

### Statistics
![Statistics](screenshots/stats_dark.png)

### Settings
![Settings](screenshots/settings_light.png)

### Task Details
![Task Details](screenshots/task_detail_dark.png)

### About App
![About App](screenshots/about_dark.png)