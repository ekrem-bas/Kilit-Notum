import SwiftUI
import WidgetKit

private let appGroupId = "group.com.ekrembas.KilitNotum"
private let noteJsonKey = "kilit_not_note_json"
private let settingsJsonKey = "kilit_not_settings_json"
private let noteTitleKey = "kilit_not_title"
private let noteBodyKey = "kilit_not_plain_body"
private let noteTimeKey = "kilit_not_time_badge"

struct KilitNotEntry: TimelineEntry {
    let date: Date
    let title: String
    let body: String
    let timeBadge: String?
    let isTransparent: Bool
    let isFrostedGlassEnabled: Bool
    let backgroundOpacity: Double
    let showCompletedTodos: Bool
    let showTimeBadge: Bool
}

struct KilitNotProvider: TimelineProvider {
    func placeholder(in context: Context) -> KilitNotEntry {
        KilitNotEntry(
            date: Date(),
            title: "Akşam Planı",
            body: "○ Eczaneden reçeteyi al\n○ Fırından ekmek al",
            timeBadge: "19:30",
            isTransparent: true,
            isFrostedGlassEnabled: true,
            backgroundOpacity: 0.40,
            showCompletedTodos: true,
            showTimeBadge: true
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (KilitNotEntry) -> Void) {
        completion(loadEntry())
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<KilitNotEntry>) -> Void) {
        let entry = loadEntry()
        let timeline = Timeline(entries: [entry], policy: .never)
        completion(timeline)
    }

    private func loadEntry() -> KilitNotEntry {
        let defaults = UserDefaults(suiteName: appGroupId)
        let rawTitle = defaults?.string(forKey: noteTitleKey) ?? ""
        var rawBody = defaults?.string(forKey: noteBodyKey) ?? ""
        let rawTime = defaults?.string(forKey: noteTimeKey)

        var isTransparent = true
        var isFrostedGlass = true
        var opacity = 0.40
        var showCompleted = true
        var showTime = true

        if let settingsRaw = defaults?.string(forKey: settingsJsonKey),
           let data = settingsRaw.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            isTransparent = json["isTransparentBackground"] as? Bool ?? true
            isFrostedGlass = json["isFrostedGlassEnabled"] as? Bool ?? true
            opacity = json["backgroundOpacity"] as? Double ?? 0.40
            showCompleted = json["showCompletedTodos"] as? Bool ?? true
            showTime = json["showTimeBadge"] as? Bool ?? true
        }

        if !showCompleted && !rawBody.isEmpty {
            rawBody = rawBody
                .split(separator: "\n", omittingEmptySubsequences: false)
                .filter { !$0.hasPrefix("☑ ") }
                .joined(separator: "\n")
        }
        rawBody = rawBody
            .replacingOccurrences(of: "☐ ", with: "○ ")
            .replacingOccurrences(of: "☑ ", with: "◉ ")

        return KilitNotEntry(
            date: Date(),
            title: rawTitle.isEmpty ? "Kilit Notum" : rawTitle,
            body: rawBody,
            timeBadge: rawTime,
            isTransparent: isTransparent,
            isFrostedGlassEnabled: isFrostedGlass,
            backgroundOpacity: opacity,
            showCompletedTodos: showCompleted,
            showTimeBadge: showTime
        )
    }
}

struct KilitNotWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    var entry: KilitNotEntry

    var body: some View {
        switch family {
        case .accessoryRectangular:
            VStack(alignment: .leading, spacing: 2) {
                HStack {
                    Text(entry.title)
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    if entry.showTimeBadge, let time = entry.timeBadge, !time.isEmpty {
                        Text(time)
                            .font(.caption2.monospacedDigit())
                    }
                }
                Text(entry.body.isEmpty ? "Not eklemek için dokun" : entry.body)
                    .font(.caption)
                    .lineLimit(2)
            }
            .containerBackground(.clear, for: .widget)
        default:
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Label(entry.title, systemImage: "note.text")
                        .font(.headline)
                        .lineLimit(1)
                    Spacer()
                    if entry.showTimeBadge, let time = entry.timeBadge, !time.isEmpty {
                        Text(time)
                            .font(.caption.monospacedDigit())
                            .opacity(0.75)
                    }
                }
                Text(entry.body.isEmpty ? "Kilit ekranın şu an boş." : entry.body)
                    .font(.subheadline)
                    .lineLimit(family == .systemSmall ? 4 : 6)
                Spacer(minLength: 0)
            }
            .padding()
            .containerBackground(for: .widget) {
                if entry.isTransparent && entry.isFrostedGlassEnabled {
                    ZStack {
                        Rectangle().fill(.ultraThinMaterial)
                        Color.black.opacity(entry.backgroundOpacity * 0.65)
                    }
                } else if entry.isTransparent {
                    Color.black.opacity(entry.backgroundOpacity)
                } else {
                    Color(red: 0.969, green: 0.953, blue: 0.929)
                }
            }
        }
    }
}

@main
struct KilitNotWidget: Widget {
    let kind: String = "KilitNotWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: KilitNotProvider()) { entry in
            KilitNotWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Kilit Notum")
        .description("Tek not, her an kilit ekranında.")
        .supportedFamilies([.systemSmall, .systemMedium, .accessoryRectangular])
    }
}
