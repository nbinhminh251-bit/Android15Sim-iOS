import SwiftUI
import UIKit
import Combine

@main
struct Android15SimApp: App {
    @StateObject private var os = AndroidOSState()
    var body: some Scene {
        WindowGroup {
            RootAndroidView()
                .environmentObject(os)
                .preferredColorScheme(os.isDarkMode ? .dark : .light)
                .statusBar(hidden: true)
        }
    }
}

enum MaterialSeed: String, CaseIterable, Identifiable {
    case pixelBlue = "Pixel Blue"
    case sageGreen = "Sage Green"
    case terracotta = "Terracotta"
    case lavender = "Lavender"
    case amber = "Amber Gold"

    var id: String { rawValue }

    var primary: Color {
        switch self {
        case .pixelBlue: return Color(red: 0.25, green: 0.52, blue: 0.96)
        case .sageGreen: return Color(red: 0.24, green: 0.65, blue: 0.45)
        case .terracotta: return Color(red: 0.85, green: 0.38, blue: 0.28)
        case .lavender: return Color(red: 0.58, green: 0.42, blue: 0.92)
        case .amber: return Color(red: 0.90, green: 0.62, blue: 0.14)
        }
    }

    var surfaceDark: Color {
        switch self {
        case .pixelBlue: return Color(red: 0.08, green: 0.10, blue: 0.14)
        case .sageGreen: return Color(red: 0.07, green: 0.11, blue: 0.09)
        case .terracotta: return Color(red: 0.13, green: 0.09, blue: 0.08)
        case .lavender: return Color(red: 0.10, green: 0.08, blue: 0.14)
        case .amber: return Color(red: 0.12, green: 0.10, blue: 0.07)
        }
    }

    var surfaceLight: Color {
        switch self {
        case .pixelBlue: return Color(red: 0.94, green: 0.96, blue: 1.0)
        case .sageGreen: return Color(red: 0.93, green: 0.98, blue: 0.95)
        case .terracotta: return Color(red: 0.99, green: 0.94, blue: 0.92)
        case .lavender: return Color(red: 0.96, green: 0.94, blue: 1.0)
        case .amber: return Color(red: 0.99, green: 0.96, blue: 0.90)
        }
    }

    var wallpaperGradient: [Color] {
        switch self {
        case .pixelBlue: return [Color(red: 0.06, green: 0.16, blue: 0.38), Color(red: 0.12, green: 0.36, blue: 0.68), Color(red: 0.04, green: 0.08, blue: 0.18)]
        case .sageGreen: return [Color(red: 0.05, green: 0.22, blue: 0.16), Color(red: 0.14, green: 0.45, blue: 0.32), Color(red: 0.04, green: 0.10, blue: 0.08)]
        case .terracotta: return [Color(red: 0.30, green: 0.10, blue: 0.08), Color(red: 0.65, green: 0.26, blue: 0.18), Color(red: 0.14, green: 0.06, blue: 0.06)]
        case .lavender: return [Color(red: 0.16, green: 0.08, blue: 0.32), Color(red: 0.42, green: 0.24, blue: 0.68), Color(red: 0.08, green: 0.05, blue: 0.16)]
        case .amber: return [Color(red: 0.28, green: 0.16, blue: 0.04), Color(red: 0.68, green: 0.42, blue: 0.08), Color(red: 0.12, green: 0.08, blue: 0.04)]
        }
    }
}

struct AndroidAppItem: Identifiable, Equatable {
    let id: String
    let name: String
    let icon: String
    let tint: Color
    let category: String
    let sizeMB: String
    let isSystem: Bool
}

struct AndroidNote: Identifiable, Codable, Equatable {
    var id: UUID = UUID()
    var title: String
    var body: String
    var updatedAt: Date = Date()
}

final class Haptics {
    static func light() { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    static func medium() { UIImpactFeedbackGenerator(style: .medium).impactOccurred() }
    static func success() { UINotificationFeedbackGenerator().notificationOccurred(.success) }
}

final class AndroidOSState: ObservableObject {
    @Published var isBooting: Bool = true
    @Published var isLocked: Bool = true
    @Published var activeAppID: String? = nil
    @Published var recentAppIDs: [String] = []
    @Published var showAppDrawer: Bool = false
    @Published var showQuickSettings: Bool = false
    @Published var showRecents: Bool = false

    @Published var isDarkMode: Bool = true
    @Published var materialSeed: MaterialSeed = .pixelBlue
    @Published var useGestureNav: Bool = true
    @Published var smoothDisplay120Hz: Bool = true

    @Published var wifiOn: Bool = true
    @Published var bluetoothOn: Bool = true
    @Published var airplaneMode: Bool = false
    @Published var flashlightOn: Bool = false
    @Published var dndOn: Bool = false
    @Published var brightness: Double = Double(UIScreen.main.brightness)

    @Published var batteryLevel: Int = 85
    @Published var isCharging: Bool = false
    @Published var currentTimeText: String = ""
    @Published var currentDateText: String = ""

