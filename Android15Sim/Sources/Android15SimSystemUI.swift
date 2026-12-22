import SwiftUI
import UIKit

struct RootAndroidView: View {
    @EnvironmentObject var os: AndroidOSState

    var body: some View {
        GeometryReader { geo in
            ZStack {
                LinearGradient(
                    colors: os.materialSeed.wallpaperGradient,
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                if os.isBooting {
                    BootAnimationView()
                        .transition(.opacity)
                } else if os.isLocked {
                    LockScreenView(topInset: geo.safeAreaInsets.top)
                        .transition(.opacity)
                } else {
                    VStack(spacing: 0) {
                        AndroidStatusBarView(topInset: max(geo.safeAreaInsets.top, 12))
                            .onTapGesture {
                                Haptics.light()
                                withAnimation(.spring(response: 0.34, dampingFraction: 0.85)) {
                                    os.showQuickSettings.toggle()
                                }
                            }

                        ZStack {
                            HomeScreenView()

                            if let appID = os.activeAppID {
                                AppContainerView(appID: appID)
                                    .transition(.asymmetric(insertion: .scale(scale: 0.94).combined(with: .opacity), removal: .opacity))
                                    .zIndex(5)
                            }

                            if os.showAppDrawer {
                                AppDrawerView()
                                    .transition(.move(edge: .bottom).combined(with: .opacity))
                                    .zIndex(10)
                            }

                            if os.showRecents {
                                RecentAppsView()
                                    .transition(.opacity)
                                    .zIndex(15)
                            }

                            if os.showQuickSettings {
                                QuickSettingsShadeView()
                                    .transition(.move(edge: .top).combined(with: .opacity))
                                    .zIndex(20)
                            }
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)

                        NavigationBarView(bottomInset: max(geo.safeAreaInsets.bottom, 8))
                    }
                    .ignoresSafeArea(edges: [.top, .bottom])
                }
            }
        }
    }
}

struct BootAnimationView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var pulse = false
    @State private var progress: CGFloat = 0.0

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            VStack(spacing: 24) {
                ZStack {
                    Circle()
                        .fill(os.materialSeed.primary.opacity(0.22))
                        .frame(width: 120, height: 120)
                        .scaleEffect(pulse ? 1.15 : 0.92)
                    Image(systemName: "cpu.fill")
                        .font(.system(size: 48, weight: .semibold))
                        .foregroundColor(os.materialSeed.primary)
                }
                VStack(spacing: 6) {
                    Text("Android 15")
                        .font(.system(size: 28, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                    Text("Vanilla Ice Cream • Material You")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.6))
                }
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.15)).frame(width: 180, height: 5)
                    Capsule().fill(os.materialSeed.primary).frame(width: 180 * progress, height: 5)
                }
            }
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 0.9).repeatForever(autoreverses: true)) {
                pulse = true
            }
            withAnimation(.easeInOut(duration: 1.8)) {
                progress = 1.0
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
                Haptics.medium()
                withAnimation(.easeOut(duration: 0.35)) {
                    os.isBooting = false
                }
            }
        }
    }
}

struct LockScreenView: View {
    @EnvironmentObject var os: AndroidOSState
    let topInset: CGFloat
    @State private var pressing = false

    var body: some View {
        VStack {
            HStack {
                Text("5G • Pixel")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundColor(.white.opacity(0.85))
                Spacer()
                HStack(spacing: 5) {
                    Image(systemName: os.isCharging ? "battery.100.bolt" : "battery.75")
                    Text("\(os.batteryLevel)%")
                }
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white.opacity(0.85))
            }
            .padding(.horizontal, 22)
            .padding(.top, max(topInset, 16))

            Spacer().frame(height: 54)

            VStack(spacing: 8) {
                Text(os.currentDateText)
                    .font(.system(size: 17, weight: .medium))
                    .foregroundColor(.white.opacity(0.88))
                Text(os.currentTimeText)
                    .font(.system(size: 76, weight: .thin, design: .rounded))
                    .foregroundColor(.white)
            }

            Spacer()

            VStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(pressing ? os.materialSeed.primary.opacity(0.45) : Color.white.opacity(0.14))
                        .frame(width: 72, height: 72)
                        .scaleEffect(pressing ? 1.12 : 1.0)
                    Image(systemName: "touchid")
                        .font(.system(size: 36, weight: .light))
                        .foregroundColor(.white)
                }
                .onTapGesture {
                    Haptics.success()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        os.isLocked = false
                    }
                }
                .onLongPressGesture(minimumDuration: 0.25, pressing: { p in
                    withAnimation(.easeInOut(duration: 0.15)) { pressing = p }
                    if p { Haptics.light() }
                }, perform: {
                    Haptics.success()
                    withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                        os.isLocked = false
                    }
                })

                Text("Tap or hold fingerprint to unlock")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.white.opacity(0.7))
            }
            .padding(.bottom, 44)
        }
    }
}

