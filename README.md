# VoiceSpend - AI-Powered Family Finance Assistant

A production-ready Flutter Android application that revolutionizes family expense tracking through voice-first interaction, natural language processing, and intelligent analytics.

## 🎯 Features

### Core Functionality
- **Voice-First Expense Recording** - Record expenses naturally using your voice with real-time transcription
- **Smart NLP Parser** - Automatically extracts amount, category, currency, date, and merchant from speech
- **Multi-Language Support** - Full English and Arabic support with RTL layout support
- **Offline-First** - Complete functionality without internet connection using Hive
- **Dark Mode** - Beautiful dark and light themes with Material 3 design

### Dashboard & Analytics
- **Summary Cards** - Today, Weekly, and Monthly spending totals
- **Category Breakdown** - Interactive pie charts showing spending by category
- **Spending Trends** - Visual charts tracking daily and weekly trends
- **Recent Transactions** - Quick access to latest expenses with editable details

### Expense Management
- **Searchable Expense List** - Full-text search across all expenses
- **Filter & Sort** - By category, date, amount, and merchant
- **Edit & Delete** - Modify or remove expenses with ease
- **Swipe Actions** - Quick delete with swipe gesture
- **Confirmation Dialog** - Review and edit parsed expenses before saving

### Family Features
- **Multi-Member Support** - Track expenses for Father, Mother, and Children
- **Family Profiles** - Manage family member accounts and budgets
- **Spending Overview** - See combined family spending and individual contributions
- **Budget Tracking** - Set and monitor category and per-member budgets

### Settings & Configuration
- **Theme Customization** - Light, Dark, and System themes
- **Language Selection** - Switch between English and Arabic
- **Currency Management** - Choose from USD, EUR, SAR, YER, AED
- **Notification Settings** - Control spending alerts and reminders
- **App Security** - PIN and fingerprint authentication

### Export & Backup
- **CSV Export** - Export data for spreadsheet analysis
- **PDF Reports** - Generate beautiful spending reports
- **JSON Backup** - Full data backup and restore capability
- **Cloud Sync Ready** - Architecture prepared for Firebase integration

## 🏗️ Architecture

The app follows **Clean Architecture** principles with clear separation of concerns:

```
lib/
├── core/                    # Core utilities and services
│   ├── constants/          # App-wide constants
│   ├── di/                 # Dependency injection setup
│   ├── errors/             # Error handling and failures
│   ├── navigation/         # Routing configuration
│   ├── services/           # Core services (voice, parser, crypto)
│   │   └── parser/        # NLP parsing engines
│   ├── theme/              # Theme and styling
│   └── utils/              # Utility functions
│
├── data/                    # Data layer
│   ├── datasources/        # Local data sources
│   ├── local/              # Hive database configuration
│   ├── models/             # Data models with Hive adapters
│   └── repositories/       # Repository implementations
│
├── domain/                  # Business logic layer
│   ├── entities/           # Core business entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Use cases for business logic
│
├── features/               # Feature modules
│   ├── voice_input/        # Voice recording and parsing
│   ├── dashboard/          # Home dashboard
│   ├── expenses/           # Expense list and details
│   ├── analytics/          # Analytics and charts
│   ├── family/             # Family management
│   ├── settings/           # App settings
│   └── splash/             # Splash screen
│
├── shared/                 # Shared across app
│   ├── providers/          # Global providers
│   └── widgets/            # Reusable widgets
│
└── main.dart               # App entry point
```

## 🚀 Getting Started

### Prerequisites
- Flutter 3.0+ (Latest stable)
- Android SDK 21+ (minimum target)
- Dart 3.0+

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd voicespend-app
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Generate code** (for Hive, Freezed, etc.)
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

4. **Generate localizations**
```bash
flutter gen-l10n
```

5. **Run the app**
```bash
flutter run
```

### Build Release APK

```bash
flutter build apk --release
```

### Build App Bundle

```bash
flutter build appbundle --release
```

## 📱 Usage

### Recording an Expense

1. **Tap the microphone button** in Dashboard or use the FAB
2. **Speak naturally**: "I spent 50 dollars on groceries today"
3. **Review the parsed data** - Edit if needed using the Edit button
4. **Tap "Save Expense"** - Saved instantly to local database

### Supported Voice Commands

**English Examples:**
- "I spent 20 dollars on fuel"
- "Paid 15 for coffee at Starbucks yesterday"
- "Bought groceries for 100 today"
- "Medical expense, 500 dollars, last week"

**Arabic Examples:**
- "دفعت ٥٠٠ ريال للمواصلات"
- "اشتريت محلات بـ ٢٠ دولار"
- "تكلفة طبية ألف ريال أمس"

### Navigating the App