    @Published var installedApps: [AndroidAppItem] = [
        AndroidAppItem(id: "chrome", name: "Chrome", icon: "globe", tint: .blue, category: "Internet", sizeMB: "84 MB", isSystem: true),
        AndroidAppItem(id: "playstore", name: "Play Store", icon: "bag.fill", tint: .green, category: "Store", sizeMB: "62 MB", isSystem: true),
        AndroidAppItem(id: "settings", name: "Settings", icon: "gearshape.fill", tint: .gray, category: "System", sizeMB: "28 MB", isSystem: true),
        AndroidAppItem(id: "terminal", name: "Terminal", icon: "terminal.fill", tint: .mint, category: "Developer", sizeMB: "18 MB", isSystem: true),
        AndroidAppItem(id: "calculator", name: "Calculator", icon: "plus.forwardslash.minus", tint: .indigo, category: "Tools", sizeMB: "12 MB", isSystem: true),
        AndroidAppItem(id: "notes", name: "Keep Notes", icon: "note.text", tint: .orange, category: "Productivity", sizeMB: "24 MB", isSystem: true),
        AndroidAppItem(id: "clock", name: "Clock", icon: "clock.fill", tint: .cyan, category: "Tools", sizeMB: "16 MB", isSystem: true)
    ]

    let storeCatalog: [AndroidAppItem] = [
        AndroidAppItem(id: "youtube", name: "YouTube", icon: "play.rectangle.fill", tint: .red, category: "Video", sizeMB: "142 MB", isSystem: false),
        AndroidAppItem(id: "spotify", name: "Spotify", icon: "music.note", tint: .green, category: "Music", sizeMB: "96 MB", isSystem: false),
        AndroidAppItem(id: "telegram", name: "Telegram", icon: "paperplane.fill", tint: .cyan, category: "Social", sizeMB: "68 MB", isSystem: false),
        AndroidAppItem(id: "termux", name: "Termux Pro", icon: "chevron.left.forwardslash.chevron.right", tint: .purple, category: "Developer", sizeMB: "45 MB", isSystem: false),
        AndroidAppItem(id: "magisk", name: "Magisk Sim", icon: "shield.lefthalf.filled", tint: .teal, category: "Root Tool", sizeMB: "11 MB", isSystem: false)
    ]

    @Published var notes: [AndroidNote] = []
    private var timer: AnyCancellable?
    private let notesKey = "android15sim_notes_v1"

    init() {
        UIDevice.current.isBatteryMonitoringEnabled = true
        refreshDeviceStatus()
        loadNotes()
        timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect().sink { [weak self] _ in
            self?.refreshDeviceStatus()
        }
    }

    var surfaceColor: Color { isDarkMode ? materialSeed.surfaceDark : materialSeed.surfaceLight }
    var cardColor: Color { isDarkMode ? Color.white.opacity(0.08) : Color.black.opacity(0.05) }
    var textPrimary: Color { isDarkMode ? .white : Color(red: 0.08, green: 0.08, blue: 0.10) }
    var textSecondary: Color { isDarkMode ? Color.white.opacity(0.68) : Color.black.opacity(0.58) }

    func refreshDeviceStatus() {
        let lvl = UIDevice.current.batteryLevel
        batteryLevel = lvl >= 0 ? Int(round(lvl * 100)) : 85
        let st = UIDevice.current.batteryState
        isCharging = (st == .charging || st == .full)
        let now = Date()
        let tf = DateFormatter()
        tf.dateFormat = "HH:mm"
        currentTimeText = tf.string(from: now)
        let df = DateFormatter()
        df.dateFormat = "EEE, MMM d"
        currentDateText = df.string(from: now)
    }

    func setBrightness(_ value: Double) {
        brightness = min(max(value, 0.05), 1.0)
        UIScreen.main.brightness = CGFloat(brightness)
    }

    func openApp(_ id: String) {
        Haptics.light()
        withAnimation(.spring(response: 0.32, dampingFraction: 0.85)) {
            showAppDrawer = false
            showQuickSettings = false
            showRecents = false
            activeAppID = id
            recentAppIDs.removeAll { $0 == id }
            recentAppIDs.insert(id, at: 0)
        }
    }

    func goHome() {
        Haptics.light()
        withAnimation(.spring(response: 0.30, dampingFraction: 0.86)) {
            activeAppID = nil
            showAppDrawer = false
            showQuickSettings = false
            showRecents = false
        }
    }

    func goBack() {
        Haptics.light()
        withAnimation(.spring(response: 0.28, dampingFraction: 0.86)) {
            if showQuickSettings { showQuickSettings = false }
            else if showRecents { showRecents = false }
            else if showAppDrawer { showAppDrawer = false }
            else if activeAppID != nil { activeAppID = nil }
        }
    }

    func closeRecent(_ id: String) {
        Haptics.light()
        withAnimation(.easeOut(duration: 0.2)) {
            recentAppIDs.removeAll { $0 == id }
            if activeAppID == id { activeAppID = nil }
        }
    }

    func installStoreApp(_ item: AndroidAppItem) {
        if !installedApps.contains(where: { $0.id == item.id }) {
            Haptics.success()
            installedApps.append(item)
        }
    }

    func uninstallStoreApp(_ id: String) {
        Haptics.medium()
        installedApps.removeAll { $0.id == id && !$0.isSystem }
        recentAppIDs.removeAll { $0 == id }
        if activeAppID == id { activeAppID = nil }
    }

    func app(for id: String) -> AndroidAppItem? {
        installedApps.first { $0.id == id }
    }

    func loadNotes() {
        if let data = UserDefaults.standard.data(forKey: notesKey),
           let decoded = try? JSONDecoder().decode([AndroidNote].self, from: data) {
            notes = decoded
        } else {
            notes = [
                AndroidNote(title: "Welcome to Android 15", body: "Material You simulator running natively in SwiftUI at 120Hz ProMotion.")
            ]
        }
    }

    func saveNotes() {
        if let data = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(data, forKey: notesKey)
        }
    }
}
