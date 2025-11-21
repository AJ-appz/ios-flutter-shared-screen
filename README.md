# 💕 Couples Canvas - Shared Drawing Widget for iOS

A Flutter iOS app that adds a **home screen widget** shared with your partner, creating a real-time collaborative drawing board. Perfect for couples to leave sweet messages, doodles, and emojis for each other!

## ✨ Features

- 🎨 **Real-time Drawing**: Draw together on a shared canvas that syncs instantly
- 🏠 **Home Screen Widget**: See your shared canvas right on your iPhone home screen
- 🎨 **Color Palette**: Choose from 8 beautiful colors
- 😊 **Emoji Support**: Add cute emojis to express yourself
- 🔄 **Live Sync**: Changes appear instantly on your partner's device
- 💑 **Simple Pairing**: Connect with a 6-character code
- 📱 **Widget Updates**: Widget refreshes every 15 minutes and when app is active
- 🧹 **Clear Canvas**: Start fresh whenever you want

## 🎥 How It Works

1. **Create or Join**: One partner creates a canvas and shares the 6-character code
2. **Draw Together**: Both partners can draw, add colors, and place emojis in real-time
3. **Add Widget**: Long-press home screen → Add "Couples Canvas" widget
4. **Stay Connected**: Widget shows your shared canvas on both home screens

## 🏗️ Architecture

### Technology Stack

- **Flutter** - Cross-platform mobile framework
- **Firebase Firestore** - Real-time database for instant sync
- **SwiftUI + WidgetKit** - Native iOS widget
- **home_widget** - Flutter-to-widget communication

### How Real-Time Sync Works

```
┌─────────────────┐         ┌──────────────────┐         ┌─────────────────┐
│   Partner 1     │         │   Firebase       │         │   Partner 2     │
│   Device        │────────▶│   Firestore      │◀────────│   Device        │
│                 │  Write  │                  │  Listen │                 │
│  • Draw stroke  │         │  • Stores all    │         │  • Receives     │
│  • Pick color   │         │    strokes       │         │    updates      │
│  • Add emoji    │         │  • Real-time     │         │  • Redraws      │
│                 │◀────────│    sync          │────────▶│    canvas       │
│                 │  Listen │                  │  Write  │                 │
└─────────────────┘         └──────────────────┘         └─────────────────┘
         │                                                         │
         │                                                         │
         ▼                                                         ▼
  ┌─────────────┐                                          ┌─────────────┐
  │ iOS Widget  │                                          │ iOS Widget  │
  │ (Updates    │                                          │ (Updates    │
  │  every 15m) │                                          │  every 15m) │
  └─────────────┘                                          └─────────────┘
```

### Data Model

**DrawingStroke:**
```dart
{
  id: String           // Unique stroke ID
  userId: String       // Who drew it
  color: Color         // Stroke color
  points: [Offset]     // Drawing coordinates
  timestamp: DateTime  // When it was drawn
  type: 'draw' | 'emoji'
  emoji: String?       // If type is emoji
  strokeWidth: double  // Brush size
}
```

### Widget Communication

1. **Drawing**: User draws → Firestore stores stroke → Both apps receive update
2. **Canvas-to-Image**: App converts canvas to PNG using `CustomPainter`
3. **Save to Shared Storage**: PNG saved to App Group (`group.couplescanvas`)
4. **Widget Reads**: SwiftUI widget loads PNG from shared storage
5. **Timeline Update**: Widget refreshes every 15 minutes via TimelineProvider

## 🛠️ Implementation Details

### Real-Time Drawing Optimization

- **Batching**: Points accumulated during drawing, written to Firestore on gesture end
- **Efficient Rendering**: CustomPainter only redraws when strokes change
- **Scalable**: Each stroke is a separate document for granular updates

### Widget Update Strategy

**Why this approach?**
- iOS limits background execution for terminated apps
- Widgets can't directly listen to Firestore
- Solution: Flutter app generates PNG snapshot, widget displays it

**Update Triggers:**
1. App in foreground → Updates on every change
2. App in background → Updates via background tasks
3. App terminated → Widget shows last saved state
4. Timeline → Widget refreshes every 15 minutes

### Best Practices Implemented

✅ **Security**: Firestore security rules needed for production
✅ **Performance**: Stroke batching reduces database writes
✅ **UX**: Immediate local feedback, async cloud sync
✅ **Reliability**: Offline support via Firestore caching
✅ **Privacy**: Canvas codes are random, not tied to personal info

## 📂 Project Structure

```
lib/
├── main.dart                 # App entry point, splash screen
├── models/
│   └── drawing_stroke.dart   # Data models
├── services/
│   ├── firebase_service.dart # Firestore operations
│   └── widget_service.dart   # Widget communication
├── screens/
│   ├── setup_screen.dart     # Pairing screen
│   └── canvas_screen.dart    # Main drawing interface
└── widgets/
    └── drawing_canvas.dart   # Custom painter widget

ios/
├── Runner/
│   └── Info.plist            # App configuration
└── CouplesCanvasWidget/
    ├── CouplesCanvasWidget.swift  # Widget implementation
    └── Info.plist            # Widget configuration
```

## 🚀 Quick Start

See [SETUP.md](SETUP.md) for detailed setup instructions.

**TL;DR:**
```bash
# Install dependencies
flutter pub get

# Configure Firebase
flutterfire configure

# Run the app
flutter run
```

## 🎨 Customization Ideas

### Easy Customizations
- Add more colors to the palette (`canvas_screen.dart:52`)
- Add more emojis (`canvas_screen.dart:63`)
- Change widget update frequency (`CouplesCanvasWidget.swift:33`)
- Modify UI colors and gradients

### Advanced Features
- **Undo/Redo**: Implement stroke history stack
- **Background Images**: Add cute backgrounds to canvas
- **Text Mode**: Draw text instead of just strokes
- **Notifications**: Alert when partner draws
- **Multiple Canvases**: Support different canvas types (daily, weekly, etc.)
- **Animations**: Animate stroke drawing in real-time
- **Voice Notes**: Attach voice messages to drawings

## 🔒 Security Considerations

### For Production:

1. **Firestore Security Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /canvases/{canvasId}/strokes/{stroke} {
      allow read, write: if request.auth != null;
    }
  }
}
```

2. **Authentication**: Add Firebase Auth to prevent unauthorized access
3. **Rate Limiting**: Implement to prevent abuse
4. **Data Validation**: Validate stroke data on server side

## 📱 Compatibility

- **iOS**: 14.0+
- **Flutter**: 3.0.0+
- **Xcode**: 14.0+

## 🤝 Contributing

This is a personal project, but ideas and improvements are welcome!

## 📄 License

MIT License - Feel free to use and modify for your own couple project!

## 💡 Inspiration

Built with love for couples who want to stay connected in a cute, creative way. Perfect for:
- Long-distance relationships
- Busy couples
- Expressing love through art
- Daily surprises and messages

## 🙏 Acknowledgments

- Firebase for real-time sync
- Flutter team for amazing framework
- home_widget package maintainers
- All the couples who inspired this project!

---

Made with 💕 for couples everywhere