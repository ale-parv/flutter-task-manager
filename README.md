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

The project follows a repository-based architecture:

- **UI Layer:** Screens and reusable widgets.
- **State Management:** Riverpod providers and notifiers manage application state.
- **Repository Layer:** Handles communication between the application and data sources.
- **Database Layer:** SQLite handles persistent task storage.

This structure helps separate UI, business logic, and data management.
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