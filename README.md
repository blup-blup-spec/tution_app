# 🎓 TutorGuide — Tutoring Management System

**TutorGuide** is a cross-platform tutoring management application built with **Flutter** and **Firebase**. It provides a robust **Role-Based Access Control (RBAC)** system for teachers and students to manage lectures, exams, tasks, and notes in real-time.

---

## ✨ Features

### 👤 User Roles
- **Teacher**: Complete control over students, lectures, exams, and notes.
- **Student**: View-only access to approved content, participate in exams, and track tasks.

### 📚 Core Modules
- **Lecture Management**: YouTube deep link integration with automatic thumbnail extraction.
- **Smart Exam Engine**: 
  - MCQ engine with intelligent text parsing for bulk question imports.
  - Anti-cheating measures (screenshot blocking, tab-switch detection).
  - Real-time timer and auto-submission.
- **Task & Notes**: Calendar-integrated task tracking and PDF note sharing via Firebase Storage.
- **Student CRM**: Approval workflow for new students with a three-panel dashboard (Pending/Active/Removed).

---

## 🎨 UI Design (Dark Mode)

The app features a sleek, modern dark mode interface.

| Login Screen | Profile Screen | Study Hub |
| :---: | :---: | :---: |
| ![Login](stitch/stitch/login_dark_mode/screen.png) | ![Profile](stitch/stitch/profile_dark_mode/screen.png) | ![Study Hub](stitch/stitch/study_hub_dark_mode/screen.png) |

---

## 🛠️ Tech Stack

- **Frontend**: Flutter 3.x (Dart)
- **Backend**: Firebase (Auth, Firestore, Storage)
- **State Management**: Provider
- **Security**: Role-based Firestore rules & Anti-screenshot protection

---

## 🚀 Setup & Installation

### 1. Firebase Configuration
To protect the original developer's credentials, sensitive Firebase configuration files have been excluded from this repository. To run the project:

1. Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/).
2. Enable **Email/Password Auth**, **Cloud Firestore**, and **Firebase Storage**.
3. Download your `google-services.json` and place it in `tutor_guide/android/app/`.
4. Rename `tutor_guide/lib/firebase_options.dart.example` to `firebase_options.dart` and fill in your project credentials.

### 2. Run the App
```bash
cd tutor_guide
flutter pub get
flutter run
```

---

## 📂 Project Structure

- `tutor_guide/`: The main Flutter source code.
- `stitch/`: UI/UX design assets and screenshots.
- `TECHNICAL_DOCUMENTATION.md`: In-depth report on implementation, data models, and logic.
