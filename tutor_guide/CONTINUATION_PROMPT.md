# TutorGuide — Continuation Prompt

> **Copy-paste this entire file as a prompt to any AI to continue working on this project.**

---

## Project Context

I have a Flutter tuition management app called **TutorGuide** at `c:\IOT PROJECTS\tution_app\tutor_guide\`. It uses **Firebase** (Auth + Firestore + Storage) with **Provider** for state management.

## Architecture

- **RBAC**: Two roles — `teacher` and `student`
- **MVC-like**: `models/` → `services/` → `providers/` → `screens/`
- **Real-time**: Firestore `StreamBuilder` pattern throughout
- **Theme**: Dark theme defined in `lib/widgets/app_theme.dart`

## What's Already Built

### Auth & Registration
- Email/password auth via Firebase. Teacher registration requires a secret key. Students register with name, email, roll number, class, password → go into `pending` status → teacher approves/rejects.

### Teacher Dashboard (5 tabs)
1. **Lectures** — Upload YouTube lectures, shows thumbnails, delete option
2. **Students** — 3 panels (Pending/Active/Removed) + class-wise dashboard. Optimized with 3 separate Firestore `StreamBuilder`s using compound queries (`role` + `status`).
3. **Tasks** — Create/delete tasks with due dates
4. **Notes** — Upload/delete PDF notes
5. **Exams** — Create MCQ exams with smart text import parser, view dashboard with scores

### Student Dashboard
- View lectures, tasks, notes (read-only)
- Take timed MCQ exams with anti-cheating (no screenshots, no copy, no back button, tab-switch detection)

### Exam System
- Smart MCQ parser detects questions from any format (A)/B)/C)/D), paragraphs, numbered, etc.)
- Two-step import: paste text → parser detects → teacher selects answers
- Timed exams with auto-submit
- PDF export of questions for teachers

### Student Management
- `UserModel.status`: `pending` → `active` ↔ `removed`
- Class-wise overview groups students by `className` with per-status count chips
- `FirestoreService` has: `approveStudent()`, `removeStudent()`, `reinstateStudent()`, `getStudentsByStatus()`

## Key Files

| File | Purpose |
|------|---------|
| `lib/models/user_model.dart` | User data model with status field |
| `lib/models/exam_model.dart` | Exam + Question models |
| `lib/services/firestore_service.dart` | All Firestore CRUD operations |
| `lib/services/storage_service.dart` | Firebase Storage uploads |
| `lib/providers/auth_provider.dart` | Auth state management |
| `lib/screens/teacher/teacher_dashboard.dart` | Main teacher UI (5 tabs) |
| `lib/screens/teacher/create_exam_screen.dart` | Exam creation + smart parser |
| `lib/screens/teacher/exam_dashboard_screen.dart` | Exam results dashboard |
| `lib/screens/student/student_dashboard.dart` | Main student UI |
| `lib/screens/student/take_exam_screen.dart` | Exam taking with anti-cheat |
| `lib/widgets/app_theme.dart` | Dark theme colors and styles |

## Dependencies (pubspec.yaml)
- `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_storage`
- `provider` (state management)
- `url_launcher` (YouTube links)
- `no_screenshot` (exam security)
- `pdf`, `printing`, `path_provider` (PDF export)

## Known Remaining Items
- Minor lint warnings (`withOpacity` → `withValues`, `unnecessary_underscores`) — cosmetic, not blocking
- Pagination for 1000+ students (not needed yet, designed for 100-500)
- Potential future: student analytics, attendance tracking, chat system

## How to Run
```bash
cd "c:\IOT PROJECTS\tution_app\tutor_guide"
flutter pub get
flutter run
```

## Important Notes
- Firebase is already configured (`firebase_options.dart` exists)
- Admin controls students only through Firebase console (no in-app admin panel)
- Teacher secret key is hardcoded in `register_screen.dart`
- All student data persists in Firestore `users` collection with `status` field
