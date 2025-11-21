# Architecture Deep Dive

This document explains the technical architecture and design decisions for the Couples Canvas app.

## System Architecture

### High-Level Overview

```
┌───────────────────────────────────────────────────────────────┐
│                        User Devices                           │
│  ┌─────────────────────┐         ┌─────────────────────┐     │
│  │  Partner 1 iPhone   │         │  Partner 2 iPhone   │     │
│  │                     │         │                     │     │
│  │  ┌──────────────┐   │         │   ┌──────────────┐  │     │
│  │  │ Flutter App  │   │         │   │ Flutter App  │  │     │
│  │  └──────┬───────┘   │         │   └───────┬──────┘  │     │
│  │         │           │         │           │         │     │
│  │  ┌──────▼───────┐   │         │   ┌───────▼──────┐  │     │
│  │  │ iOS Widget   │   │         │   │ iOS Widget   │  │     │
│  │  └──────────────┘   │         │   └──────────────┘  │     │
│  └─────────┬───────────┘         └───────────┬─────────┘     │
└────────────┼───────────────────────────────────┼─────────────┘
             │                                   │
             │          ┌──────────────┐         │
             └─────────▶│   Firebase   │◀────────┘
                        │  Firestore   │
                        └──────────────┘
```

## Core Components

### 1. Flutter Application Layer

#### Main Entry (`lib/main.dart`)
- Initializes Firebase
- Handles app routing
- Checks for existing canvas sessions
- Manages splash screen

#### Models (`lib/models/drawing_stroke.dart`)
**DrawingPoint:**
- Represents a single point in 2D space
- Converts between `{x, y}` JSON and Flutter `Offset`

**DrawingStroke:**
- Contains array of DrawingPoints
- Metadata: color, timestamp, userId, type
- Serialization for Firestore

**StrokeType Enum:**
- `draw`: Freehand drawing
- `emoji`: Emoji placement
- `text`: Future text support

#### Services Layer

**FirebaseService** (`lib/services/firebase_service.dart`)

*Purpose*: Abstraction over Firestore operations

*Key Methods:*
```dart
addStroke(canvasId, stroke)     // Write stroke to Firestore
watchCanvas(canvasId)            // Real-time stream of strokes
clearCanvas(canvasId)            // Delete all strokes
createCanvas(canvasId)           // Initialize new canvas
canvasExists(canvasId)           // Validate canvas code
```

*Design Decisions:*
- Each stroke is a separate document for granular updates
- Strokes stored in subcollection: `canvases/{id}/strokes/{strokeId}`
- Timestamp field on parent canvas for "last modified" tracking
- Uses `orderBy('timestamp')` for consistent stroke ordering

**WidgetService** (`lib/services/widget_service.dart`)

*Purpose*: Bridge between Flutter and iOS widget

*Key Methods:*
```dart
updateWidget(strokes)            // Generate and save canvas image
initializeWidget()               // Configure App Group
_generateCanvasImage(strokes)    // Convert strokes to PNG
```

*Process Flow:*
1. Receive list of strokes
2. Create `ui.PictureRecorder` and `Canvas`
3. Draw background
4. Iterate through strokes, rendering each
5. Convert to PNG image
6. Save to App Group shared storage
7. Notify iOS widget to refresh

*Optimization:*
- 400x400 fixed size for performance
- Points scaled proportionally
- Image saved only when canvas changes

#### Screens

**SetupScreen** (`lib/screens/setup_screen.dart`)

*Purpose*: Onboarding and pairing

*Features:*
- Generate 6-character alphanumeric codes
- Create new canvas in Firestore
- Join existing canvas with code
- Save canvasId and userId to SharedPreferences
- Beautiful gradient UI with error handling

*User Flow:*
```
Open App
  ↓
Check SharedPreferences
  ↓
Has canvasId? → Yes → Navigate to Canvas
  ↓ No
Show Setup Screen
  ↓
Create New OR Join Existing
  ↓
Save credentials
  ↓
Navigate to Canvas
```

**CanvasScreen** (`lib/screens/canvas_screen.dart`)

*Purpose*: Main drawing interface

*State Management:*
- `_strokes`: All synced strokes from Firestore
- `_currentStroke`: Stroke being actively drawn
- `_selectedColor`: Current drawing color
- `_isEmojiMode`: Toggle between draw and emoji mode

*Gesture Handling:*
```dart
onPanStart  → Create new stroke with first point
onPanUpdate → Append points to current stroke (local only)
onPanEnd    → Write complete stroke to Firestore
```

