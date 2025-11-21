import WidgetKit
import SwiftUI

// Widget Entry
struct CanvasEntry: TimelineEntry {
    let date: Date
    let imagePath: String?
    let lastUpdate: Date?
}

// Widget Provider
struct CanvasProvider: TimelineProvider {
    func placeholder(in context: Context) -> CanvasEntry {
        CanvasEntry(date: Date(), imagePath: nil, lastUpdate: nil)
    }

    func getSnapshot(in context: Context, completion: @escaping (CanvasEntry) -> ()) {
        let entry = loadEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CanvasEntry>) -> ()) {
        let entry = loadEntry()

        // Update timeline every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date())!
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    private func loadEntry() -> CanvasEntry {
        // Load data from UserDefaults shared with Flutter app
        let sharedDefaults = UserDefaults(suiteName: "group.couplescanvas")
        let imagePath = sharedDefaults?.string(forKey: "canvas_image")

        var lastUpdate: Date?
        if let timestamp = sharedDefaults?.string(forKey: "last_update"),
           let timestampInt = Int64(timestamp) {
            lastUpdate = Date(timeIntervalSince1970: TimeInterval(timestampInt) / 1000)
        }

        return CanvasEntry(
            date: Date(),
            imagePath: imagePath,
            lastUpdate: lastUpdate
        )
    }
}

// Widget View
struct CouplesCanvasWidgetEntryView: View {
    var entry: CanvasEntry
    @Environment(\.widgetFamily) var family

    var body: some View {
        ZStack {
            // Background gradient
            LinearGradient(
                gradient: Gradient(colors: [
                    Color(red: 0.98, green: 0.8, blue: 0.9),
                    Color(red: 0.9, green: 0.8, blue: 0.98)
                ]),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 8) {
                // Title
                HStack {
                    Text("💕 Our Canvas")
                        .font(.system(size: family == .systemSmall ? 12 : 14, weight: .bold))
                        .foregroundColor(.white)
                    Spacer()
                }
                .padding(.horizontal, 12)
                .padding(.top, 12)

                // Canvas image or placeholder
                if let imagePath = entry.imagePath,
                   let uiImage = loadImage(from: imagePath) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .cornerRadius(8)
                        .padding(.horizontal, 8)
                } else {
                    // Placeholder
                    VStack {
                        Spacer()
                        Text("Tap to start\ndrawing together")
                            .font(.system(size: family == .systemSmall ? 11 : 13))
                            .foregroundColor(.white.opacity(0.8))
                            .multilineTextAlignment(.center)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                // Last update time
                if let lastUpdate = entry.lastUpdate {
                    HStack {
                        Spacer()
                        Text(timeAgo(from: lastUpdate))
                            .font(.system(size: 9))
                            .foregroundColor(.white.opacity(0.7))
                    }
                    .padding(.horizontal, 12)
                    .padding(.bottom, 8)
                }
            }
        }
    }

    private func loadImage(from path: String) -> UIImage? {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return nil
        }
        return UIImage(data: data)
    }

    private func timeAgo(from date: Date) -> String {
        let seconds = Int(Date().timeIntervalSince(date))

        if seconds < 60 {
            return "just now"
        } else if seconds < 3600 {
            let minutes = seconds / 60
            return "\(minutes)m ago"
        } else if seconds < 86400 {
            let hours = seconds / 3600
            return "\(hours)h ago"
        } else {
            let days = seconds / 86400
            return "\(days)d ago"
        }
    }
}

// Widget Configuration
@main
struct CouplesCanvasWidget: Widget {
    let kind: String = "CouplesCanvasWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: CanvasProvider()) { entry in
            CouplesCanvasWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Couples Canvas")
        .description("Share a drawing board with your partner")
        .supportedFamilies([.systemSmall, .systemMedium])
    }
}

// Preview
struct CouplesCanvasWidget_Previews: PreviewProvider {
    static var previews: some View {
        CouplesCanvasWidgetEntryView(entry: CanvasEntry(
            date: Date(),
            imagePath: nil,
            lastUpdate: Date()
        ))
        .previewContext(WidgetPreviewContext(family: .systemSmall))
    }
}
