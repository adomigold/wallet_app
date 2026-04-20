# Digital Wallet - Flutter App

A clean, minimal Flutter mobile app for the Digital Wallet backend.

## Features

| Screen | What it does |
|--------|-------------|
| **Login** | Sign in with email + password, JWT stored securely |
| **Register** | Create a new account with full validation |
| **Home / Dashboard** | Wallet balance card, quick action buttons, recent transactions |
| **Send Money** | Transfer funds to another user by their User ID |
| **Top-Up Request** | Submit a top-up request to admin + view request history with status |
| **Transaction History** | Full paginated list of all transactions (sent/received/topup) |
| **Profile** | User info, wallet ID, copy User ID to share, sign out |

## Getting Started

### Prerequisites

- Flutter SDK 3.x
- Android Studio / VS Code with Flutter extension
- The backend running (see backend README)

### Run

```bash
cd wallet_app
flutter pub get
flutter run
```

### Backend URL

Edit `lib/utils/theme.dart`:

```dart
// Android emulator → 10.0.2.2 maps to your machine's localhost
const String kBaseUrl = 'http://10.0.2.2:3000/api/v1';

// iOS simulator
const String kBaseUrl = 'http://localhost:3000/api/v1';

// Real device on same WiFi (replace with your machine's local IP)
const String kBaseUrl = 'http://192.168.1.x:3000/api/v1';
```

### Demo Credentials

| Role | Email | Password |
|------|-------|----------|
| User | alice@example.com | User@12345 |
| User | bob@example.com | User@12345 |

## Project Structure

```
lib/
├── main.dart                      # Entry point, auto-login check
├── utils/
│   └── theme.dart                 # Colors, ThemeData, base URL
├── models/
│   └── models.dart                # User, Wallet, Transaction, TopupRequest
├── services/
│   └── api_service.dart           # HTTP client, token management
├── widgets/
│   └── widgets.dart               # Reusable UI components
└── screens/
    ├── login_screen.dart
    ├── register_screen.dart
    ├── home_screen.dart            # Dashboard with balance + actions
    ├── send_screen.dart            # P2P transfer
    ├── topup_request_screen.dart   # Submit + track top-up requests
    ├── transactions_screen.dart    # Full transaction history
    └── profile_screen.dart        # User info + logout
```
