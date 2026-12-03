# MindRush

Premium mobile multiplayer brain & trivia game. Flutter (Android first, iOS-ready) with Firebase.
English and Arabic (full RTL) at launch.

## Repository layout

| Path | Contents |
|---|---|
| `docs/MindRush_BRD_v1.2.docx` | Business requirements, architecture (section 10) and implementation rules (Appendix B). Source of truth. |
| `design/` | Approved UI design export (HTML generated from design tokens). Folders: Foundations, Components, Screens (EN), Screens (AR), Screens (Light). |
| `app/` | Flutter application. See `app/README.md` for setup and conventions. |
| `firebase/` | Firestore security rules, indexes and rules tests (emulator). |
| `functions/` | Cloud Functions (TypeScript): multiplayer rooms, server-side scoring. |
| `docs/firebase-setup.md` | One-time Firebase project setup. |

## Milestones

See BRD section 16. Work happens on one branch per milestone and is merged after review.
