import SwiftUI
import WebKit

struct AppContainerView: View {
    @EnvironmentObject var os: AndroidOSState
    let appID: String

    var body: some View {
        Group {
            switch appID {
            case "settings": SettingsAppView()
            case "chrome": ChromeBrowserAppView()
            case "playstore": PlayStoreAppView()
            case "terminal": TerminalAppView()
            case "calculator": CalculatorAppView()
            case "notes": NotesAppView()
            case "clock": ClockAppView()
            default: SimulatedExtraAppView(appID: appID)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(os.surfaceColor)
    }
}

struct SettingsAppView: View {
    @EnvironmentObject var os: AndroidOSState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text("Settings")
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(os.textPrimary)

                VStack(alignment: .leading, spacing: 10) {
                    Text("Material You Accent")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(os.textSecondary)
                    HStack(spacing: 12) {
                        ForEach(MaterialSeed.allCases) { seed in
                            Button(action: {
                                Haptics.light()
                                os.materialSeed = seed
                            }) {
                                Circle()
                                    .fill(seed.primary)
                                    .frame(width: 34, height: 34)
                                    .overlay(
                                        Circle().stroke(Color.white, lineWidth: os.materialSeed == seed ? 3 : 0)
                                    )
                            }
                        }
                    }
                }
                .padding(16)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(os.cardColor)
                .cornerRadius(20)

                VStack(spacing: 12) {
                    Toggle("Dark Theme", isOn: $os.isDarkMode)
                    Toggle("Gesture Navigation", isOn: $os.useGestureNav)
                    Toggle("Smooth Display (120Hz)", isOn: $os.smoothDisplay120Hz)
                }
                .padding(16)
                .background(os.cardColor)
                .cornerRadius(20)

                VStack(alignment: .leading, spacing: 8) {
                    Text("About Phone")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundColor(os.textPrimary)
                    infoRow("Android Version", "15 (Vanilla Ice Cream)")
                    infoRow("Device Model", "Pixel 9 Pro Sim (iOS Host)")
                    infoRow("Battery", "\(os.batteryLevel)% \(os.isCharging ? "(Charging)" : "")")
                    infoRow("Build Number", "AP3A.250105.002")
                }
                .padding(16)
                .background(os.cardColor)
                .cornerRadius(20)
            }
            .padding(18)
        }
    }

    private func infoRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).font(.system(size: 13)).foregroundColor(os.textSecondary)
            Spacer()
            Text(value).font(.system(size: 13, weight: .semibold)).foregroundColor(os.textPrimary)
        }
    }
}

struct ChromeWebView: UIViewRepresentable {
    let urlString: String
    @Binding var reloadTrigger: Int

    func makeUIView(context: Context) -> WKWebView {
        let web = WKWebView()
        if let url = URL(string: urlString) {
            web.load(URLRequest(url: url))
        }
        return web
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {
        if let url = URL(string: urlString), uiView.url?.absoluteString != url.absoluteString {
            uiView.load(URLRequest(url: url))
        }
    }
}

struct ChromeBrowserAppView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var inputText = "https://www.google.com"
    @State private var currentURL = "https://www.google.com"
    @State private var reloadTrigger = 0

    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 8) {
                TextField("Search or type URL", text: $inputText, onCommit: loadAddress)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                    .padding(.horizontal, 12)
                    .frame(height: 38)
                    .background(os.cardColor)
                    .clipShape(Capsule())
                Button(action: loadAddress) {
                    Image(systemName: "arrow.right.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(os.materialSeed.primary)
                }
            }
            .padding(10)

            ChromeWebView(urlString: currentURL, reloadTrigger: $reloadTrigger)
        }
    }

    private func loadAddress() {
        var s = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        if !s.hasPrefix("http://") && !s.hasPrefix("https://") {
            if s.contains(".") && !s.contains(" ") {
                s = "https://" + s
            } else {
                let q = s.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) ?? s
                s = "https://www.google.com/search?q=\(q)"
            }
        }
        currentURL = s
        inputText = s
        reloadTrigger += 1
    }
}