*Why batch on pan end?*
- Reduces Firestore writes (cost optimization)
- Prevents partial strokes if user cancels
- Improves performance (fewer network calls)

*Real-time Sync:*
```dart
_firebaseService.watchCanvas(canvasId).listen((strokes) {
  setState(() => _strokes = strokes);
  _widgetService.updateWidget(strokes);
});
```

#### Widgets

**DrawingCanvas** (`lib/widgets/drawing_canvas.dart`)

*Purpose*: Custom painter for rendering

*Components:*
- `GestureDetector`: Captures touch events
- `CustomPaint`: Renders strokes
- `CanvasPainter`: Paint implementation

*Rendering Logic:*
```dart
// For each stroke
if (type == draw) {
  // Draw lines connecting consecutive points
  for (i in 0..points.length-1) {
    canvas.drawLine(points[i], points[i+1], paint);
  }
} else if (type == emoji) {
  // Render emoji as text at position
  textPainter.paint(canvas, position);
}
```

*Performance:*
- `shouldRepaint()` returns true only when strokes change
- Flutter's render layer caching minimizes repaints
- Each stroke drawn once, cached by Flutter

### 2. iOS Widget Layer

#### Widget Extension (`ios/CouplesCanvasWidget/`)

**CouplesCanvasWidget.swift**

*WidgetKit Components:*

**CanvasEntry:**
- Conforms to `TimelineEntry`
- Contains: date, imagePath, lastUpdate
- Represents widget state at a point in time

**CanvasProvider:**
- Conforms to `TimelineProvider`
- Generates timeline of entries
- Loads data from UserDefaults

*Timeline Strategy:*
```swift
func getTimeline(completion: @escaping (Timeline<Entry>) -> ()) {
    let entry = loadEntry()
    let nextUpdate = Date().addingTimeInterval(15 * 60) // 15 minutes
    let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))
    completion(timeline)
}
```

**Why 15 minutes?**
- iOS budget constraints for widget updates
- Balance between freshness and battery life
- Updates immediately when app opens anyway

**CouplesCanvasWidgetEntryView:**
- SwiftUI view for widget UI
- Supports `.systemSmall` and `.systemMedium` families
- Displays canvas image or placeholder
- Shows "time ago" for last update

*App Group Communication:*
```swift
let sharedDefaults = UserDefaults(suiteName: "group.couplescanvas")
let imagePath = sharedDefaults?.string(forKey: "canvas_image")
```

### 3. Data Flow

#### Drawing Flow

```
User touches screen
  ↓
GestureDetector.onPanStart
  ↓
Create DrawingStroke with first point
  ↓
User moves finger
  ↓
GestureDetector.onPanUpdate (multiple times)
  ↓
Append points to stroke (local state only)
  ↓
CustomPaint renders preview in real-time
  ↓
User lifts finger
  ↓
GestureDetector.onPanEnd
  ↓
Write complete stroke to Firestore
  ↓
Firestore propagates to all listeners
  ↓
Partner's device receives update
  ↓
Both devices redraw canvas
  ↓
WidgetService generates PNG
  ↓
Saves to App Group storage
  ↓
Widget timeline triggers refresh
  ↓
Widget displays updated canvas
```

#### Emoji Flow

```
User taps emoji mode button
  ↓
_isEmojiMode = true
  ↓
User taps on canvas
  ↓
Show emoji picker dialog
  ↓
User selects emoji
  ↓
Create DrawingStroke with:
  - type: StrokeType.emoji
  - emoji: selected emoji
  - points: [tap position]
  ↓
Write to Firestore
  ↓
Real-time sync to partner
  ↓
CustomPaint renders emoji as text
```

## Design Decisions

### Why Firebase Firestore?

**Pros:**
- Built-in real-time listeners
- Offline support with local caching
- Scalable and reliable
- Easy Flutter integration
- Free tier sufficient for MVP

**Alternatives Considered:**
- WebSockets: More complex, need server
- Socket.io: Requires custom backend
- Supabase: Good alternative, less mature
- AWS AppSync: More expensive, complex

**Decision:** Firestore for MVP simplicity

### Why Stroke-Per-Document?

**Alternative 1:** Store all strokes in single document
- ❌ Document size limits (1MB)
- ❌ Updates replace entire array
- ❌ Poor performance with many strokes

**Alternative 2:** Batch strokes (e.g., 100 per doc)
- ⚠️ Complex batching logic
- ⚠️ Still has update issues
- ⚠️ Harder to delete individual strokes

