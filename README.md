# Backgammon Tracker iOS App

A comprehensive iOS app built with SwiftUI and SwiftData for tracking backgammon game sessions, expenses, debts, and decisions with full multi-language support.

## Features

### Core Functionality
- **Session Tracking**: Record win/loss amounts, game details, location, notes, currency, and debt information
- **Expense Management**: Track expenses with amounts, reasons, dates, and currency
- **Debt Tracking**: Manage debts with payment status, settlement dates, and debt types
- **Decision Tracking**: Record decisions with photo/video capture and status tracking
- **Multi-Currency Support**: 9 currencies with localized names (USD, EUR, GBP, AED, JPY, CAD, AUD, CHF, AMD)
- **Statistics**: Comprehensive analytics with charts, win rates, streaks, and performance metrics

### Multi-Language Support
Complete localization for 11 languages:
- **English** (en) - Default
- **Armenian** (hy) - Հայերեն
- **Turkish** (tr) - Türkçe
- **Persian** (fa) - فارسی (with Arabic character normalization)
- **Arabic** (ar) - العربية
- **Hindi** (hi) - हिन्दी
- **Spanish** (es) - Español
- **French** (fr) - Français
- **German** (de) - Deutsch
- **Italian** (it) - Italiano
- **Portuguese** (pt) - Português
- **Russian** (ru) - Русский

### Accessibility Features
- **Colorblind Mode**: Replaces yellow/orange with blue/orange for better accessibility
- **Dynamic App Icons**: App icon changes based on appearance preference
- **Dark/Light Mode**: System, light, or dark appearance options

### User Interface
- **Tab Navigation**: Home, Statistics, Expenses, Sessions tabs
- **Search & Filter**: Find sessions, expenses, debts by various criteria
- **Date Filtering**: This Week, This Month, All Time filters
- **Photo/Video Capture**: For decision tracking using PhotosUI
- **Responsive Design**: Optimized for iPhone with adaptive layouts

## Technical Architecture

### Data Models (SwiftData)
- **Session**: Core session data with debt information and currency conversion
- **Expense**: Expense tracking with localized date formatting
- **Debt**: Debt management with payment status and settlement dates
- **Decision**: Decision tracking with media capture capabilities

### Managers
- **LanguageManager**: Singleton for 11-language support with translation dictionaries
- **ColorblindManager**: Accessibility manager for colorblind-friendly UI

### Views
- **ContentView**: Main tab container with appearance management
- **HomeView**: Dashboard with quick stats, actions, and recent sessions
- **StatisticsView**: Analytics with charts and performance metrics
- **ExpensesView**: Expense management with search and filtering
- **AllSessionsView**: Complete session history with search/filter
- **NewSessionView**: Comprehensive session creation form
- **AddExpenseView/EditExpenseView**: Expense management forms
- **AddDebtView**: Debt creation and management
- **AddDecisionView**: Decision tracking with media capture
- **EditSessionView**: Session editing with all fields
- **SettingsView**: App configuration and preferences

## Setup Instructions

### Prerequisites
- Xcode 15.0 or later
- iOS 18.5 or later
- Swift 5.0

### Installation
1. Open `BackgammonTracker.xcodeproj` in Xcode
2. Select your target device or simulator
3. Build and run the project (⌘+R)

### Configuration
1. **App Icons**: Add your app icons to `Assets.xcassets/AppIcon.appiconset`
2. **Logos**: Add `BackgammonLogo.png` and `HomepageLogo.png` to respective image sets
3. **Bundle ID**: Update `PRODUCT_BUNDLE_IDENTIFIER` in project settings
4. **Team**: Set your development team for code signing

## Usage

### Adding Sessions
1. Tap "New Session" on home screen or sessions tab
2. Enter win/loss amounts in your preferred currency
3. Select game type (Tournament, Cash Game, etc.) or add custom
4. Add location, notes, and debt information if applicable
5. Save to record the session

### Managing Expenses
1. Navigate to Expenses tab
2. Tap "+" to add new expense
3. Enter amount, reason, date, and currency
4. Use search to find specific expenses
5. Swipe to edit or delete expenses

### Tracking Debts
1. Use "Add Debt" from home screen quick actions
2. Enter debt amount, reason, and type
3. Mark as paid/unpaid with settlement date
4. View debt status in statistics

### Recording Decisions
1. Use "Add Decision" from home screen
2. Enter decision title and status
3. Capture photo or video using camera
4. Track decision completion status

### Viewing Statistics
1. Navigate to Statistics tab
2. Use date filters (This Week, This Month, All Time)
3. View comprehensive performance metrics
4. See win/loss charts and trends

### Settings
1. Navigate to Settings tab
2. Change language (11 languages supported)
3. Select currency preference
4. Toggle appearance mode (Light/Dark/System)
5. Enable colorblind mode for accessibility
6. Manage data (delete all data option)

## Data Structure

### Session Data
- Date and time with localized formatting
- Win/loss amounts with currency conversion
- Game details (Tournament, Cash Game, etc.)
- Location and notes
- Debt information (amount, reason, type, payment status)
- Settlement dates for paid debts

### Expense Data
- Date with localized formatting
- Amount and currency
- Reason/description
- Searchable and filterable

### Debt Data
- Date and settlement date
- Amount and currency
- Reason and debt type
- Payment status (paid/unpaid)
- Settlement tracking

### Decision Data
- Date with localized formatting
- Title and status (pending/completed)
- Media data (photo/video)
- Completion tracking

## Localization Features

### Complete Translation Coverage
- All UI strings translated into 11 languages
- Currency names localized per language
- Date/time formatting per locale
- Persian-specific character normalization
- Right-to-left language support

### Date/Time Localization
- Month names in local language
- AM/PM indicators in local language
- Proper date formatting per locale
- Persian-specific date format: "d MMM yyyy 'at' h:mm a"

### Currency Localization
- Currency codes (USD, EUR, etc.)
- Localized currency names in all languages
- Proper number formatting per locale
- Automatic currency conversion

## Performance Features

- **SwiftData Integration**: Efficient local data persistence
- **Lazy Loading**: Optimized list rendering
- **Search Optimization**: Fast text searching
- **Memory Management**: Proper SwiftData context handling
- **Cached Translations**: Efficient language switching

## Accessibility

- **Colorblind Support**: Blue/orange color scheme option
- **Dynamic Type**: Supports system font scaling
- **VoiceOver**: Full accessibility support
- **High Contrast**: Works with system accessibility settings

## Future Enhancements

- Cloud sync with iCloud
- Export/import functionality
- Advanced analytics and charts
- Tournament tracking
- Social features and sharing
- Apple Watch companion app
- Widget support

## License

This project is created for educational and personal use. Please ensure compliance with Apple's App Store guidelines if publishing.

## Support

For technical issues or feature requests, please refer to the SwiftUI and SwiftData documentation or Apple Developer resources.