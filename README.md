
# Daily Routine Reminder App 📱⏰

A beautiful Flutter application that helps users set daily reminders for routine activities with smart scheduling and live countdown features.

## 🎯 Features

- **Smart Scheduling**: Dropdown selection for days of the week
- **Time Picker**: Intuitive clock widget for time selection
- **Activity Management**: Pre-defined activity list with icons
- **Live Notifications**: Sound alerts when reminder time is reached
- **Real-time Countdown**: Live timer showing time remaining
- **Smart Handling**: Automatically schedules for next week if time has passed
- **Modern UI**: Clean, gradient-based design with smooth animations
- **Status Tracking**: Active, overdue, and completed reminder states

## 📋 Supported Activities

- Wake up 🌅
- Go to gym 💪
- Breakfast 🍳
- Meetings 💼
- Lunch 🍽️
- Quick nap 😴
- Go to library 📚
- Dinner 🍽️
- Go to sleep 🌙

## 🛠️ Tech Stack

- **Framework**: Flutter
- **Language**: Dart
- **Notifications**: flutter_local_notifications
- **Time Zone**: timezone package
- **Permissions**: permission_handler
- **Architecture**: Stateful widgets with proper state management

## 📱 Screenshots



<div align="center">
<img src="https://github.com/user-attachments/assets/294a481a-078f-41a5-90bb-bca58c5e5d4b" width="200" height="400" alt="Screenshot 3">
<img src="https://github.com/user-attachments/assets/6e77edf1-f2fe-4d94-be96-f9ae9ef31b98" width="200" height="400" alt="Screenshot 1">
<img src="https://github.com/user-attachments/assets/77ae7ae6-f283-44ad-add4-37e6da2975bb" width="200" height="400" alt="Screenshot 2">
<img src="https://github.com/user-attachments/assets/56723ceb-5e36-47c3-84af-d81c443ab869" width="200" height="400" alt="Screenshot 4">

</div>


## 🚀 Getting Started

### Prerequisites

- Flutter SDK (>=3.0.0)
- Dart SDK (>=3.0.0)
- Android Studio / VS Code
- Android device or emulator

### Installation

1. **Clone the repository**
   ```
   git clone https://github.com/Chandu-geesala/Reminder-App-for-Parinata-Music-Services-Pvt-Ltd.git
   cd reminder-app
   ```

2. **Install dependencies**
   ```
   flutter pub get
   ```

3. **Run the app**
   ```
   flutter run
   ```

## 📦 Dependencies

```
dependencies:
  flutter:
    sdk: flutter
  flutter_local_notifications: ^17.2.2
  timezone: ^0.9.4
  permission_handler: ^11.3.1

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0
```

## ⚙️ Configuration

### Android Setup

Add these permissions to `android/app/src/main/AndroidManifest.xml`:

```
<uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED" />
<uses-permission android:name="android.permission.WAKE_LOCK" />
<uses-permission android:name="android.permission.VIBRATE" />
<uses-permission android:name="android.permission.USE_EXACT_ALARM" />
<uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM" />
<uses-permission android:name="android.permission.POST_NOTIFICATIONS" />
<uses-permission android:name="android.permission.REQUEST_IGNORE_BATTERY_OPTIMIZATIONS" />
```

### Notification Channel

The app automatically creates notification channels:
- **General Reminders**: For immediate notifications
- **Daily Routine Reminders**: For scheduled activities

## 📖 Usage

1. **Select Day**: Choose the day of the week from dropdown
2. **Set Time**: Tap to open time picker and select desired time
3. **Choose Activity**: Select from the list of daily activities
4. **Set Reminder**: Tap "Set Daily Reminder" button
5. **Track Progress**: View active reminders with live countdown

## 🎨 UI Design

- **Modern Material Design** with gradient backgrounds
- **Color-coded activities** with unique icons
- **Real-time updates** with live countdown timers
- **Smart status indicators** (active, overdue, completed)
- **Responsive layout** adapting to different screen sizes

## 🔧 Key Components

### ReminderService
- Handles notification scheduling and management
- Manages permissions and platform-specific configurations
- Provides timezone-aware scheduling

### DailyRoutineScreen
- Main UI with dropdown selections
- Live countdown timers
- Active reminder tracking
- Smart scheduling logic

## 🧪 Testing

Run tests using:
```
flutter test
```

## 📱 Platform Support

- ✅ Android (Primary)
- ❌ iOS (Not implemented)

## 🐛 Known Issues

- Minimum 1-minute scheduling requirement due to Android limitations
- Battery optimization may affect notification delivery on some devices

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👨‍💻 Author

**Chandu Geesala**
- Email: chandugeesala0@gmail.com
- Location: Kakinada, Andhra Pradesh
- Graduation: 2026

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- flutter_local_notifications plugin contributors
- Material Design guidelines for UI inspiration

---

**Built with ❤️ for Jookebox Internship Task**


