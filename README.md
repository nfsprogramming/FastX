# FastX

FastX is a high-performance cross-platform shipping, logistics, and real-time package tracking application built with Flutter, Riverpod, and Firebase. It provides shipment dispatch creation, live transit tracking milestones, delivery history filters, notification updates, and fluid motion design.

---

## Features

- **Live Package Tracking & Milestones:** Track shipment progress with origin/destination status hubs, ETA countdowns, and chronological checkpoint timelines.
- **Shipment Dispatch Creation:** Multi-step guided shipment creation with validation for sender details, recipient address, parcel specifications, and service class selection.
- **Shipment History & Filtering:** Search and filter historical deliveries by status (`All`, `In Transit`, `Delivered`, `Delayed`).
- **Interactive Onboarding:** Signature interactive drag-to-enter slider with preference onboarding.
- **Authentication & User Profile:** Firebase Authentication integration with sign-in, account registration, profile stats, and preference controls.
- **Notifications Hub:** Streamlined notifications inbox with read/unread status management and category tags.
- **Fluid Motion Engine:** Physics-based spring animations, directional view transitions, staggered list reveals, and custom canvas-painted branding (`FastXLogo`).
- **Offline & State Resilience:** Riverpod-driven state architecture paired with Cloud Firestore streaming, offline state indicators, and shimmer skeleton loaders.

---

## Tech Stack

- **Framework:** Flutter (Channel stable, Dart 3)
- **State Management:** Flutter Riverpod (`flutter_riverpod`)
- **Backend & Cloud:** Firebase Core (`firebase_core`), Firebase Auth (`firebase_auth`), Cloud Firestore (`cloud_firestore`)
- **Typography & Iconography:** Google Fonts (`google_fonts` - Plus Jakarta Sans & Inter), Lucide Icons (`lucide_icons_flutter`), Cupertino Icons (`cupertino_icons`)
- **Persistence:** Shared Preferences (`shared_preferences`)

---

## Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (`>=3.13.4`)
- Target platform toolchain:
  - **Android:** Android SDK 34+ and Android Studio
  - **Windows:** Visual Studio 2022 with "Desktop development with C++"
  - **Web:** Google Chrome or Microsoft Edge

---

## Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone https://github.com/nfsprogramming/FastX.git
   cd FastX
   ```

2. **Fetch dependencies:**
   ```bash
   flutter pub get
   ```

3. **Firebase Configuration:**
   - The repository includes Android configuration (`android/app/google-services.json`).
   - For custom Firebase projects or other platforms (iOS, Web, macOS), configure using the FlutterFire CLI:
     ```bash
     flutterfire configure
     ```

4. **Run the application:**
   ```bash
   # Run on connected device or emulator
   flutter run

   # Or run specifically on Windows desktop
   flutter run -d windows

   # Or run on Chrome for Web
   flutter run -d chrome
   ```

---

## Project Structure

```
FastX/
├── android/                  # Android native project and Gradle configuration
├── ios/                      # iOS native project and Runner workspace
├── lib/
│   ├── core/
│   │   ├── motion/           # FastXMotion animations, curves, and stagger controllers
│   │   ├── utils/            # Custom animated snackbars and utility helpers
│   │   └── widgets/          # Skeleton loaders, empty states, error fallbacks, offline banners
│   ├── screens/
│   │   ├── auth_screen.dart              # Sign In and Sign Up authentication
│   │   ├── create_shipment_screen.dart   # Multi-step parcel dispatch booking flow
│   │   ├── history_screen.dart           # Past shipment log with status filters
│   │   ├── home_screen.dart              # Dashboard with quick actions and active deliveries
│   │   ├── notifications_screen.dart     # Notifications management center
│   │   ├── onboarding_screen.dart        # Feature carousel with drag-to-enter slider
│   │   ├── profile_screen.dart           # User profile, statistics, and shortcuts
│   │   ├── search_screen.dart            # Fast tracking number and parcel lookup
│   │   ├── settings_screen.dart          # Dark mode toggle and user preferences
│   │   ├── shipment_details_screen.dart  # Detailed route milestones and shipment summary
│   │   └── splash_screen.dart            # Animated launch screen and route director
│   ├── widgets/
│   │   └── fastx_logo.dart   # Custom-painted glowing vector logo
│   ├── data.dart             # Shipment and AppNotification domain models
│   ├── main.dart             # Application entrypoint and bottom navigation shell
│   ├── providers.dart        # Riverpod stream and notifier providers
│   ├── theme.dart            # Brand color palette, typography, and component themes
│   └── tracking_screen.dart  # Interactive shipment tracking view
├── linux/                    # Linux desktop host runner
├── macos/                    # macOS desktop host runner
├── test/
│   └── widget_test.dart      # Widget and smoke testing suites
├── web/                      # Web entrypoint, manifest, and icons
├── windows/                  # Windows native desktop runner
├── .gitignore                # Environment, build, and IDE exclusions
├── analysis_options.yaml     # Dart and Flutter static analysis rules
├── LICENSE                   # MIT License
└── pubspec.yaml              # Package manifest and dependency declarations
```

---

## Testing & Quality Assurance

Run static analysis to verify code health:
```bash
flutter analyze
```

Execute the automated test suite:
```bash
flutter test
```

---

## Building for Production

### Android (APK)
```bash
flutter build apk --release
```
Artifact location: `build/app/outputs/flutter-apk/app-release.apk`

### Windows Desktop
```bash
flutter build windows --release
```
Artifact location: `build/windows/x64/runner/Release/`

### Web
```bash
flutter build web --release
```
Artifact location: `build/web/`

---

## Releases & Downloads

Pre-built binaries and release notes can be found on the [Releases](https://github.com/nfsprogramming/FastX/releases) page.

---

## Limitations

- Cloud Firestore live sync requires active credentials and cloud connectivity; when running without an internet connection or before Firebase credentials are configured, the application falls back to local and mock operational datasets.
- Push notifications require platform-specific APNs/FCM configuration for native mobile builds.

---

## Contributing

1. Fork the repository.
2. Create a feature branch (`git checkout -b feature/amazing-feature`).
3. Commit your changes (`git commit -m "Add amazing feature"`).
4. Verify code passes `flutter analyze` and `flutter test`.
5. Push to the branch (`git push origin feature/amazing-feature`).
6. Open a Pull Request.

---

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.
