# Shield — Scam & Promo Call Blocker
## Complete Build & Install Guide (Android APK)

---

## What you need (one-time setup)

| Tool | Download |
|------|----------|
| Flutter SDK (3.x) | https://docs.flutter.dev/get-started/install/windows |
| Android Studio | https://developer.android.com/studio |
| Java 17 (JDK) | https://adoptium.net/ |
| A USB cable | To connect your Android phone |

---

## Step 1 — Install Flutter

1. Download Flutter SDK from https://docs.flutter.dev/get-started/install
2. Extract it to `C:\flutter` (Windows) or `~/flutter` (Mac/Linux)
3. Add Flutter to your PATH:
   - **Windows**: Search "Environment Variables" → Edit PATH → Add `C:\flutter\bin`
   - **Mac/Linux**: Add `export PATH="$HOME/flutter/bin:$PATH"` to `~/.bashrc` or `~/.zshrc`
4. Open a new terminal and run:
   ```
   flutter doctor
   ```
   Fix any issues it reports (usually just Android licenses).

---

## Step 2 — Install Android Studio

1. Download and install Android Studio from https://developer.android.com/studio
2. Open Android Studio → SDK Manager → Install:
   - Android SDK (API 33 or higher)
   - Android SDK Build-Tools
   - Android Emulator (optional)
3. Accept all licenses:
   ```
   flutter doctor --android-licenses
   ```

---

## Step 3 — Set up your Android phone

1. On your phone, go to **Settings → About Phone**
2. Tap **Build Number** 7 times to enable Developer Options
3. Go to **Settings → Developer Options**
4. Enable **USB Debugging**
5. Connect your phone to your PC with a USB cable
6. On your phone, tap **Allow** when asked to trust the computer

---

## Step 4 — Build the APK

1. Open a terminal/command prompt
2. Navigate to this project folder:
   ```
   cd path/to/shield_app
   ```
3. Get all Flutter packages:
   ```
   flutter pub get
   ```
4. Build the release APK:
   ```
   flutter build apk --release
   ```
5. Your APK will be at:
   ```
   build/app/outputs/flutter-apk/app-release.apk
   ```

---

## Step 5 — Install on your phone

### Option A — USB install (easiest)
With your phone connected via USB:
```
flutter install
```

### Option B — Transfer the APK file
1. Copy `app-release.apk` to your phone (via USB, Google Drive, WhatsApp, etc.)
2. On your phone, open the file manager
3. Tap the APK file
4. If prompted, allow **Install from unknown sources** for that file manager app
5. Tap **Install**

---

## Step 6 — Grant permissions (in the app)

When you open Shield for the first time:

1. **Grant phone permissions** — tap "Fix" on the yellow banner
   - Allow: Read Phone State, Read Call Log
   
2. **Set as call screener** — tap "Fix" again
   - Android will ask: "Change default call screening app to Shield?"
   - Tap **Allow**
   
3. The shield turns green — you're protected! ✅

---

## How it works

Shield uses Android's **CallScreeningService API** (Android 10+):
- Every incoming call passes through Shield BEFORE your phone rings
- Shield checks the number against its scam/promo database
- Scam calls are silently rejected — your phone never rings
- Safe calls pass through normally

### What gets blocked
| Category | Examples |
|----------|---------|
| Scam calls | Fraud, fake KYC, impersonation, phishing |
| Promotional | Insurance, loan offers, telemarketing (India 140xxx) |
| Robocalls | Automated/pre-recorded calls |
| Unknown (optional) | Numbers not in your contacts |

### Allowlist
Add trusted numbers in the **Allowlist** tab — they will always ring through even if they match a scam pattern.

---

## Troubleshooting

**"flutter: command not found"**
→ Flutter is not in your PATH. Re-do Step 1.

**"No devices found"**
→ Enable USB Debugging (Step 3). Try a different USB cable.

**"SDK not found"**
→ Open Android Studio → SDK Manager → install Android SDK.

**App installed but calls still ring**
→ Go to Shield → tap "Fix" to set Shield as the default call screening app.

**Calls are NOT being blocked**
→ Make sure the relevant toggles are ON in the app home screen.

---

## Requirements
- Android 10 (API 29) or higher
- ~15 MB storage

---

## Privacy
Shield runs 100% on your device. No calls, numbers, or data are sent to any server.
All blocking happens locally using Android's CallScreeningService.
