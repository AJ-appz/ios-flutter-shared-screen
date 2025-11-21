# Research Findings: Shared Canvas Implementation

This document summarizes the research conducted to determine the best implementation approach for the couples' shared drawing widget.

## Research Questions

1. How to implement iOS widgets with Flutter?
2. What's the best real-time sync solution for drawing data?
3. How to efficiently sync touches/gestures between devices?
4. What's the MVP approach for shared canvas?

## Findings

### 1. iOS Widget Implementation with Flutter

#### Key Findings

**Flutter Limitation:**
- Flutter does not natively support widget creation
- Must use platform-specific native code (SwiftUI for iOS)
- Requires bridge between Flutter and native widget

**Recommended Packages:**

| Package | Pros | Cons | Verdict |
|---------|------|------|---------|
| `home_widget` | Cross-platform, active development, good docs | Requires native code | ✅ **Chosen** |
| `flutter_widgetkit` | iOS-specific, simpler | iOS only, less flexible | ❌ Too limited |

**Implementation Approach:**
- Use `home_widget` package for Flutter-to-widget communication
- Write SwiftUI widget using WidgetKit
- Share data via App Groups (UserDefaults)
- Widget displays pre-rendered canvas image

**Sources:**
- Google Codelabs: "Adding a Home Screen Widget to your Flutter App"
- pub.dev/packages/home_widget
- Medium: "Build iOS Home Screen Widgets with Flutter"

#### iOS Widget Constraints

**Background Updates:**
- iOS limits background execution for terminated apps
- Widget Timeline updates work best every 15-30 minutes
- Apps can trigger widget updates when active
- Background fetch has limitations and unreliable schedule

**Best Practice:**
- Generate canvas snapshot in Flutter app
- Save PNG to shared App Group storage
- Widget loads and displays PNG
- Timeline provider refreshes periodically

**Key Quote from Research:**
> "There are intentional iOS limitations regarding what a terminated app can do when terminated or in background, making it challenging to update home screen widgets with server data."

### 2. Real-Time Sync Solutions

#### Comparison Matrix

| Solution | Latency | Complexity | Cost | Offline Support | Verdict |
|----------|---------|------------|------|-----------------|---------|
| **Firebase Firestore** | <1s | Low | Free tier generous | Yes ✅ | ✅ **Chosen** |
| WebSockets | <100ms | High | Server costs | No ❌ | ❌ |
| Socket.io | <100ms | High | Server costs | No ❌ | ❌ |
| Supabase Realtime | <1s | Medium | Free tier limited | Yes ✅ | ⚠️ Good alternative |
| AWS AppSync | <1s | High | Expensive | Yes ✅ | ❌ Overkill |

#### Firebase Firestore - Why It Won

**Pros:**
- Built-in real-time listeners (no server needed)
- Low latency synchronization (<1s typically)
- Offline support with local caching
- Mature Flutter integration
- Free tier: 50K reads, 20K writes/day
- Automatic conflict resolution
- Scalable infrastructure

**Cons:**
- Costs scale with usage (but predictable)
- Requires Firebase setup

**For Couples Use Case:**
- 2 users
- ~100 strokes per day average
- = ~200 writes/day
- = Well within free tier

**Key Research Insight:**
> "Firestore's low latency synchronization and ability for clients to subscribe to notifications about data changes make it especially well suited for use cases such as live whiteboard."

**Sources:**
- LeanCode: "Implementing Live Whiteboard With Flutter and Firestore"
- Medium: "Building a Collaborative Whiteboard App Using Firebase and Flutter" (Dec 2024)

### 3. Touch/Gesture Sync Strategy

#### Research Question
How to efficiently sync drawing gestures in real-time?

#### Approaches Considered

**Approach 1: Send Every Touch Point Immediately**
```dart
onPanUpdate(point) {
  firestore.add(point);  // Hundreds of writes per stroke
}
```
- ❌ Hundreds of Firestore writes per stroke
- ❌ Expensive (charged per write)
- ❌ Network overhead
- ❌ Battery drain

