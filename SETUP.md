# Setup Guide

This guide will help you set up the Couples Canvas app from scratch.

## Prerequisites

- Flutter SDK (3.0.0 or higher)
- Xcode 14.0 or higher
- CocoaPods
- Firebase account
- iOS device or simulator (iOS 14.0+)

## Step 1: Install Flutter Dependencies

```bash
flutter pub get
```

## Step 2: Firebase Setup

### 2.1 Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Name it "Couples Canvas" (or your preferred name)
4. Disable Google Analytics (optional)
5. Click "Create project"

### 2.2 Add iOS App to Firebase

1. In Firebase Console, click the iOS icon to add an iOS app
2. Enter iOS bundle ID: `com.example.couplesCanvas` (or your custom bundle ID)
3. Download `GoogleService-Info.plist`
4. **Important**: Save this file, you'll add it to Xcode later

### 2.3 Enable Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Start in **test mode** (for development)
4. Choose your preferred location
5. Click "Enable"

### 2.4 Configure Firebase in Flutter

Install FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

Configure Firebase for your project:
```bash
flutterfire configure
```

This will:
- Generate `firebase_options.dart` with your Firebase credentials
- Link your Flutter app to your Firebase project

## Step 3: iOS Project Configuration

### 3.1 Open Xcode

```bash
open ios/Runner.xcworkspace
```

### 3.2 Add GoogleService-Info.plist

1. In Xcode, right-click on "Runner" folder
2. Select "Add Files to Runner"
3. Select the `GoogleService-Info.plist` you downloaded
4. **Important**: Check "Copy items if needed" and ensure "Runner" target is selected
5. Click "Add"

### 3.3 Create Widget Extension

1. In Xcode: File > New > Target
2. Select "Widget Extension"
3. Click "Next"
4. Product Name: `CouplesCanvasWidget`
5. **Uncheck** "Include Configuration Intent"
6. Click "Finish"
7. Click "Activate" when asked about scheme

### 3.4 Add Widget Files

1. Delete the default widget files Xcode created
2. In Finder, copy these files from your project to the widget folder:
   - `ios/CouplesCanvasWidget/CouplesCanvasWidget.swift`
   - `ios/CouplesCanvasWidget/Info.plist`
3. In Xcode, right-click "CouplesCanvasWidget" folder
4. Select "Add Files to CouplesCanvasWidget"
5. Add both files, ensuring the "CouplesCanvasWidget" target is selected

### 3.5 Configure App Groups

**For Runner Target:**
1. Select "Runner" target
2. Go to "Signing & Capabilities" tab
3. Click "+ Capability"
4. Add "App Groups"
5. Click "+" under App Groups
6. Enter: `group.couplescanvas`
7. Click "OK"

**For Widget Target:**
1. Select "CouplesCanvasWidget" target
2. Repeat steps 2-7 above
3. **Important**: Use the exact same group ID: `group.couplescanvas`

### 3.6 Set Deployment Targets

1. Select "Runner" target
2. In "General" tab, set "Minimum Deployments" to iOS 14.0
3. Select "CouplesCanvasWidget" target
4. Set "Minimum Deployments" to iOS 14.0

### 3.7 Update Bundle Identifiers

**Runner:**
- Bundle Identifier: `com.example.couplesCanvas`

**CouplesCanvasWidget:**
- Bundle Identifier: `com.example.couplesCanvas.CouplesCanvasWidget`

Make sure the widget bundle ID is the app bundle ID + `.CouplesCanvasWidget`

### 3.8 Configure Signing

1. Select "Runner" target
2. In "Signing & Capabilities", select your team
3. Enable "Automatically manage signing"
4. Repeat for "CouplesCanvasWidget" target

## Step 4: Install iOS Dependencies

```bash
cd ios
pod install
cd ..
```

## Step 5: Build and Run

### Run on Simulator

```bash
flutter run
```

### Run on Physical Device

1. Connect your iPhone via USB
2. Trust the device
3. Run: `flutter run`
4. If you get signing errors, go to Xcode and resolve them in Signing & Capabilities

## Step 6: Add Widget to Home Screen

1. After the app launches, create a new canvas or join with a code
2. Draw something on the canvas
3. Go to iOS home screen
4. Long press on the home screen
5. Tap the "+" button in top-left corner
6. Search for "Couples Canvas"
7. Select the widget size (Small or Medium)
8. Tap "Add Widget"
9. Tap "Done"

The widget should now display your canvas!

## Troubleshooting

### Widget Not Updating

- Make sure App Groups are configured identically in both targets
- Group ID must be exactly: `group.couplescanvas`
- Restart the app and redraw on the canvas
- Remove and re-add the widget

### Firebase Errors

- Ensure `GoogleService-Info.plist` is in the Runner target
- Check that Firestore is enabled in Firebase Console
- Verify `firebase_options.dart` was generated correctly

### Build Errors

- Run `flutter clean`
- Run `flutter pub get`
- In iOS folder: `pod deintegrate && pod install`
- Clean build folder in Xcode: Product > Clean Build Folder

### Widget Shows "Tap to start drawing"

- This means no canvas image has been saved yet
- Open the app and draw something
- Wait a few seconds for the widget to update
- The widget updates every 15 minutes or when the app is opened

## Production Deployment

Before releasing to the App Store:

1. **Firestore Security Rules**: Update Firestore rules to production mode
2. **Bundle ID**: Use your actual app bundle ID
3. **Code Signing**: Use your distribution certificate
4. **Privacy**: Add privacy policy (required by App Store)
5. **Testing**: Test with TestFlight before public release

## Next Steps

- Customize colors and UI in the Flutter app
- Modify widget appearance in `CouplesCanvasWidget.swift`
- Add more emoji options in `canvas_screen.dart`
- Implement additional features (undo, backgrounds, etc.)

Enjoy sharing moments with your partner! 💕
