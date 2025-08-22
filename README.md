# ElecMon - Electricity Consumption Monitor

A comprehensive Flutter application for monitoring electricity consumption with advanced features including OCR-based meter reading, configurable pricing tiers, and beautiful data visualization.

## 🌟 Features

### 📱 Core Functionality
- **Manual Meter Reading Entry**: Enter electricity meter readings manually with date and time stamps
- **Photo-Based OCR Reading**: Take photos of your electricity meter and automatically extract readings using Google ML Kit
- **Editable Entries**: Edit or delete any reading with full date and time control
- **Notes Support**: Add optional notes to each reading for better tracking

### 💰 Pricing System
- **Five-Tier Pricing**: Configurable pricing structure in Syrian Pounds (SYP) per 1000 kW
- **Automatic Cost Calculation**: Real-time cost calculation based on consumption tiers
- **Bill Reset Logic**: Automatic bill reset on the 1st of even months (February, April, June, etc.)

### 📊 Data Visualization
- **Interactive Line Charts**: Beautiful consumption trends using fl_chart
- **Period Filtering**: View data by week, month, year, or all time
- **Consumption Analytics**: Daily averages, total consumption, and cost breakdowns
- **Real-time Updates**: Charts and statistics update automatically

### 🎨 User Experience
- **Modern UI/UX**: Material Design 3 with custom animations and transitions
- **Responsive Design**: Optimized for various screen sizes
- **Smooth Animations**: Staggered animations and micro-interactions
- **Dark/Light Theme Support**: Built-in theme system

### 🔧 Technical Features
- **Local SQLite Database**: Secure local storage of all readings and settings
- **State Management**: Provider pattern for efficient state management
- **Offline Capability**: Works completely offline
- **Data Export**: Built-in data export capabilities

## 🚀 Getting Started

### Prerequisites
- Flutter SDK (3.7.2 or higher)
- Dart SDK (3.0.0 or higher)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/yourusername/elecmon.git
   cd elecmon
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Run the app**
   ```bash
   flutter run
   ```

### Android Permissions

The app requires the following permissions:
- **Camera**: For taking photos of electricity meters
- **Storage**: For saving photos and app data

## 📱 Usage Guide

### Adding a Reading

1. **Navigate to "Add Reading" tab**
2. **Choose Reading Method**:
   - **Manual Entry**: Enter the meter reading manually
   - **Photo Reading**: Take a photo of your meter for OCR processing

3. **Set Date & Time**: Choose when the reading was taken
4. **Add Notes** (Optional): Add any relevant notes
5. **Save**: The reading will be automatically calculated and stored

### Viewing Readings

1. **Navigate to "Readings" tab**
2. **Filter by Period**: Use the filter menu to view different time periods
3. **Edit/Delete**: Tap the three-dot menu on any reading to edit or delete

### Configuring Pricing

1. **Navigate to "Settings" tab**
2. **Pricing Tiers**: Configure the five-tier pricing system
3. **Edit Tiers**: Tap the edit icon on any tier to modify prices and consumption ranges

### Dashboard

The home screen provides:
- **Quick Actions**: Easy access to add readings
- **Consumption Overview**: Current period statistics
- **Interactive Charts**: Visual consumption trends
- **Bill Reset Info**: Next billing cycle information

## 🏗️ Architecture

### Project Structure
```
lib/
├── models/           # Data models
│   ├── meter_reading.dart
│   └── pricing_tier.dart
├── services/         # Business logic services
│   ├── database_service.dart
│   ├── ocr_service.dart
│   └── cost_calculation_service.dart
├── providers/        # State management
│   └── electricity_provider.dart
├── screens/          # UI screens
│   ├── home_screen.dart
│   ├── readings_screen.dart
│   ├── add_reading_screen.dart
│   └── settings_screen.dart
├── widgets/          # Reusable UI components
│   ├── consumption_card.dart
│   ├── quick_action_card.dart
│   └── consumption_chart.dart
├── utils/            # Utilities and constants
│   └── constants.dart
└── main.dart         # App entry point
```

### Key Technologies

- **Flutter**: Cross-platform UI framework
- **Provider**: State management
- **SQLite**: Local database storage
- **Google ML Kit**: OCR for photo reading
- **fl_chart**: Data visualization
- **flutter_staggered_animations**: UI animations

## 🎯 Features in Detail

### OCR Photo Reading
- Uses Google ML Kit for text recognition
- Automatically extracts meter readings from photos
- Supports various meter types and formats
- Fallback to manual entry if OCR fails

### Pricing Tier System
- **Tier 1**: 0-200 kW at 25 SYP per 1000 kW
- **Tier 2**: 200-400 kW at 50 SYP per 1000 kW
- **Tier 3**: 400-600 kW at 75 SYP per 1000 kW
- **Tier 4**: 600-800 kW at 100 SYP per 1000 kW
- **Tier 5**: 800+ kW at 150 SYP per 1000 kW

### Bill Reset Logic
- Bills reset on the 1st of even months
- Automatic calculation of billing periods
- Visual indicators for upcoming resets

## 🔧 Configuration

### Default Settings
- **Currency**: Syrian Pound (SYP)
- **Billing Period**: 2 months
- **Reset Date**: 1st of even months
- **Max Reading**: 999,999 kW

### Customization
All settings can be modified through the Settings screen:
- Pricing tiers and rates
- Billing period information
- App preferences

## 📊 Data Management

### Database Schema
- **meter_readings**: Stores all meter readings with metadata
- **pricing_tiers**: Stores configurable pricing information

### Data Export
- All data is stored locally in SQLite
- No cloud dependencies
- Data can be backed up through device backup

## 🐛 Troubleshooting

### Common Issues

1. **OCR Not Working**
   - Ensure good lighting when taking photos
   - Make sure meter numbers are clearly visible
   - Try manual entry as fallback

2. **App Crashes**
   - Check Flutter and Dart versions
   - Clear app data and restart
   - Ensure sufficient device storage

3. **Permissions Issues**
   - Grant camera and storage permissions
   - Restart app after granting permissions

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details.

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Google ML Kit for OCR capabilities
- fl_chart for beautiful data visualization
- The Flutter community for inspiration and support

## 📞 Support

For support and questions:
- Create an issue on GitHub
- Check the troubleshooting section
- Review the documentation

---

**ElecMon** - Making electricity monitoring simple and beautiful! ⚡