**Approach 2: Batch Points, Send on Gesture End** ✅
```dart
onPanUpdate(point) {
  localPoints.add(point);  // Local only
}
onPanEnd() {
  firestore.add(Stroke(points: localPoints));  // One write
}
```
- ✅ One write per stroke
- ✅ Cost-effective
- ✅ Still feels real-time (strokes complete in <1s typically)
- ✅ Atomic stroke updates

**Approach 3: Hybrid (Stream + Consolidate)**
```dart
onPanUpdate(point) {
  streamPoint(point);  // Real-time preview
}
onPanEnd() {
  consolidateStroke();  // Final stroke
}
```
- ⚠️ More complex
- ✅ True real-time preview
- 💡 Future enhancement possibility

**Chosen:** Approach 2 (Batch on End)

**Key Research Insight:**
> "New lines are saved to the database when the drawing is finished to reduce the number of writes and Firestore costs."

#### Data Structure

**Stroke Format:**
```dart
{
  id: uuid,
  points: [{x, y}, {x, y}, ...],
  color: int,
  timestamp: datetime,
  userId: string,
  type: 'draw' | 'emoji'
}
```

**Storage Pattern:**
- One Firestore document per stroke
- Strokes in subcollection: `canvases/{id}/strokes/{strokeId}`
- Ordered by timestamp

**Why Not Single Document with Array?**
- Firestore 1MB document limit
- Array updates replace entire array (inefficient)
- Granular updates better with separate documents

### 4. Canvas Rendering Strategy

#### Research Question
How to efficiently render and sync canvas across devices and widgets?

#### Findings

**In-App Rendering:**
- Use Flutter's `CustomPaint` widget
- `CustomPainter` iterates strokes and draws lines
- `GestureDetector` captures touch events
- Repaint only when strokes change (`shouldRepaint`)

**Widget Rendering:**
- **Problem:** Widget can't run Flutter code
- **Solution:** Pre-render canvas to PNG in Flutter
- Save PNG to App Group shared storage
- SwiftUI widget displays image

**Code Example from Research:**
```dart
// CustomPainter paint method
void paint(Canvas canvas, Size size) {
  for (stroke in strokes) {
    for (i in 0..stroke.points.length-1) {
      canvas.drawLine(
        stroke.points[i],
        stroke.points[i+1],
        paint..color = stroke.color
      );
    }
  }
}
```

**Emoji Rendering:**
- Store emoji as string in stroke
- Render using TextPainter in Flutter
- Include in PNG for widget

**Sources:**
- LeanCode blog: Detailed whiteboard implementation
- Stack Overflow: Canvas drawing with Firebase

### 5. Widget Update Strategy

#### Research Findings

**iOS Widget Lifecycle:**
1. Widget requests timeline entries
2. System decides when to update based on:
   - Time-based policy (e.g., every 15 min)
   - App activity
   - System budget constraints

**Update Mechanisms:**

| Mechanism | Reliability | Frequency | When App Is... |
|-----------|-------------|-----------|----------------|
| Timeline Policy | ✅ High | Every 15-30 min | Any state |
| App Foreground | ✅ High | Immediate | Foreground |
| Background Fetch | ⚠️ Unreliable | ~15 min | Background |
| Terminated App | ❌ None | Never | Terminated |

**Chosen Strategy:**
- Primary: Timeline updates every 15 minutes
- Secondary: Update when app opens/resumes
- Backup: Widget shows last saved state

**Key Research Quote:**
> "Background_fetch provides background running-time about every 15 minutes, but if the user swipes away the application from the app switcher, it must be manually reopened for background messages to start working again."

**Sources:**
- Medium: "Mastering iOS Widgets and Background Tasks with Flutter"
- Stack Overflow: iOS widget background updates

## MVP Feature Set (Based on Research)

### Must-Have (Core MVP)
✅ Drawing with touch input
✅ Color selection (palette approach)
✅ Real-time sync between devices
✅ iOS home screen widget
✅ Simple pairing mechanism
✅ Emoji placement

### Nice-to-Have (Post-MVP)
- Undo/redo
- Stroke width control
- Background images
- Push notifications
- Text mode

