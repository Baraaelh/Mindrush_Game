# Publishing MindRush on Google Play

Steps in order. Commands run on your Windows PC: `fvm flutter ...` inside `app/`, `firebase ...` from the repo root.

## 1. Support email (done)

The support address is `braalhdad701@gmail.com`, set in `app/lib/core/config/app_links.dart` and `app/web/*.html`. To change it later, edit those files and redeploy hosting.

## Package name

The Android package name is **`com.baraaalhaddad.mindrush`** (`com.mindrush.mindrush` was already taken on Google Play). It is fixed forever once the app exists in Play Console. The Firebase Android app must use the same name: register it in Firebase (Project settings → Add app → Android), add the upload key SHA-1/SHA-256, download its `google-services.json` into `app/android/app/`, and run `flutterfire configure` so `lib/firebase_options.dart` gets the new Android app id. The iOS bundle id is unchanged.

## 2. Publish the privacy pages (free, Firebase Hosting)

```
cd app
fvm flutter build web --release
cd ..
firebase deploy --only hosting
```

Check that these open:

- https://mindrush-dev.web.app/privacy.html
- https://mindrush-dev.web.app/terms.html
- https://mindrush-dev.web.app/delete-account.html

The web version of the game is now also live at https://mindrush-dev.web.app.

## 3. Google Play developer account

1. Go to https://play.google.com/console/signup and pay the one-time fee of 25 USD.
2. Choose **Personal** (or Organization if you have a registered business with a D-U-N-S number).
3. Verify your identity and a phone number. This can take a few days.

New personal accounts must run a **closed test with at least 12 testers for 14 days in a row** before they can apply for production. Start collecting 12 Gmail addresses now (friends, family).

## 4. Upload key (once, keep it forever)

```
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

(keytool ships with Android Studio: `"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"`.)

- Move `upload-keystore.jks` to `app/android/upload-keystore.jks`.
- Copy `app/android/key.properties.example` to `app/android/key.properties` and fill in the passwords.
- Both files are gitignored. **Back them up** (password manager / private drive). If you lose them you have to ask Google to reset the upload key.

## 5. Google Sign-In for the release build

Google Sign-In only works when Firebase knows the app's SHA-1 fingerprints.

1. Get the upload key SHA-1:
   ```
   keytool -list -v -keystore app/android/upload-keystore.jks -alias upload
   ```
2. Firebase Console → Project settings → Your apps → Android app `com.baraaalhaddad.mindrush` → **Add fingerprint**, paste SHA-1 (and SHA-256).
3. After the first upload to Play (step 7), also add the **App signing key** SHA-1 from Play Console → Test and release → Setup → App signing. The app installed from Play is signed with this key, not the upload key.
4. Download the new `google-services.json` and replace `app/android/app/google-services.json`.

## 6. Build the app bundle

Bump `version:` in `app/pubspec.yaml` for every upload (`1.0.0+1` → `1.0.1+2`; the number after `+` must always increase).

```
cd app
fvm flutter build appbundle --release
```

Output: `app/build/app/outputs/bundle/release/app-release.aab`.

Test it on a real phone first:

```
fvm flutter run --release
```

Check guest play, Google sign-in, a private room on two devices, the shop, and account deletion.

## 7. Create the app in Play Console

1. **Create app**: name `MindRush: Trivia Challenge`, default language English (United States), Game, Free.
2. Fill **every item** under *App content* and *Store listing* using `docs/store/listing.md` (texts, data safety, content rating, target audience, account deletion URL).
3. Upload graphics from `docs/store/`.

## 8. Closed test (required for new personal accounts)

1. Test and release → Testing → **Closed testing** → Create track.
2. Upload `app-release.aab`, accept **Play App Signing**.
3. Add a testers email list (at least 12) and send them the opt-in link.
4. Testers must install and keep the app for **14 days**. Ship small updates in that time; Google likes to see activity.
5. Add the App signing SHA-1 to Firebase (step 5.3).

## 9. Production

After 14 days: Dashboard → **Apply for production**, answer the questions about your test, wait for review (usually a few days), then create a production release with the same (or newer) bundle and choose the countries.

## Optional later

- A separate production Firebase project (keeps test data out of real players' data).
- App Check to block requests that don't come from the real app.
- A custom domain for the website.
