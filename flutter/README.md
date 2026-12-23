# Flutter Companion Application — School Management System

This directory contains the production-ready **Flutter Native Companion App** for Android, iOS, and tablets. It shares the exact same Firestore schema, user roles, security rules, and data structures as the React web application in `/src`.

---

## 1. Firebase Configuration

The mobile companion connects directly to the project's named Firestore database:
- **Project ID**: `gen-lang-client-0585042587`
- **Database ID**: `ai-studio-classroommanager-8aa49b14-f5c6-4205-880f-741ed7c2c80a`
- **Auth Provider**: Firebase Authentication (Email / Password)

---

## 2. Architecture & Modules

```
flutter/lib/
├── config/
│   ├── app_theme.dart          # Warm refined light & dark themes, color standards
│   └── firebase_config.dart    # Firebase options & custom database instance initializer
├── models/
│   ├── student.dart            # Student profile model (with BoarderType)
│   ├── class_model.dart        # Academic class model
│   ├── attendance_record.dart  # Daily attendance entries & summary models
│   ├── user_profile.dart       # User credentials, roles, and assigned class IDs
│   └── leave_model.dart        # Leave application model
├── services/
│   ├── auth_service.dart       # Authentication & user profile sync
│   ├── firestore_service.dart  # Multi-tenant Firestore reads/writes for schools, classes, students
│   └── offline_sync_service.dart # Local Hive queue & connectivity-based sync engine
├── providers/
│   ├── auth_provider.dart      # User session state & active school selector
│   ├── attendance_provider.dart# Attendance sheet state, bulk marks, and sync
│   └── student_provider.dart   # Student profiles, filters, and offline cache
├── screens/
│   ├── auth/login_screen.dart  # Role-aware login with multi-school support
│   ├── main_navigation_screen.dart # 3-tab strict bottom navigation bar
│   ├── dashboard/dashboard_screen.dart # Teacher vs. Oversight KPI dashboard
│   ├── attendance/attendance_screen.dart # Daily marking, boarder chips, holiday locking
│   ├── profiles/profiles_screen.dart # Student roster with instant search & filter
│   └── reports/daily_status_report_screen.dart # Boarder breakdown daily report
└── widgets/
    ├── student_card.dart       # Touch-optimized student attendance row
    ├── metric_card.dart        # Single-elevation KPI summary card
    └── status_pill.dart        # Standard attendance color indicator
```

---

## 3. How to Run Locally

Prerequisites: Flutter SDK $\ge 3.2.0$ installed on your development workstation.

```bash
# Navigate to the flutter directory
cd flutter

# Install dependencies
flutter pub get

# Run on a connected Android phone, iOS device, or emulator
flutter run
```

---

## 4. Key Parity Directives
- **Primary Bottom Navigation**: Strictly contains 3 primary tabs: **Dashboard**, **Attendance**, and **Profiles**.
- **Attendance Semantic Colors**:
  - Present (P): Leaf Green (`#1b5e20` light / `#81c784` dark)
  - Absent (A): Dark Red (`#b71c1c` light / `#ef5350` dark)
  - Leave (L): Warm Orange (`#e65100` light / `#ffb74d` dark)
  - Unmarked (-): Neutral grey
- **Bottom Buffer**: Every scrollable view preserves a minimum 120px–160px bottom padding buffer to ensure controls are never obscured by floating action buttons or navigation bars.
