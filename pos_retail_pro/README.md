# POS Retail Pro

POS Retail Pro is a Flutter point-of-sale app with Firebase Authentication and
local-first data storage. Google and email/password sign-in use Firebase; the
Node server is not required for login, sales, inventory, or customers.

## Firebase setup

1. In your Firebase project, register each platform app you plan to run. In
   **Authentication > Sign-in method**, enable **Google** and
   **Email/Password**. The Android package name must match `applicationId` in
   `android/app/build.gradle.kts` (`com.example.pos_retail_pro`). The iOS
   bundle ID must match `PRODUCT_BUNDLE_IDENTIFIER` in
   `ios/Runner.xcodeproj/project.pbxproj` (`com.example.posRetailPro`).
2. For Android, add your app's SHA-1 and SHA-256 signing fingerprints in the
   Firebase Android app settings. For iOS, register the exact bundle ID used
   by the app. Add your web host (and `localhost` for local development) to
   Firebase Authentication's authorized domains.
3. Copy the app IDs and project values from Firebase project settings into a
   local `firebase.env.json` file in this directory:

   ```json
   {
     "FIREBASE_API_KEY": "your-web-api-key",
     "FIREBASE_MESSAGING_SENDER_ID": "your-sender-id",
     "FIREBASE_PROJECT_ID": "your-project-id",
     "FIREBASE_AUTH_DOMAIN": "your-project-id.firebaseapp.com",
     "FIREBASE_STORAGE_BUCKET": "your-project-id.firebasestorage.app",
     "FIREBASE_WEB_APP_ID": "1:123456789:web:abc123",
     "FIREBASE_ANDROID_APP_ID": "1:123456789:android:abc123",
     "FIREBASE_IOS_APP_ID": "1:123456789:ios:abc123",
     "FIREBASE_IOS_BUNDLE_ID": "com.example.posRetailPro"
   }
   ```

   These Firebase app identifiers are public configuration, not service
   account credentials. Do not put service account keys in the Flutter app.
   The same file provides Firebase options to Flutter on web, Android, and
   iOS; no Firebase service-account key belongs in the app. The local config
   file is ignored by Git.
4. Run with the local configuration:

   ```bash
   flutter pub get
   flutter run -d chrome --dart-define-from-file=firebase.env.json
   # Android: flutter run --dart-define-from-file=firebase.env.json
   ```

   Repeat the `--dart-define-from-file` option when building a release.

New users can select **Continue with Google** or create a Firebase
email/password account. Firebase remembers a signed-in user on the device, so
after a successful sign-in the app can reopen and work offline. A first-time
sign-in still needs internet access.

If Firebase cannot be reached when the app starts (no internet), the app still
opens for the user who last signed in on that device. That cached sign-in is
removed when the user logs out.

Signed-in accounts have owner access to inventory stored on that installation.
Firebase Auth identifies users but does not sync POS records or assign app
roles.

## Deploy to Vercel (web)

Vercel does not include Flutter, so `vercel.json` + `vercel_build.sh` download
the Flutter SDK during the build and run `flutter build web`.

1. In Vercel, import the GitHub repo. Either leave **Root Directory** empty
   (the `vercel.json` at the repo root handles the subfolder) or set it to
   `pos_retail_pro`. Leave the Framework Preset as **Other**.
2. Under **Settings > Environment Variables** add these (all are public Firebase
   web config values, copy them from Firebase **Project settings > Your apps > Web app**):

   | Name | Required |
   |---|---|
   | `FIREBASE_API_KEY` | yes |
   | `FIREBASE_MESSAGING_SENDER_ID` | yes |
   | `FIREBASE_PROJECT_ID` | yes |
   | `FIREBASE_AUTH_DOMAIN` | yes (`<project-id>.firebaseapp.com`) |
   | `FIREBASE_WEB_APP_ID` | yes (`1:...:web:...`) |
   | `FIREBASE_STORAGE_BUCKET` | optional |
   | `API_BASE_URL` | optional, only for PayPal |
3. Deploy. Then add your Vercel domain (e.g. `your-app.vercel.app`) in Firebase
   **Authentication > Settings > Authorized domains**, otherwise Google sign-in
   shows an `unauthorized-domain` error.

The first build takes several minutes because Flutter is downloaded each time.

## Offline storage

Products, customers, stock updates, and sales are saved to SQLite on Android
and iOS, and to IndexedDB in the browser on web. They remain available offline
on that device. Data from earlier versions that was kept in browser
localStorage is copied to IndexedDB automatically the first time the new
version opens (the old copy is left untouched). If IndexedDB is unavailable
(for example in some private-browsing modes) the app falls back to localStorage.

Data is not synced between devices or backed up to Firebase. Clearing the
app/browser data removes the local copy. Owners can use **Settings > Export
data** to copy a full JSON backup, a sales CSV, or an inventory CSV to the
clipboard. This works offline.

On web, open the deployed site once while online so the browser can cache the
app. After that it opens offline (the web build bundles CanvasKit locally).

### Offline font (optional)

The app uses the Inter font through `google_fonts`. To make the font available
on a first launch with no internet, copy the Inter `.ttf` files listed in
`assets/google_fonts/README.md` into `assets/google_fonts/`. Without them the
app downloads Inter the first time it is online and caches it.

## PayPal (optional)

Cash, card, mobile money, and bank transfer sales are recorded locally.
PayPal checkout still requires the separate Node service because it creates
and captures PayPal orders:

1. Create a PayPal app at <https://developer.paypal.com> and obtain its
   sandbox client ID and secret.
2. Configure `server/.env` from `server/.env.example`, then run `npm install`
   and `npm start` in `server/`.
3. Set the service URL under **More > Payment Settings**. This setting is only
   needed for PayPal; the app's sign-in and local POS features do not use it.

PayPal does not support UGX. The service converts UGX to USD using
`UGX_PER_USD`. Check that your business account can receive payments from
Uganda and withdraw funds before going live. Keep PayPal secrets on the server,
never in the Flutter app.

## Product images

Place optional images in `assets/images/`. The app uses fallback icons if an
image is missing.

| File | Use |
|---|---|
| `coke.png`, `sprite.png`, `water.png`, `bread.png`, `chips.png` | Product images |
| `pay_cash.png`, `pay_card.png`, `pay_momo.png`, `pay_bank.png` | Payment method icons |
| `pay_paypal.png` | PayPal logo |
| `logo.png` | Optional business logo |

## Run and build

```bash
flutter run --dart-define-from-file=firebase.env.json
flutter build web --dart-define-from-file=firebase.env.json
```

For Android emulator testing of PayPal only, the server can be reached at
`http://10.0.2.2:3000`. A real phone needs a reachable server URL; use HTTPS in
production. Mobile Money and Bank Transfer are manually confirmed.
