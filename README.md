# go_auth_flow

A Flutter application demonstrating a complete authentication flow using **Supabase**, **BLoC**, and **GoRouter**.

## Features

- **Sign Up** – Register a new account with name, email, and password
- **Sign In** – Authenticate with email and password
- **Sign Out** – Securely end the current session
- **Auth-aware routing** – Automatic redirects based on authentication state using GoRouter
- **Form validation** – Real-time input validation powered by Formz

## Tech Stack

| Area | Package |
|---|---|
| State management | `flutter_bloc` + `freezed` |
| Navigation | `go_router` + `go_router_builder` |
| Backend / Auth | `supabase_flutter` |
| Form validation | `formz` |
| Code generation | `build_runner`, `freezed`, `json_serializable` |

## Project Structure

```
lib/
├── main.dart               # Entry point; initialises Supabase
├── app/
│   ├── bloc/               # AuthBloc – global auth state
│   ├── router/             # GoRouter definition with auth redirect logic
│   └── view/               # Root App widget
├── home/                   # Home screen (authenticated users)
├── sign_in/                # Sign-in screen + SignInBloc
├── sign_up/                # Sign-up screen + SignUpBloc
└── input_form/             # Shared Formz input models (Email, Password, Name)
```

## Getting Started

### Prerequisites

- Flutter SDK `^3.10.0`
- A [Supabase](https://supabase.com) project with **Email/Password** auth enabled

### 1. Clone the repository

```bash
git clone https://github.com/your-username/go_auth_flow.git
cd go_auth_flow
```

### 2. Install dependencies

```bash
flutter pub get
```

### 3. Configure Supabase credentials

Pass your Supabase URL and anon key as Dart compile-time constants using `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://your-project.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=your-anon-key
```

Alternatively, create a `.env` file and integrate it with your preferred env loading strategy, or hard-code the values in `main.dart` during local development (do **not** commit secrets).

### 4. Run code generation (if needed)

If you modify any `freezed` models, router definitions, or JSON serializable classes, regenerate the code with:

```bash
dart run build_runner build --delete-conflicting-outputs
```

### 5. Run the app

```bash
flutter run --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
```

## Authentication Flow

```
App start
   │
   ▼
AuthBloc subscribes to Supabase auth state changes
   │
   ├─ Unauthenticated ──► Sign In page
   │                           │
   │                      Sign Up page
   │                           │
   └─ Authenticated ◄──────────┘
               │
               ▼
          Home page
               │
          Sign Out
               │
               ▼
        Unauthenticated
```

GoRouter automatically redirects users based on the current `AuthState`:
- Unauthenticated users visiting any protected route are sent to `/sign-in`.
- Authenticated users visiting `/sign-in` or `/sign-up` are redirected to `/`.

## Running Tests

```bash
flutter test
```

## License

This project is for learning purposes. See [LICENSE](LICENSE) for details.