struct PlayStoreAppView: View {
    @EnvironmentObject var os: AndroidOSState

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 14) {
                Text("Google Play")
                    .font(.system(size: 26, weight: .bold))
                    .foregroundColor(os.textPrimary)
                Text("Install simulated Android APKs onto your Home Screen")
                    .font(.system(size: 13))
                    .foregroundColor(os.textSecondary)

                ForEach(os.storeCatalog) { item in
                    let installed = os.installedApps.contains(where: { $0.id == item.id })
                    HStack(spacing: 12) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 14).fill(item.tint.opacity(0.2)).frame(width: 48, height: 48)
                            Image(systemName: item.icon).font(.system(size: 20)).foregroundColor(item.tint)
                        }
                        VStack(alignment: .leading, spacing: 2) {
                            Text(item.name).font(.system(size: 15, weight: .semibold)).foregroundColor(os.textPrimary)
                            Text("\(item.category) • \(item.sizeMB)").font(.system(size: 12)).foregroundColor(os.textSecondary)
                        }
                        Spacer()
                        Button(action: {
                            if installed { os.uninstallStoreApp(item.id) }
                            else { os.installStoreApp(item) }
                        }) {
                            Text(installed ? "Uninstall" : "Install")
                                .font(.system(size: 12, weight: .bold))
                                .foregroundColor(.white)
                                .padding(.horizontal, 14)
                                .padding(.vertical, 7)
                                .background(installed ? Color.red.opacity(0.8) : os.materialSeed.primary)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(12)
                    .background(os.cardColor)
                    .cornerRadius(16)
                }
            }
            .padding(18)
        }
    }
}

struct TerminalAppView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var command = ""
    @State private var lines: [String] = [
        "Android 15 Linux / ADB Shell",
        "Type 'help' for available commands."
    ]

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(Array(lines.enumerated()), id: \.offset) { _, line in
                        Text(line)
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(.green)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(14)
            }
            .background(Color.black)

            HStack(spacing: 8) {
                Text("$").font(.system(size: 14, weight: .bold, design: .monospaced)).foregroundColor(.green)
                TextField("Enter command...", text: $command, onCommit: runCommand)
                    .font(.system(size: 13, design: .monospaced))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                    .disableAutocorrection(true)
                Button("Run", action: runCommand)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(Color.green)
                    .cornerRadius(8)
            }
            .padding(10)
            .background(Color(white: 0.12))
        }
    }

    private func runCommand() {
        let cmd = command.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !cmd.isEmpty else { return }
        lines.append("u0_a251@pixel9pro:~$ \(cmd)")
        switch cmd.lowercased() {
        case "help":
            lines.append("Commands: help, uname -a, neofetch, whoami, adb devices, getprop, date, clear")
        case "uname -a":
            lines.append("Linux localhost 6.6.30-android15-8 #1 SMP PREEMPT aarch64 Android")
        case "whoami":
            lines.append("u0_a251 (Android 15 Sandbox)")
        case "adb devices":
            lines.append("List of devices attached\nemulator-5554\tdevice")
        case "getprop":
            lines.append("[ro.build.version.release]: [15]\n[ro.product.model]: [Pixel 9 Pro Sim]")
        case "neofetch":
            lines.append("OS: Android 15 (Vanilla Ice Cream)\nKernel: 6.6.30-android15\nBattery: \(os.batteryLevel)%")
        case "date":
            lines.append(Date().description)
        case "clear":
            lines.removeAll()
        default:
            lines.append("sh: \(cmd): command not found")
        }
        command = ""
    }
}

