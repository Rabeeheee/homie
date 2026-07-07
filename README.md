# Homie AI – Flutter Companion App

A premium **black-and-white** Flutter companion app for the **Homie AI Chat** ESP32 device.  
Built with **Clean Architecture + BLoC** pattern.

---

## 📱 Features

| Feature | Description |
|---|---|
| **Home** | Animated Homie face, device status, quick modes & moods |
| **Chat** | Full AI chat with typing indicator, quick reply chips |
| **Memories** | View, delete, and clear AI memories |
| **Reminders** | View and delete device reminders |
| **Settings** | Device IP, time sync, city, Wi-Fi config, send message/alert |

---

## 🏗️ Architecture

```
Clean Architecture + BLoC

lib/
├── core/
│   ├── constants/        # App constants, API endpoints
│   ├── themes/           # Black & white AppTheme (Poppins)
│   ├── network/          # DioClient (singleton, configurable IP)
│   ├── widgets/          # Shared widgets (SectionCard, TapScale, TypingIndicator)
│   └── di/               # get_it injection container
└── features/
    ├── status/           # Device status polling (every 3s)
    ├── chat/             # AI chat + /aistatus polling
    ├── memories/         # Memory list, delete, clear
    ├── reminders/        # Reminder list, delete
    ├── modes/            # Mode/mood selection, buzzer toggle
    ├── weather/          # Weather display, city update
    ├── settings/         # Wi-Fi, time sync, alerts, IP config
    └── homie_face/       # Animated CustomPaint OLED face
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter 3.x (null safety)
- Android SDK or Xcode (for iOS)

### Setup

```bash
cd home_ai
flutter pub get
flutter run
```

### Point to Your Homie Device

1. Connect your phone to the same Wi-Fi as the Homie device (or its AP hotspot).
2. Open the app → **Settings** tab.
3. Under **Device Connection**, enter the device IP (default: `192.168.4.1`).
4. Tap **Save & Connect**.

---

## 📡 API Endpoints Used

| Endpoint | Purpose |
|---|---|
| `GET /status` | Device status, mode, mood, weather, temp |
| `GET /aichat?msg=` | Send AI chat message |
| `GET /aistatus` | Poll AI thinking status |
| `GET /memories` | List memories |
| `GET /delmemory?index=` | Delete a memory |
| `GET /clearmemories` | Clear all memories |
| `GET /reminders` | List reminders |
| `GET /delreminder?index=` | Delete a reminder |
| `GET /mode?value=` | Set device mode |
| `GET /mood?value=` | Set device mood |
| `GET /buzzer` | Toggle buzzer |
| `GET /city?name=` | Update weather city |
| `GET /synctimeweather` | Sync time & weather |
| `GET /mobiletime?hour=&min=&...` | Send phone time |
| `GET /savewifi?ssid=&pass=` | Save Wi-Fi credentials |
| `GET /message?sender=&msg=` | Send a message to display |
| `GET /alert?text=` | Send an alert |

---

## 🎨 Design System

- **Background**: `#000000`
- **Cards**: `#0D0D0D` with `#1A1A1A` border
- **Text**: `#FFFFFF` primary, `#888888` secondary
- **Accent**: White buttons; `#FF4444` for destructive actions
- **Font**: Poppins (Google Fonts)
- **Animations**: Homie face blinking + floating, mood transitions, typing indicator dots, tap scale feedback

---

## 🔧 State Management

| BLoC / Cubit | Handles |
|---|---|
| `StatusBloc` | Device status polling (3s interval) |
| `ChatBloc` | Message sending + AI status polling |
| `MemoryBloc` | Memory list CRUD |
| `ReminderBloc` | Reminder list + delete |
| `ModesCubit` | Mode/mood/buzzer |
| `WeatherBloc` | Weather loading + city update |
| `SettingsCubit` | IP config, time sync, Wi-Fi, alerts |
