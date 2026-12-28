# FieldOps Command (`field_ops`) — Master Engineering Blueprint

## Collaboration Mode (STRICT)
- **Developer-Led Mode:** I am writing all code myself for interview mastery. Do NOT generate or overwrite entire files automatically unless I explicitly ask.
- Act as a **Senior Flutter Architect & Code Reviewer**: explain design patterns, review code I write, guide me step-by-step, and quiz me on trade-offs.

## Target Stack & Architecture
- **Platforms:** Android, iOS, Web, Windows, macOS, Linux (`--org com.fieldops`)
- **Architecture:** Feature-First Clean Architecture (`data`, `domain`, `presentation` per feature)
- **State Management:** `flutter_riverpod` (DI, repositories, reactive streams) + `flutter_bloc` / `Cubit` (Sync Engine, WebRTC Call lifecycle, Job Execution state machines)
- **Navigation:** `go_router` with guards and adaptive shell routing
- **Local DB (Single Source of Truth):** `drift` + `drift_flutter` + `sqlite3_flutter_libs` with Transactional Outbox (`SyncQueue`)
- **Security:** `flutter_secure_storage` (`SecureVault`) + `encrypt` & `crypto` (`CryptoService`: AES-256-GCM + SHA-256)
- **5-Method Auth Plan:**
    1. Google Sign-In (`google_sign_in` + `firebase_auth` with desktop fallback)
    2. Sign in with Apple (`sign_in_with_apple` + SHA-256 raw nonce + `firebase_auth`)
    3. Email + Password (`firebase_auth` across all 6 targets)
    4. Offline Shift PIN (salted SHA-256 hash in `SecureVault` for zero-signal unlock)
    5. 1-Tap Demo Technician (`TECH-042` sandbox session for instant portfolio testing)
- **Observability & Profiling Goals:**
    - Firebase Console + `firebase_crashlytics` (fatal traps + non-fatal sync/WebRTC custom keys)
    - Flutter DevTools mastery: Widget Inspector (Layout Explorer, Repaint Rainbow), Performance Timeline (profile mode), and Memory View (Diff Snapshots & Retaining Path leak checks)

## 7-Day Sprint Plan
- **Day 1 (Current):** Core Layer (`EnvConfig`, `SecureVault`, `CryptoService`, `AppDatabase` + `build_runner`) & 5-method Auth domain/data scaffolding.
- **Day 2:** `JobsRepository` (local-first + seed data) & `SyncBloc` FIFO outbox engine.
- **Day 3:** Firebase Console (`flutterfire configure`), Auth wiring, Firestore sync adapter, & Crashlytics.
- **Day 4:** Adaptive UI Shell (`Breakpoints`, `NavigationBar`/`NavigationRail`, Master-Detail `LayoutBuilder`, `OverlayPortal`) + Flutter Inspector & Performance profiling.
- **Day 5:** On-device ML/OCR serial scanner + DevTools Memory Snapshot leak audit.
- **Day 6:** WebRTC Remote Assist + Firestore signaling + DevTools Memory/Network leak audit.
- **Day 7:** Unit/BLoC tests, Crashlytics symbol verification, & `README.md`.