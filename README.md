# 🐄 Gaon Gotha - Frontend (गाव गोठा)

A personal Flutter application developed for **Gaon Gotha** (Dairy & Cattle Management Platform).

> 📌 **Note**: This is an independent **Personal / Self-Initiated Project** created for learning, building, and portfolio purposes.

---

## 📱 About the Project

**Gaon Gotha Frontend** provides an intuitive, high-performance user interface for managing cattle, milk collection, farm analytics, and dairy operations. Built using Flutter, it supports seamless cross-platform deployment across **Android**, **iOS**, and **Web**.

---

## 🚀 Features

- 🐮 **Cattle & Farm Management**: Track cattle health, records, and milk production.
- 🌐 **Multi-language Support**: Native localization using Flutter `l10n` for regional language support.
- 📱 **Cross-Platform**: Built for Android, iOS, and Web.
- 🎨 **Material 3 UI**: Clean, responsive, and user-friendly design.
- ⚡ **State Management & Navigation**: Powered by `GoRouter` and `GetX`.
- 📡 **REST API Integration**: Fast network requests powered by `Dio`.

---

## 🛠️ Tech Stack & Dependencies

- **Framework**: [Flutter](https://flutter.dev/) (SDK ^3.11.4)
- **Language**: Dart
- **Navigation**: `go_router`
- **State Management**: `get`, `get_it`
- **Networking**: `dio`
- **Local Storage**: `get_storage`
- **Media & Files**: `image_picker`, `image_cropper`, `file_picker`, `video_player`
- **Icons & Design**: `flutter_svg`, Material Design 3

---

## 📁 Project Structure

```
gaongotha-frontend/
├── android/          # Android specific configurations & platform code
├── ios/              # iOS specific configurations & platform code
├── lib/              # Main Dart application source code
│   ├── main.dart     # Application entry point
│   └── ...           # Features, Screens, Services & Widgets
├── assets/           # Images, icons, fonts, and env files
├── web/              # Web platform code
├── pubspec.yaml      # Dependencies & assets configuration
└── README.md         # Project documentation
```

---

## 🏁 Getting Started

### Prerequisites

Ensure you have the following installed on your machine:

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (Version 3.11.4 or higher)
- [Dart SDK](https://dart.dev/get-dart)
- Android Studio / VS Code with Flutter extensions
- Android SDK & Emulator / Physical Device

---

### Setup & Run Locally

1. **Clone the repository:**
   ```bash
   git clone <your-repository-url>
   cd gaongotha-frontend
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the application:**
   ```bash
   flutter run
   ```

4. **Build APK for Android:**
   ```bash
   flutter build apk --release
   ```

---

## 📤 How to Push Code to GitHub / GitLab

If you want to add or update your remote repository (e.g., GitHub or GitLab) and push your code:

1. **Check git status:**
   ```bash
   git status
   ```

2. **Stage all changes:**
   ```bash
   git add .
   ```

3. **Commit your changes:**
   ```bash
   git commit -m "Update project structure and README for personal project"
   ```

4. **Add GitHub remote (if setting up GitHub for the first time):**
   ```bash
   git remote set-url origin https://github.com/<your-username>/<your-repo-name>.git
   ```

5. **Push code to remote repository:**
   ```bash
   git push -u origin development
   ```
   *(Or replace `development` with `main` depending on your active branch).*

---

## 👤 Author

- **Developer**: Shreyash Dandekar
- **Project Type**: Personal Project (Self Development & Portfolio)

---

## 📄 License

This project is personal open-source / portfolio software. Free to use for personal reference.
