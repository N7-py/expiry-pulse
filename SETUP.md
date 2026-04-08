# ExpiryPulse — Setup Guide

## Step 1: Install Flutter on Windows

1. Download Flutter SDK: https://docs.flutter.dev/get-started/install/windows
2. Extract to `C:\flutter`
3. Add `C:\flutter\bin` to your Windows PATH environment variable
4. Run in PowerShell: `flutter doctor`
   - Fix any issues it flags (Android Studio or VS Code plugin needed)

## Step 2: Install dependencies

```bash
cd C:\Users\Work\Projects\expiry_pulse
flutter pub get
```

## Step 3: Run on iPad via Hot Reload (no cable needed)

Install the Flutter DevTools bridge:
```bash
flutter run --release
```

Or for wireless debugging:
1. Connect iPad to same Wi-Fi as your PC
2. Enable Developer Mode on iPad: Settings > Privacy & Security > Developer Mode
3. Trust your PC when prompted
4. Run: `flutter run -d <device-id>`
   (Find device ID with: `flutter devices`)

## Step 4: RevenueCat Setup (Monetization)

1. Create account at https://app.revenuecat.com (free)
2. Create a new app → iOS
3. Copy your **Public SDK key** (starts with `appl_`)
4. Paste it into `lib/services/purchase_service.dart` replacing `appl_YOUR_REVENUECAT_API_KEY_HERE`
5. In App Store Connect, create a subscription product with ID: `expiry_pulse_pro_monthly`

## Step 5: Build for App Store (requires MacInCloud)

1. Rent a Mac at https://www.macincloud.com (~$1/hour)
2. Upload your project folder via their file manager
3. On the rented Mac:
   ```bash
   flutter build ipa
   ```
4. Open Xcode → Organizer → Distribute App → App Store Connect

## Project Structure

```
lib/
  main.dart                    # App entry point
  models/
    expiry_item.dart           # Data model + category logic
    expiry_item.g.dart         # Hive generated adapter
  services/
    storage_service.dart       # Hive database (local-first)
    notification_service.dart  # Scheduled alerts
    ocr_service.dart           # Google ML Kit date extraction
    purchase_service.dart      # RevenueCat IAP
  screens/
    dashboard_screen.dart      # Main list with color coding
    scan_screen.dart           # Camera OCR + gallery import
    add_item_screen.dart       # Form (pre-filled from OCR)
    paywall_screen.dart        # Pro upgrade screen
ios/
  Runner/Info.plist            # Camera/notification permissions
```

## Alert Logic

| Category     | Alert fires        |
|--------------|--------------------|
| Food         | 1 day before       |
| Subscription | 2 days before      |
| Document     | 90 days (3 months) before |

## Free vs Pro

- Free: 10 items max
- Pro ($1.99/mo): Unlimited items + iCloud sync + CSV export
