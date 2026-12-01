# 🔐 Secure Notes App

A cross-platform Flutter application that lets users **create, read, update and delete (CRUD)** personal notes. All data is stored **locally on the device** in an **AES-encrypted Hive database**, so it works without internet and stays private.

Built as **Task 2** of my App Development internship at **Progree**.

---

## ✨ Features

- ➕ **Create** notes with a title and body
- 📖 **Read** all notes in a list, newest first
- ✏️ **Update** any note by tapping on it
- 🗑️ **Delete** notes by swiping left or tapping the trash icon, with a confirmation dialog
- 🔍 **Search** notes by title or content
- ✅ **Form validation** so empty notes can't be saved
- 💾 **Persistent storage**: data stays after the app is closed and reopened
- 🔒 **Encrypted local database** using AES (Hive + `flutter_secure_storage`)
- 📱 **Responsive UI** that adapts to phones, tablets and wide screens
- 🫥 **Empty state message** when there are no notes

---

## 🛠️ Tech Stack

| Technology | Purpose |
|---|---|
| [Flutter](https://flutter.dev) | Cross-platform UI framework |
| [Dart](https://dart.dev) | Programming language |
| [Hive](https://pub.dev/packages/hive) / [hive_flutter](https://pub.dev/packages/hive_flutter) | Fast local NoSQL database |
| [flutter_secure_storage](https://pub.dev/packages/flutter_secure_storage) | Stores the encryption key securely |
| Material 3 | UI design system |

---

## 🔒 How the Encryption Works

1. On first launch, the app generates a random **256-bit encryption key** using `Hive.generateSecureKey()`.
2. The key is saved with `flutter_secure_storage`, which uses the **Android Keystore** and **iOS Keychain** on mobile devices. The key is never written in the source code.
3. The Hive box is opened with `HiveAesCipher`, so all notes are **encrypted (AES)** on disk.
4. On later launches, the same key is read back and used to decrypt the data.

---

## 📂 Project Structure

```
secure_notes/
├── lib/
│   └── main.dart        # StorageService, HomePage, NoteFormPage
├── android/             # Android platform files
├── ios/                 # iOS platform files
├── web/                 # Web platform files
├── pubspec.yaml         # Dependencies
└── README.md
```

`lib/main.dart` contains:

- **`StorageService`**: encrypted database setup and the four CRUD functions (`addNote`, `getNotes`, `updateNote`, `deleteNote`)
- **`HomePage`**: note list, search bar, swipe-to-delete and the add button
- **`NoteFormPage`**: add/edit form with validation

---

## 🚀 How to Run

### Requirements

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable channel)
- An Android emulator, a physical device, or a web browser

### Steps

```bash
# 1. Clone the repository
git clone https://github.com/YOUR-GITHUB-USERNAME/secure-notes-app.git

# 2. Go into the project folder
cd secure-notes-app

# 3. Install dependencies
flutter pub get

# 4. Run the app
flutter run
```

To run in a browser instead:

```bash
flutter run -d web-server --web-hostname 0.0.0.0 --web-port 3000
```

> **Android note:** if the build fails with a `minSdkVersion` error, set `minSdk = 23` in `android/app/build.gradle`.

---


## 🧪 Tested

- Create, edit and delete notes
- Form validation with empty fields
- Data remains after closing and reopening the app
- Search filtering
- Different screen sizes using browser device emulation
- Run and tested with Flutter web in GitHub Codespaces

---

## 🔮 Future Improvements

- Note categories and tags
- Biometric / PIN lock on app launch
- Dark mode toggle
- Cloud backup
- Export notes as PDF or text

---

## 👨‍💻 Author

**YOUR FULL NAME**
LAIQA ZAFAR App Development Intern at Progree

 
- LinkedIn:www.linkedin.com/in/laiqa-zafar-iqbal-4b4b7540910lk9
- <img width="960" height="540" alt="Screenshot 2026-12-01 194952" src="https://github.com/user-attachments/assets/453b9edb-4520-4cdd-a580-42e7ac8fa014" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195013" src="https://github.com/user-attachments/assets/3bdec315-2095-43fe-9a83-4aab93cd6506" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195049" src="https://github.com/user-attachments/assets/a24a8900-152b-4daa-aa85-12c172a9152b" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195109" src="https://github.com/user-attachments/assets/0c13b4bb-0010-4e9c-8dbb-d5ebbfb5f2fb" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195155" src="https://github.com/user-attachments/assets/73cfcec0-46c6-4bec-85f0-cf3a3d513e0e" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195206" src="https://github.com/user-attachments/assets/6321e961-94c6-49a4-9ce9-e4ac0a2d9072" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195308" src="https://github.com/user-attachments/assets/11e55884-8a57-4e2a-8e8e-3264cd65c6e6" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195345" src="https://github.com/user-attachments/assets/5dc81ea5-ba46-4195-8a1d-1c42114f18c5" />
<img width="960" height="540" alt="Screenshot 2026-12-01 195355" src="https://github.com/user-attachments/assets/b6a34780-e379-4165-9bdb-1b53b141c8ef" />


---

`#appdevelopment` `#mobileapps` `#flutter` `#progree`
