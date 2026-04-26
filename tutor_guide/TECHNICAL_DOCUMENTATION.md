# TutorGuide — Technical Documentation

## Project Overview
**TutorGuide** is a cross-platform tutoring management application built with **Flutter (Dart)** and **Firebase Backend-as-a-Service (BaaS)**. It implements a **Role-Based Access Control (RBAC)** system with two primary roles: **Teacher** and **Student**.

---

## Architecture & Design Patterns

| Term | Implementation |
|------|---------------|
| **RBAC (Role-Based Access Control)** | Users have `role` field (`teacher`/`student`) controlling UI and data access |
| **State Management** | Provider pattern (`ChangeNotifierProvider`) for auth and lecture state |
| **Real-time Sync** | Firestore `StreamBuilder` pattern for live data (students, tasks, exams, notes) |
| **BaaS (Backend-as-a-Service)** | Firebase Auth + Cloud Firestore + Firebase Storage |
| **MVC-like Structure** | Models → Services → Providers → Screens |
| **Compound Firestore Queries** | Optimized queries with multi-field `where` clauses (role + status) |

---

## Features Implemented

### 1. Authentication & Registration
- **Firebase Authentication** — Email/password sign-up and login
- **Teacher Secret Key** — Registration gated by a pre-shared secret key
- **Student Approval Workflow** — Students register → status = `pending` → teacher approves/rejects
- **Status State Machine** — `pending` → `active` ↔ `removed`

### 2. Lecture Management (CRUD)
- **YouTube Deep Link Integration** — Lectures stored as YouTube URLs, opened via `url_launcher`
- **Video Thumbnail Extraction** — Automatic YouTube thumbnail parsing from URL
- **Firestore CRUD Operations** — Create, Read, Delete lectures with real-time streaming
- **Firebase Storage** — PDF/file upload for supplementary materials

### 3. Exam System
- **MCQ Engine** — Multiple-choice question model with 4 options + correct answer index
- **Smart Text Parser (NLP-lite)** — Regex-based intelligent question detection from pasted text:
  - Supports: `A)`, `A:`, `A.`, `a)`, `Q1:`, `1.`, plain text formats
  - Multi-line/paragraph support (e.g., "Read the passage..." + question)
  - Two-step import: parse → teacher selects correct answers
- **Timed Exam Engine** — Countdown timer, auto-submit on timeout
- **Anti-Cheating / Exam Integrity:**
  - `no_screenshot` package — blocks screenshots & screen recording (Android `FLAG_SECURE`)
  - `SelectionContainer.disabled` — prevents text selection/copy-paste
  - `PopScope(canPop: false)` — prevents back-button exit during exam
  - Tab-switch detection with warning popups
- **Exam Dashboard** — Teacher views per-student scores, submission status
- **PDF Export** — Teacher can export all questions + answers as PDF (`pdf` + `printing` packages)

### 4. Task Management
- **Calendar-wise Task System** — Tasks with due dates, streamed in real-time
- **Bi-directional Visibility** — Teacher creates → Student views (read-only)
- **CRUD with Delete** — Teacher can delete tasks

### 5. Notes System
- **PDF Upload & View** — Notes uploaded to Firebase Storage, viewable in-app
- **Calendar-wise Organization** — Notes organized by date
- **Teacher-only Deletion** — Only teacher can delete notes

### 6. Student Management System
- **Three-Panel Architecture:**
  - 🔔 Pending Requests — approve/reject buttons
  - ✅ Active Students — remove button
  - 🚫 Removed Students — reinstate button
- **Class-wise Dashboard** — Groups students by `className` with per-class status breakdown
- **Optimized Firestore Queries** — 3 separate `StreamBuilder`s with compound queries (`role` + `status`) instead of loading all students
- **Real-time Updates** — All changes reflect instantly via Firestore snapshots

### 7. Scalability Optimizations
- **Compound Indexed Queries** — `getStudentsByStatus()` uses `where('role') + where('status')` → only relevant docs fetched
- **Separated Stream Listeners** — Each panel has independent `StreamBuilder` → reduces memory for 100+ students
- **Designed for 100-500 students** on Firebase Spark (free) plan

---

## Tech Stack

| Layer | Technology |
|-------|-----------|
| **Frontend** | Flutter 3.x (Dart) |
| **Auth** | Firebase Authentication |
| **Database** | Cloud Firestore (NoSQL) |
| **File Storage** | Firebase Storage |
| **State Management** | Provider |
| **PDF Generation** | `pdf` + `printing` packages |
| **Anti-Screenshot** | `no_screenshot` package |
| **Deep Linking** | `url_launcher` |
| **Video Thumbnails** | YouTube API thumbnail URL parsing |

---

## Data Models (Firestore Collections)

```
users/{uid}          → UserModel (name, email, role, className, rollNumber, status, approved)
lectures/{id}        → LectureModel (title, description, youtubeUrl, createdAt)
exams/{id}           → ExamModel (title, subject, duration, questions[], status)
exams/{id}/results/  → Student exam submissions & scores
tasks/{id}           → TaskModel (title, description, dueDate, createdBy)
notes/{id}           → NoteModel (title, fileUrl, date, createdBy)
```

---

## File Structure

```
lib/
├── main.dart
├── firebase_options.dart
├── models/          → Data models (UserModel, ExamModel, LectureModel, TaskModel, NoteModel)
├── services/        → Firebase service layer (FirestoreService, StorageService)
├── providers/       → State management (AuthProvider, LectureProvider)
├── widgets/         → Shared widgets (AppTheme, LectureCard)
└── screens/
    ├── auth/        → LoginScreen, RegisterScreen
    ├── teacher/     → TeacherDashboard, CreateExamScreen, ExamDashboardScreen, etc.
    ├── student/     → StudentDashboard, TakeExamScreen, LectureDetailScreen
    └── shared/      → ProfileScreen
```
