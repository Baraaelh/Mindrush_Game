# Firebase setup (milestone M3)

The app needs a Firebase project for sign-in and profiles. These steps are done once, on your computer, with your own Google account. Until they are done the app shows a "Firebase setup needed" screen.

Start with one **development** project. Staging and production projects (BRD 15) come before release.

## 1. Create the project

1. Open https://console.firebase.google.com and click **Create a project**.
2. Name it, for example `mindrush-dev`. Google Analytics can stay off for now.

## 2. Turn on sign-in methods

**Build → Authentication → Get started → Sign-in method**, then enable:

- **Anonymous** (guest play)
- **Google** (choose a support email when asked)

## 3. Create the Firestore database

**Build → Firestore Database → Create database**

- Location: pick one close to your players (it cannot be changed later).
- Start in **production mode**. The real rules are deployed in step 6.

## 4. Install the command-line tools

Requires Node.js and the Flutter SDK.

```bash
npm install -g firebase-tools
```

```bash
dart pub global activate flutterfire_cli
```

```bash
firebase login
```

## 5. Connect the app

From the repository root:

```bash
cd app
```

```bash
flutterfire configure --project=mindrush-dev --platforms=android,ios,web
```

This generates and edits:

- `app/lib/firebase_options.dart` (replaces the placeholder)
- `app/android/app/google-services.json`
- `app/ios/Runner/GoogleService-Info.plist`
- a Firebase **web app** registration (its config goes into `firebase_options.dart`)
- the Android Gradle files (adds the Google services plugin)

These files hold client configuration, not secrets, and are meant to be committed (BRD 15). Access is protected by the security rules and, later, App Check.

### Android: register your SHA-1 fingerprint (required for Google sign-in)

```bash
cd android && ./gradlew signingReport
```

Copy the **SHA1** of the `debug` variant. In the Firebase console go to **Project settings → Your apps → Android app → Add fingerprint** and paste it. Then run `flutterfire configure` again so `google-services.json` includes the Google client.

If Google sign-in fails with "serverClientId must be provided", the fingerprint or the web OAuth client is missing from `google-services.json`; repeat this step.

### iOS: add the URL scheme (required for Google sign-in)

Open `app/ios/Runner/GoogleService-Info.plist`, copy the value of `REVERSED_CLIENT_ID`, and add it to `app/ios/Runner/Info.plist`:

```xml
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <string>PASTE_REVERSED_CLIENT_ID_HERE</string>
    </array>
  </dict>
</array>
```

### Web

Nothing extra is needed for local testing: Google sign-in on the web uses Firebase's popup, and `localhost` is an authorized domain by default.

```bash
cd app && flutter run -d chrome
```

If the browser blocks the sign-in popup, the app says so; allow pop-ups for the site. When the web app is hosted on a real domain, add that domain under **Authentication → Settings → Authorized domains**.

## 6. Deploy the security rules

From the repository root:

```bash
firebase use --add mindrush-dev
```

```bash
firebase deploy --only firestore:rules
```

The rules live in `firebase/firestore.rules`. Every change to them should pass the rules tests first (below).

## 7. Run the app

```bash
cd app && flutter run
```

You should see the splash screen, then onboarding. "Play as Guest" creates a profile; you can check it in the Firebase console under **Firestore → users**.

## Rules tests (Firestore emulator)

Requires Node.js and Java 21 or newer.

```bash
cd firebase/rules-tests && npm install
```

```bash
npm test
```

## Multiplayer rooms (M4): Cloud Functions

Rooms run on Cloud Functions in `functions/` (TypeScript). The server owns phases, deadlines, answer keys and scores; the app only listens and sends answers.

### Try rooms locally first (free, no Blaze needed)

Requires Node.js 22 or newer and Java 21 or newer (Android Studio's bundled Java in `Android Studio\jbr` usually works).

```bash
cd functions && npm install && npm run build
```

From the repository root, start the emulators:

```bash
firebase emulators:start --only auth,firestore,functions
```

In another terminal, run the app against them. On Chrome:

```bash
cd app && flutter run -d chrome --dart-define=USE_EMULATORS=true
```

On an Android emulator, add `--dart-define=EMULATOR_HOST=10.0.2.2`. Open two browser windows (or Chrome and the Android emulator) to play against yourself. Emulator accounts and data are separate from the real project and reset when the emulators stop.

### Deploy to the real project

1. **Upgrade to Blaze.** Firebase console → the plan badge at the bottom left (**Spark**) → **Upgrade** → **Blaze**. Add a budget alert (for example 5 USD) when asked. Development traffic normally stays inside the free tier.
2. **Check the region.** `functions/src/config.ts` (`REGION`) and `app/lib/core/config/backend_config.dart` (`functionsRegion`) are both `europe-west1`. If your Firestore database is elsewhere (Firestore → the location shown at the top), set both to the nearest Cloud Functions region and keep them identical.
3. **Deploy functions and rules** from the repository root:

```bash
firebase deploy --only functions,firestore:rules
```

The first deploy enables the required Google Cloud APIs and can take a few minutes. `submitAnswer` and `advanceRound` keep one warm instance each (`minInstances: 1`) so answers are fast; this has a small monthly cost. Set `warm: false` in `functions/src/index.ts` to turn it off while testing.

### Backend tests

```bash
cd functions && npm test
```

Unit tests run in Node; integration tests start the Auth, Firestore and Functions emulators and play real matches with shortened timers.

## Cost note

M3 fits in the free Spark plan. Deploying the M4 Cloud Functions requires the pay-as-you-go **Blaze** plan (local emulator testing does not); set a budget alert when you upgrade.