struct CalculatorAppView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var display = "0"
    @State private var stored: Double? = nil
    @State private var pendingOp: String? = nil
    @State private var resetNext = false

    private let rows: [[String]] = [
        ["C", "±", "%", "÷"],
        ["7", "8", "9", "×"],
        ["4", "5", "6", "−"],
        ["1", "2", "3", "+"],
        ["0", ".", "="]
    ]

    var body: some View {
        VStack(spacing: 12) {
            Spacer()
            HStack {
                Spacer()
                Text(display)
                    .font(.system(size: 56, weight: .light, design: .rounded))
                    .foregroundColor(os.textPrimary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.4)
            }
            .padding(.horizontal, 22)

            ForEach(rows, id: \.self) { row in
                HStack(spacing: 12) {
                    ForEach(row, id: \.self) { key in
                        Button(action: { tap(key) }) {
                            Text(key)
                                .font(.system(size: 24, weight: .semibold))
                                .foregroundColor(isAccent(key) ? .white : os.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 66)
                                .background(isAccent(key) ? os.materialSeed.primary : os.cardColor)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
        .padding(16)
    }

    private func isAccent(_ k: String) -> Bool { ["÷", "×", "−", "+", "="].contains(k) }

    private func tap(_ key: String) {
        Haptics.light()
        switch key {
        case "C":
            display = "0"; stored = nil; pendingOp = nil; resetNext = false
        case "±":
            if let v = Double(display) { display = format(-v) }
        case "%":
            if let v = Double(display) { display = format(v / 100.0) }
        case "÷", "×", "−", "+":
            stored = Double(display); pendingOp = key; resetNext = true
        case "=":
            if let lhs = stored, let op = pendingOp, let rhs = Double(display) {
                var res = rhs
                if op == "+" { res = lhs + rhs }
                else if op == "−" { res = lhs - rhs }
                else if op == "×" { res = lhs * rhs }
                else if op == "÷" { res = rhs == 0 ? 0 : lhs / rhs }
                display = format(res); stored = nil; pendingOp = nil; resetNext = true
            }
        case ".":
            if resetNext { display = "0."; resetNext = false }
            else if !display.contains(".") { display += "." }
        default:
            if resetNext || display == "0" { display = key; resetNext = false }
            else { display += key }
        }
    }

    private func format(_ v: Double) -> String {
        v.truncatingRemainder(dividingBy: 1) == 0 ? String(Int(v)) : String(format: "%.6g", v)
    }
}

struct NotesAppView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var title = ""
    @State private var content = ""

    var body: some View {
        VStack(spacing: 12) {
            Text("Keep Notes")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(os.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 8) {
                TextField("Note title", text: $title)
                    .padding(10)
                    .background(os.cardColor)
                    .cornerRadius(12)
                TextField("Write a note...", text: $content)
                    .padding(10)
                    .background(os.cardColor)
                    .cornerRadius(12)
                Button(action: addNote) {
                    Text("Save Note")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(os.materialSeed.primary)
                        .cornerRadius(12)
                }
            }

            ScrollView {
                VStack(spacing: 10) {
                    ForEach(os.notes) { note in
                        HStack(alignment: .top) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(note.title).font(.system(size: 15, weight: .bold)).foregroundColor(os.textPrimary)
                                Text(note.body).font(.system(size: 13)).foregroundColor(os.textSecondary)
                            }
                            Spacer()
                            Button(action: {
                                os.notes.removeAll { $0.id == note.id }
                                os.saveNotes()
                            }) {
                                Image(systemName: "trash").foregroundColor(.red.opacity(0.8))
                            }
                        }
                        .padding(12)
                        .background(os.cardColor)
                        .cornerRadius(14)
                    }
                }
            }
        }
        .padding(18)
    }

    private func addNote() {
        let t = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let b = content.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty || !b.isEmpty else { return }
        Haptics.success()
        os.notes.insert(AndroidNote(title: t.isEmpty ? "Untitled" : t, body: b), at: 0)
        os.saveNotes()
        title = ""
        content = ""
    }
}

struct ClockAppView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var elapsed: TimeInterval = 0
    @State private var running = false
    let tick = Timer.publish(every: 0.02, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack(spacing: 24) {
            Text("Clock & Stopwatch")
                .font(.system(size: 24, weight: .bold))
                .foregroundColor(os.textPrimary)
                .frame(maxWidth: .infinity, alignment: .leading)

            VStack(spacing: 4) {
                Text(os.currentTimeText)
                    .font(.system(size: 48, weight: .bold, design: .rounded))
                    .foregroundColor(os.materialSeed.primary)
                Text(os.currentDateText)
                    .font(.system(size: 14))
                    .foregroundColor(os.textSecondary)
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(os.cardColor)
            .cornerRadius(20)

            VStack(spacing: 16) {
                Text(String(format: "%02d:%02d.%02d", Int(elapsed) / 60, Int(elapsed) % 60, Int((elapsed.truncatingRemainder(dividingBy: 1)) * 100)))
                    .font(.system(size: 44, weight: .semibold, design: .monospaced))
                    .foregroundColor(os.textPrimary)

                HStack(spacing: 16) {
                    Button(action: {
                        Haptics.light()
                        running.toggle()
                    }) {
                        Text(running ? "Pause" : "Start")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(.white)
                            .frame(width: 110, height: 44)
                            .background(os.materialSeed.primary)
                            .clipShape(Capsule())
                    }
                    Button(action: {
                        Haptics.light()
                        running = false
                        elapsed = 0
                    }) {
                        Text("Reset")
                            .font(.system(size: 15, weight: .bold))
                            .foregroundColor(os.textPrimary)
                            .frame(width: 110, height: 44)
                            .background(os.cardColor)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity)
            .background(os.cardColor)
            .cornerRadius(20)

            Spacer()
        }
        .padding(18)
        .onReceive(tick) { _ in
            if running { elapsed += 0.02 }
        }
    }
}

struct SimulatedExtraAppView: View {
    @EnvironmentObject var os: AndroidOSState
    let appID: String

    var body: some View {
        let app = os.app(for: appID)
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: app?.icon ?? "app.fill")
                .font(.system(size: 64))
                .foregroundColor(app?.tint ?? os.materialSeed.primary)
            Text(app?.name ?? appID)
                .font(.system(size: 26, weight: .bold))
                .foregroundColor(os.textPrimary)
            Text("Installed APK running inside Android 15 Sim")
                .font(.system(size: 14))
                .foregroundColor(os.textSecondary)
            Spacer()
        }
        .padding(24)
    }
}