struct AndroidStatusBarView: View {
    @EnvironmentObject var os: AndroidOSState
    let topInset: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            Text(os.currentTimeText)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.white)
            if os.dndOn {
                Image(systemName: "moon.fill")
                    .font(.system(size: 10))
                    .foregroundColor(.white.opacity(0.85))
            }
            Spacer()
            HStack(spacing: 6) {
                if os.airplaneMode {
                    Image(systemName: "airplane")
                } else {
                    if os.wifiOn { Image(systemName: "wifi") }
                    Image(systemName: "cellularbars")
                }
                if os.bluetoothOn { Image(systemName: "bolt.horizontal.fill").font(.system(size: 10)) }
                HStack(spacing: 3) {
                    Image(systemName: os.isCharging ? "battery.100.bolt" : "battery.75")
                    Text("\(os.batteryLevel)%")
                }
            }
            .font(.system(size: 12, weight: .medium))
            .foregroundColor(.white)
        }
        .padding(.horizontal, 18)
        .padding(.top, topInset)
        .padding(.bottom, 8)
        .background(Color.black.opacity(0.28))
    }
}

struct HomeScreenView: View {
    @EnvironmentObject var os: AndroidOSState
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    var body: some View {
        VStack(spacing: 18) {
            VStack(alignment: .leading, spacing: 4) {
                Text(os.currentDateText)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.white)
                HStack(spacing: 6) {
                    Image(systemName: "sun.max.fill").foregroundColor(.yellow)
                    Text("29°C • Ho Chi Minh City • Android 15")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.white.opacity(0.82))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 22)
            .padding(.top, 16)

            LazyVGrid(columns: columns, spacing: 18) {
                ForEach(os.installedApps) { app in
                    Button(action: { os.openApp(app.id) }) {
                        VStack(spacing: 7) {
                            ZStack {
                                Circle()
                                    .fill(app.tint.opacity(0.24))
                                    .frame(width: 58, height: 58)
                                    .overlay(Circle().stroke(Color.white.opacity(0.2), lineWidth: 1))
                                Image(systemName: app.icon)
                                    .font(.system(size: 24, weight: .semibold))
                                    .foregroundColor(.white)
                            }
                            Text(app.name)
                                .font(.system(size: 11, weight: .medium))
                                .foregroundColor(.white)
                                .lineLimit(1)
                        }
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
            .padding(.horizontal, 18)

            Spacer()

            Button(action: { os.openApp("chrome") }) {
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(os.materialSeed.primary)
                    Text("Search Google or type URL")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundColor(.white.opacity(0.78))
                    Spacer()
                    Image(systemName: "mic.fill")
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding(.horizontal, 18)
                .frame(height: 48)
                .background(Color.black.opacity(0.38))
                .clipShape(Capsule())
                .overlay(Capsule().stroke(Color.white.opacity(0.15), lineWidth: 1))
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.horizontal, 20)

            HStack(spacing: 24) {
                dockButton("chrome", icon: "globe", tint: .blue)
                dockButton("playstore", icon: "bag.fill", tint: .green)
                dockButton("terminal", icon: "terminal.fill", tint: .mint)
                Button(action: {
                    Haptics.light()
                    withAnimation(.spring(response: 0.34, dampingFraction: 0.84)) {
                        os.showAppDrawer = true
                    }
                }) {
                    ZStack {
                        Circle().fill(os.materialSeed.primary.opacity(0.35)).frame(width: 52, height: 52)
                        Image(systemName: "square.grid.3x3.fill")
                            .font(.system(size: 20))
                            .foregroundColor(.white)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            .padding(.bottom, 12)
        }
    }

    private func dockButton(_ id: String, icon: String, tint: Color) -> some View {
        Button(action: { os.openApp(id) }) {
            ZStack {
                Circle().fill(tint.opacity(0.32)).frame(width: 52, height: 52)
                Image(systemName: icon).font(.system(size: 22, weight: .semibold)).foregroundColor(.white)
            }
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct AppDrawerView: View {
    @EnvironmentObject var os: AndroidOSState
    @State private var query = ""
    private let columns = Array(repeating: GridItem(.flexible(), spacing: 14), count: 4)

    var filtered: [AndroidAppItem] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if q.isEmpty { return os.installedApps }
        return os.installedApps.filter { $0.name.lowercased().contains(q) }
    }

    var body: some View {
        VStack(spacing: 14) {
            Capsule().fill(Color.white.opacity(0.35)).frame(width: 42, height: 5).padding(.top, 10)
            HStack {
                Image(systemName: "magnifyingglass").foregroundColor(os.textSecondary)
                TextField("Search apps", text: $query)
                    .foregroundColor(os.textPrimary)
                if !query.isEmpty {
                    Button(action: { query = "" }) {
                        Image(systemName: "xmark.circle.fill").foregroundColor(os.textSecondary)
                    }
                }
            }
            .padding(.horizontal, 14)
            .frame(height: 44)
            .background(os.cardColor)
            .clipShape(Capsule())
            .padding(.horizontal, 18)

            ScrollView {
                LazyVGrid(columns: columns, spacing: 18) {
                    ForEach(filtered) { app in
                        Button(action: { os.openApp(app.id) }) {
                            VStack(spacing: 6) {
                                ZStack {
                                    Circle().fill(app.tint.opacity(0.25)).frame(width: 56, height: 56)
                                    Image(systemName: app.icon).font(.system(size: 22)).foregroundColor(app.tint)
                                }
                                Text(app.name)
                                    .font(.system(size: 11, weight: .medium))
                                    .foregroundColor(os.textPrimary)
                                    .lineLimit(1)
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
                .padding(.horizontal, 18)
                .padding(.top, 6)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(os.surfaceColor.opacity(0.97))
    }
}

struct QuickSettingsShadeView: View {
    @EnvironmentObject var os: AndroidOSState

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Quick Settings")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(os.textPrimary)
                Spacer()
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                        os.showQuickSettings = false
                    }
                }) {
                    Image(systemName: "chevron.up.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(os.textSecondary)
                }
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                qsTile("Wi-Fi", icon: "wifi", isOn: $os.wifiOn)
                qsTile("Bluetooth", icon: "bolt.horizontal.fill", isOn: $os.bluetoothOn)
                qsTile("Dark Mode", icon: "moon.stars.fill", isOn: $os.isDarkMode)
                qsTile("Airplane", icon: "airplane", isOn: $os.airplaneMode)
                qsTile("Flashlight", icon: "flashlight.on.fill", isOn: $os.flashlightOn)
                qsTile("120Hz Smooth", icon: "sparkles", isOn: $os.smoothDisplay120Hz)
            }

            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: "sun.max.fill").foregroundColor(os.materialSeed.primary)
                    Text("Brightness (\(Int(os.brightness * 100))%)")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(os.textPrimary)
                }
                Slider(value: Binding(get: { os.brightness }, set: { os.setBrightness($0) }), in: 0.05...1.0)
                    .accentColor(os.materialSeed.primary)
            }
            .padding(14)
            .background(os.cardColor)
            .cornerRadius(18)

            HStack {
                Button(action: { os.openApp("settings") }) {
                    Label("Settings", systemImage: "gearshape.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(os.textPrimary)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(os.cardColor)
                        .clipShape(Capsule())
                }
                Spacer()
                Button(action: {
                    Haptics.medium()
                    withAnimation {
                        os.showQuickSettings = false
                        os.isLocked = true
                    }
                }) {
                    Label("Lock", systemImage: "lock.fill")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 8)
                        .background(Color.red.opacity(0.8))
                        .clipShape(Capsule())
                }
            }

            Spacer()
        }
        .padding(20)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(os.surfaceColor.opacity(0.98))
    }

    private func qsTile(_ title: String, icon: String, isOn: Binding<Bool>) -> some View {
        Button(action: {
            Haptics.light()
            isOn.wrappedValue.toggle()
        }) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(isOn.wrappedValue ? .white : os.textPrimary)
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(isOn.wrappedValue ? .white : os.textPrimary)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 14)
            .frame(height: 54)
            .background(isOn.wrappedValue ? os.materialSeed.primary : os.cardColor)
            .cornerRadius(24)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

struct RecentAppsView: View {
    @EnvironmentObject var os: AndroidOSState

    var body: some View {
        VStack(spacing: 16) {
            HStack {
                Text("Recent Apps")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                Spacer()
                if !os.recentAppIDs.isEmpty {
                    Button("Clear all") {
                        Haptics.medium()
                        withAnimation {
                            os.recentAppIDs.removeAll()
                            os.activeAppID = nil
                            os.showRecents = false
                        }
                    }
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(os.materialSeed.primary)
                }
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)

            if os.recentAppIDs.isEmpty {
                Spacer()
                Text("No recent apps")
                    .font(.system(size: 15, weight: .medium))
                    .foregroundColor(.white.opacity(0.65))
                Spacer()
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 16) {
                        ForEach(os.recentAppIDs, id: \.self) { id in
                            if let app = os.app(for: id) {
                                VStack(spacing: 12) {
                                    HStack {
                                        Image(systemName: app.icon).foregroundColor(app.tint)
                                        Text(app.name).font(.system(size: 14, weight: .semibold)).foregroundColor(.white)
                                        Spacer()
                                        Button(action: { os.closeRecent(id) }) {
                                            Image(systemName: "xmark.circle.fill").foregroundColor(.white.opacity(0.7))
                                        }
                                    }
                                    Spacer()
                                    Image(systemName: app.icon)
                                        .font(.system(size: 46))
                                        .foregroundColor(app.tint.opacity(0.85))
                                    Spacer()
                                    Text("Tap to resume")
                                        .font(.system(size: 12))
                                        .foregroundColor(.white.opacity(0.6))
                                }
                                .padding(16)
                                .frame(width: 210, height: 320)
                                .background(Color.white.opacity(0.12))
                                .cornerRadius(24)
                                .onTapGesture { os.openApp(id) }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                }
            }
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.black.opacity(0.75))
    }
}

struct NavigationBarView: View {
    @EnvironmentObject var os: AndroidOSState
    let bottomInset: CGFloat

    var body: some View {
        Group {
            if os.useGestureNav {
                HStack(spacing: 34) {
                    Button(action: { os.goBack() }) {
                        Image(systemName: "chevron.left").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.7))
                    }
                    Button(action: { os.goHome() }) {
                        Capsule().fill(Color.white.opacity(0.85)).frame(width: 112, height: 5)
                    }
                    Button(action: {
                        Haptics.light()
                        withAnimation { os.showRecents.toggle() }
                    }) {
                        Image(systemName: "square.on.square").font(.system(size: 13, weight: .semibold)).foregroundColor(.white.opacity(0.7))
                    }
                }
            } else {
                HStack(spacing: 64) {
                    Button(action: { os.goBack() }) {
                        Image(systemName: "arrowtriangle.left.fill").font(.system(size: 16)).foregroundColor(.white)
                    }
                    Button(action: { os.goHome() }) {
                        Circle().stroke(Color.white, lineWidth: 2).frame(width: 16, height: 16)
                    }
                    Button(action: {
                        Haptics.light()
                        withAnimation { os.showRecents.toggle() }
                    }) {
                        RoundedRectangle(cornerRadius: 3).stroke(Color.white, lineWidth: 2).frame(width: 15, height: 15)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 10)
        .padding(.bottom, bottomInset)
        .background(Color.black.opacity(0.35))
    }
}