**Chosen:** One document per stroke
- ✅ Granular updates (only new strokes sync)
- ✅ Easy to add/remove individual strokes
- ✅ Firestore optimized for this pattern
- ✅ Scalable to thousands of strokes

### Why PNG for Widget?

**Alternative 1:** Send stroke data to widget, render in SwiftUI
- ❌ Complex rendering logic duplication
- ❌ SwiftUI path drawing limited
- ❌ Emoji rendering different between platforms
- ❌ Widget can't access Firestore directly

**Chosen:** Pre-render to PNG
- ✅ Consistent appearance (same renderer)
- ✅ Simple widget implementation
- ✅ Fast widget loading
- ✅ Works offline

**Tradeoff:** Image size (mitigated by 400x400 constraint)

### Why Batch Points on Pan End?

**Alternative:** Write each point individually
- ❌ Hundreds of Firestore writes per stroke
- ❌ Expensive (Firestore charges per write)
- ❌ Network overhead
- ❌ Slower real-time sync

**Chosen:** Batch until gesture complete
- ✅ One write per stroke
- ✅ Cost-effective
- ✅ Partner sees complete stroke atomically
- ✅ Still feels real-time (strokes finish quickly)

**Enhancement Possibility:** Stream points during drawing for true real-time, then consolidate on end

## Scalability Considerations

### Current Limits

**Firestore:**
- Free tier: 50K reads, 20K writes per day
- For 2 users drawing ~100 strokes/day: ~200 writes
- Well within limits for couples use case

**Widget Storage:**
- PNG ~50KB average
- Negligible storage impact

### Scaling to More Users

If expanding beyond couples:

1. **Add Authentication:**
   ```dart
   await FirebaseAuth.instance.signInAnonymously();
   ```

2. **Implement Canvas Permissions:**
   ```javascript
   match /canvases/{canvasId}/strokes/{stroke} {
     allow read, write: if request.auth.uid in resource.data.allowedUsers;
   }
   ```

3. **Add Canvas Limits:**
   - Limit strokes per canvas (e.g., 1000)
   - Implement cleanup for old strokes
   - Add pagination for large canvases

4. **Optimize Widget Updates:**
   - Only regenerate image if changed
   - Use background tasks for updates
   - Implement differential updates

## Security Architecture

### Current Implementation (MVP)

⚠️ **Open Canvas Access:**
- Anyone with code can read/write
- No authentication required
- Suitable for closed beta/personal use

### Production Security

**Required Changes:**

1. **Enable Firebase Auth:**
```dart
final user = await FirebaseAuth.instance.signInAnonymously();
```

2. **Firestore Security Rules:**
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /canvases/{canvasId} {
      allow read: if request.auth != null &&
                    request.auth.uid in resource.data.users;
      allow write: if request.auth != null &&
                     request.auth.uid in resource.data.users;

      match /strokes/{strokeId} {
        allow read, write: if request.auth != null &&
                             request.auth.uid in get(/databases/$(database)/documents/canvases/$(canvasId)).data.users;
      }
    }
  }
}
```

3. **Rate Limiting:**
- Implement Cloud Functions to detect spam
- Limit strokes per minute per user
- Canvas size limits

## Testing Strategy

### Unit Tests
- Model serialization/deserialization
- Stroke point calculations
- Color conversions

### Widget Tests
- Canvas rendering
- Gesture detection
- UI state management

### Integration Tests
- Firestore read/write operations
- Real-time sync between devices
- Widget update flow

### Manual Testing
- Two physical devices
- Draw simultaneously
- Test widget updates
- Test offline/online transitions

## Future Enhancements

### Short Term
- Undo/redo functionality
- Stroke width selector
- Background color picker
- Canvas export to photo library

### Medium Term
- Push notifications when partner draws
- Multiple canvas support (daily/weekly/special)
- Drawing animations (watch partner draw in real-time)
- Voice memo attachments

### Long Term
- Android widget support
- Web viewer for desktop
- AI-generated backgrounds
- Collaborative games (tic-tac-toe, etc.)

## Performance Metrics

### Target Performance
- **Drawing latency**: <16ms (60fps)
- **Firestore write**: <500ms
- **Sync to partner**: <1s
- **Widget update**: <5s
- **App cold start**: <2s

### Optimization Opportunities
- Implement stroke simplification (reduce points)
- Use Firestore batched writes for multiple strokes
- Cache widget images more aggressively
- Implement progressive rendering for large canvases

---

This architecture balances simplicity for MVP with extensibility for future features while maintaining good performance and user experience.