### Out of Scope (V1)
- Android widgets
- Video/voice
- Advanced drawing tools
- User accounts
- Multiple canvases

## Technical Recommendations Summary

### ✅ Recommended Stack
- **Framework:** Flutter
- **Real-time Sync:** Firebase Firestore
- **Widget Package:** home_widget
- **iOS Widget:** SwiftUI + WidgetKit
- **Data Sharing:** App Groups (UserDefaults)

### ✅ Recommended Architecture
- Batch stroke points, write on gesture end
- One Firestore document per stroke
- Pre-render canvas to PNG for widget
- Widget updates via Timeline (15 min)
- Local state for drawing preview

### ⚠️ Potential Challenges

**Challenge 1: Widget Updates When App Terminated**
- **Reality:** Limited iOS background execution
- **Solution:** Accept 15-min update frequency, widget shows last state
- **User Expectation:** Set expectation that widget updates when app is active

**Challenge 2: Firestore Costs at Scale**
- **Reality:** Costs grow with users
- **Solution:** Stroke batching, reasonable for couples use case
- **Monitoring:** Track usage, implement limits if needed

**Challenge 3: Large Canvas Performance**
- **Reality:** 1000+ strokes may slow rendering
- **Solution:** Implement canvas clearing, pagination, or archiving
- **For MVP:** Not a concern (couples unlikely to draw 1000+ strokes)

## Alternative Approaches Considered

### Alternative 1: WebSocket Server
**Pros:** Lower latency (<100ms), full control
**Cons:** Server costs, maintenance, no offline support, complex
**Verdict:** ❌ Overkill for MVP

### Alternative 2: P2P (Peer-to-Peer)
**Pros:** No server needed, private
**Cons:** Both devices must be online, complex NAT traversal, no persistence
**Verdict:** ❌ Unreliable for async use case

### Alternative 3: Widget with Direct Firestore Access
**Pros:** True real-time widget updates
**Cons:** Not possible - iOS widgets can't maintain network connections
**Verdict:** ❌ Technically infeasible

## Lessons from Similar Projects

### Project: Collaborative Whiteboard (LeanCode)
- Used Firestore successfully
- Stroke batching approach validated
- CustomPaint rendering performant

### Project: Pixel Art App (Medium)
- Firebase real-time updates work well
- Color selection palette approach popular
- User engagement high with simple features

### Project: Firebase Drawing Chat
- Emoji as drawing elements validated
- Simple pairing via codes works
- Couples use case has low scaling concerns

## Implementation Complexity Assessment

| Component | Complexity | Time Estimate | Risk Level |
|-----------|------------|---------------|------------|
| Flutter App Setup | Low | 2 hours | Low ✅ |
| Drawing Canvas | Medium | 4 hours | Low ✅ |
| Firebase Integration | Low | 2 hours | Low ✅ |
| Real-time Sync | Medium | 3 hours | Medium ⚠️ |
| iOS Widget | High | 6 hours | High ⚠️ |
| Widget Communication | High | 4 hours | High ⚠️ |
| UI/UX Polish | Medium | 4 hours | Low ✅ |
| **Total** | **Medium** | **25 hours** | **Medium** |

**Risk Factors:**
- iOS widget configuration (Xcode setup)
- App Groups configuration
- Firebase setup for new users
- Widget update reliability

**Mitigation:**
- Detailed setup documentation ✅
- Template configuration files ✅
- Step-by-step tutorials ✅
- Fallback to last known state ✅

## Conclusion

The chosen architecture (Flutter + Firestore + iOS WidgetKit) is:
- ✅ **Feasible:** Well-documented, proven approach
- ✅ **MVP-friendly:** Quick to implement, minimal server complexity
- ✅ **Cost-effective:** Free tier sufficient for couples use case
- ✅ **Scalable:** Can handle growth if needed
- ✅ **Maintainable:** Standard technologies, good community support

**Confidence Level:** High (9/10)

The main challenge is iOS widget configuration, but this is a one-time setup with clear documentation available.

---

*Research conducted: November 2025*
*Sources: 15+ articles, documentation, Stack Overflow posts, and tutorials*
