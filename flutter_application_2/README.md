# Lingua League

Author: Zejnep Ajdynkyzy  
Student ID: Jihc-2026-001

Lingua League is a Duolingo-style gamified education app built with Flutter and Firebase. Students register or sign in, complete learning tasks, earn XP, build streaks, climb the ranking, and compete in teams.

## Features

- Firebase Authentication with email/password and Google Sign-In
- Logout button in the Profile screen
- Firestore user document keyed by authenticated UID: `/users/{uid}`
- Firestore CRUD for the main entity: `/tasks/{taskId}`
- Realtime Firestore streams for tasks, profile stats, teams, and leaderboard
- Firebase Storage profile image upload from camera or gallery
- Bottom navigation with Home, Tasks, Teams, Rank, Profile, and More
- 25+ screens including Login, Register, 3 onboarding slides, main app tabs, task editor, and demo/support screens
- Loading, empty, and error states
- Hardcoded identity block and assigned accent color `#E63946`

## Firestore Data Structure

### `/users/{uid}`

```json
{
  "uid": "firebase-auth-uid",
  "email": "student@example.com",
  "displayName": "Student Name",
  "team": "Crimson Coders",
  "xp": 120,
  "streak": 5,
  "photoUrl": "https://...",
  "studentName": "Zejnep Ajdynkyzy",
  "studentId": "Jihc-2026-001",
  "createdAt": "server timestamp",
  "updatedAt": "server timestamp"
}
```

### `/tasks/{taskId}`

```json
{
  "ownerId": "firebase-auth-uid",
  "title": "Practice vocabulary",
  "subject": "English",
  "xp": 20,
  "done": false,
  "createdAt": "server timestamp",
  "updatedAt": "server timestamp",
  "completedAt": "server timestamp"
}
```

### Firebase Storage

```text
/users/{uid}/profile.jpg
```

## Firebase Rules

Firestore rules are in `firestore.rules`. Storage rules are in `storage.rules`.

Security summary:

- Signed-in users can read public ranking/team user data.
- Users can edit only their own `/users/{uid}` document.
- Users can create, read, update, and delete only their own `/tasks` documents.
- Users can upload only to `/users/{uid}/...` in Firebase Storage.

## Demo Checklist

1. Register with email/password.
2. Create a task in the Tasks screen.
3. Update the task from the task menu.
4. Complete the task and see XP/streak update.
5. Delete the task.
6. Upload a profile image from camera or gallery.
7. Open Firebase Console and show Authentication, Firestore `/users`, Firestore `/tasks`, and Storage.
8. Logout from Profile and return to Login.

## Build

```bash
flutter pub get
flutter analyze
flutter build apk
```

Upload the compiled APK from `build/app/outputs/flutter-apk/app-release.apk` to the GitHub Releases section before submission.