- **Dashboard** - Overview of spending and recent transactions
- **Expenses** - Full list with search and filtering
- **Analytics** - Detailed trends and category breakdown
- **Family** - Manage family members and budgets
- **Settings** - Customize app behavior

## 🔧 Key Technologies

### State Management
- **Riverpod** - Reactive state management with providers

### Database
- **Hive** - Lightning-fast local database for offline-first capability

### Voice Processing
- **speech_to_text** - Real-time speech recognition
- **Custom NLP Parser** - Intelligent expense extraction with confidence scoring

### UI/UX
- **Flutter Material Design 3** - Modern Material You design
- **flutter_animate** - Smooth animations and transitions
- **fl_chart** - Beautiful charts and graphs

### Navigation
- **go_router** - Type-safe routing with deep linking support

### Localization
- **intl** - Multi-language support and date formatting
- **Automatic RTL** - Right-to-left support for Arabic

### Security
- **flutter_secure_storage** - Encrypted preference storage
- **local_auth** - Biometric and PIN authentication
- **encrypt** - Data encryption at rest

### Export
- **pdf** - PDF report generation
- **csv** - CSV export functionality
- **share_plus** - Share exports via messaging apps

## 🧠 NLP Parser Details

The expense parser intelligently extracts:

- **Amount** - Supports numeric, spoken words ("twenty", "العشرين"), decimals
- **Currency** - Auto-detects from keywords, symbols, or locale
- **Category** - Maps keywords to expense categories with confidence scoring
- **Date** - Parses relative dates (today, yesterday, last week, etc.)
- **Merchant** - Extracts store/vendor names from transcription
- **Description** - Cleans and normalizes the description

### Supported Categories
- Food
- Groceries
- Transportation
- Fuel
- Medical
- Utilities
- Shopping
- Entertainment
- Education
- Family
- Other

### Currency Support
- USD (Dollars)
- EUR (Euros)
- SAR (Saudi Riyal)
- YER (Yemeni Riyal)
- AED (Emirati Dirham)

## 📊 Database Schema

### Expense
```dart
{
  id: String (UUID),
  amount: double,
  currency: String,
  categoryId: String,
  description: String,
  expenseDate: DateTime,
  createdAt: DateTime,
  merchantName: String?,
  voiceTranscript: String?,
  familyMemberId: String?,
  isSynced: bool,
  tags: List<String>?,
}
```

### Category
```dart
{
  id: String,
  name: String,
  nameAr: String,
  icon: String,
  colorValue: int,
  keywords: List<String>,
  isDefault: bool,
}
```

### FamilyMember
```dart
{
  id: String (UUID),
  name: String,
  role: String (Father/Mother/Child/Guest),
  avatar: String?,
}
```

## 🔐 Security Features

- **App Lock** - PIN or fingerprint authentication
- **Encrypted Storage** - Sensitive data encrypted using AES
- **No Cloud by Default** - All data stays on device
- **Permission Handling** - Explicit permission requests
- **Input Validation** - Sanitization of all user inputs

## 📈 Performance Optimizations

- **Lazy Loading** - Expenses loaded on demand
- **List Virtualization** - Efficient list rendering with ListView.builder
- **Caching** - Provider-based caching and revalidation
- **Background Processing** - Async operations on isolates
- **Memory Management** - Proper disposal of resources

## 🧪 Testing

Run unit tests:
```bash
flutter test
```

Run widget tests:
```bash
flutter test --profile
```

Generate coverage:
```bash
flutter test --coverage
```

## 📚 Documentation

- **Voice Service** - Real-time speech recognition with permission handling
- **NLP Parser** - Multi-component parsing for all expense fields
- **Repository Pattern** - Clean data access abstraction
- **Provider Architecture** - Reactive state management

## 🚦 Future Enhancements

### Phase 2
- Advanced analytics dashboards
- Budget management system
- Weekly and monthly reports

### Phase 3
- Cloud synchronization with Firebase
- Receipt OCR scanning
- Multi-device sync

### Phase 4
- AI-powered spending predictions
- Smart recommendations
- Expense anomaly detection
- Banking API integration

## 🐛 Troubleshooting

### Microphone not working
- Check Android permissions in Settings
- Ensure RECORD_AUDIO permission is granted
- Restart the app

### Speech recognition not detecting
- Speak clearly and at normal volume
- Check language is set correctly (English/Arabic)
- Ensure microphone is not muted

### Expenses not saving
- Check available device storage
- Ensure app has storage permissions
- Try restarting the app

### Database issues
- Clear app data and reinstall
- Check device has sufficient storage
- Verify Android version is 21+

## 📝 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 👥 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## 📞 Support

For issues and feature requests, please create an issue in the repository.

---

**VoiceSpend** - Making family finance management as simple as speaking.
"""

print("Part 9 prepared: Family feature, Main.dart, and final files")
print(f"Characters: {len(part9)}")
