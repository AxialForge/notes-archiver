import AppKit
import SwiftUI
import UserNotifications

@main
struct NotesArchiverApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuPanel(openArchive: delegate.openWindow).environment(delegate.model)
        } label: {
            MenuBarLabel(model: delegate.model)
        }
        .menuBarExtraStyle(.window)
        .commands {
            CommandGroup(replacing: .newItem) {
                Button("Open Archive", action: delegate.openWindow).keyboardShortcut("0")
                CheckNowCommand(model: delegate.model)
                LockCommand(model: delegate.model)
            }
            CommandGroup(replacing: .appSettings) {
                Button("Settings…") { delegate.show(.settings) }.keyboardShortcut(",")
            }
            CommandGroup(replacing: .help) {
                Link("Notes Archiver Guide", destination: URL(string: "https://github.com/AxialForge/notes-archiver/blob/main/docs/Guide.md")!)
                // The app never goes online by itself, so it cannot tell when there is a new version.
                Link("Look for a New Version", destination: URL(string: "https://github.com/AxialForge/notes-archiver/releases/latest")!)
                Button("Licenses") { if let file = Bundle.main.url(forResource: "Licenses", withExtension: "txt") { NSWorkspace.shared.open(file) } }
            }
            CommandGroup(before: .sidebar) {
                ForEach(Array(AppModel.Section.allCases.dropLast().enumerated()), id: \.element) { n, section in
                    Button(section.rawValue) { delegate.show(section) }.keyboardShortcut(KeyEquivalent(Character("\(n + 1)")))
                }
                Divider()
            }
        }
    }
}

private struct MenuBarLabel: View {
    let model: AppModel
    var body: some View {
        Image(systemName: model.needsAttention ? "exclamationmark.triangle" : model.settings.isPaused ? "pause.circle" : "note.text")
            .accessibilityLabel(model.needsAttention ? "Notes Archiver, needs attention" : model.settings.isPaused ? "Notes Archiver, paused" : "Notes Archiver")
    }
}

private struct CheckNowCommand: View {
    let model: AppModel
    var body: some View {
        Button("Check Now") { Task { await model.check() } }
            .keyboardShortcut("r").disabled(model.isChecking || model.phase != .ready)
    }
}

private struct LockCommand: View {
    let model: AppModel
    var body: some View {
        Button("Lock Archive") { model.lock.lockNow() }
            .keyboardShortcut("l").disabled(model.lock.isLocked || model.phase != .ready)
    }
}

/// Keeps the app running in the menu bar. The window is made here, not by SwiftUI,
/// so that starting at login does not open it.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate, NSWindowDelegate, @preconcurrency UNUserNotificationCenterDelegate {
    let model = AppModel()
    private var window: NSWindow?
    private var timer: Timer?

    func show(_ section: AppModel.Section) {
        if !model.lock.isLocked { model.section = section }
        openWindow()
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        model.settings.theme.apply()
        OpenedFiles.removeAll()
        UNUserNotificationCenter.current().delegate = self
        Reminder.register()

        // The same question at launch, on wake and on a timer: is a check overdue?
        NSWorkspace.shared.notificationCenter.addObserver(self, selector: #selector(didWake), name: NSWorkspace.didWakeNotification, object: nil)
        let leaving = #selector(didLeaveMac)
        for name in [NSWorkspace.willSleepNotification, NSWorkspace.sessionDidResignActiveNotification] {
            NSWorkspace.shared.notificationCenter.addObserver(self, selector: leaving, name: name, object: nil)
        }
        DistributedNotificationCenter.default().addObserver(self, selector: leaving, name: Notification.Name("com.apple.screenIsLocked"), object: nil)
        NSEvent.addLocalMonitorForEvents(matching: [.keyDown, .leftMouseDown, .rightMouseDown, .scrollWheel, .mouseMoved]) { [model] event in
            model.lock.noteUse()
            return event
        }
        let timer = Timer(timeInterval: 30, repeats: true) { [model] _ in Task { @MainActor in await model.checkIfDue(trigger: "timer") } }
        timer.tolerance = 10
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer

        let event = NSAppleEventManager.shared().currentAppleEvent
        let atLogin = event?.paramDescriptor(forKeyword: keyAEPropData)?.enumCodeValue == keyAELaunchedAsLogInItem
        if atLogin || LaunchOptions.current.startsInBackground {
            Task {
                await model.start()
                // Without an archive there is nothing to do in the background.
                if model.phase == .setup { openWindow() }
                await model.checkIfDue(trigger: "launch")
            }
        } else {
            openWindow()
            Task {
                await model.start()
                await model.checkIfDue(trigger: "launch")
            }
        }
    }

    @objc private func didLeaveMac() { model.lock.handle(.leftMac) }
    @objc private func didWake() { Task { await model.checkIfDue(trigger: "wake") } }

    /// Quitting in the middle would leave an unencrypted, half-written folder behind.
    func applicationShouldTerminate(_ sender: NSApplication) -> NSApplication.TerminateReply {
        let backup = model.backup, restore = model.latestRestore
        guard backup.isRunning || restore?.isRunning == true else { return .terminateNow }
        backup.cancel()
        restore?.cancel()
        Task {
            while backup.isRunning || restore?.isRunning == true { try? await Task.sleep(for: .milliseconds(50)) }
            sender.reply(toApplicationShouldTerminate: true)
        }
        return .terminateLater
    }

    func applicationWillTerminate(_ notification: Notification) { OpenedFiles.removeAll() }

    // MARK: The window

    func openWindow() {
        let window = window ?? makeWindow()
        self.window = window
        NSApp.setActivationPolicy(.regular)
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
        Task { await model.windowOpened() }
    }

    private func makeWindow() -> NSWindow {
        let host = NSHostingController(rootView: RootView().environment(model).frame(minWidth: 900, minHeight: 560))
        host.sceneBridgingOptions = [.toolbars, .title]
        host.sizingOptions = [.minSize]
        let window = NSWindow(contentViewController: host)
        window.title = "Notes Archiver"
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable, .fullSizeContentView]
        window.toolbarStyle = .unified
        window.isReleasedWhenClosed = false
        window.isRestorable = false // macOS would save a picture of the notes
        window.acceptsMouseMovedEvents = true // moving over the window counts as using it
        window.delegate = self
        window.setContentSize(NSSize(width: 1200, height: 820))
        window.center()
        window.setFrameAutosaveName("main")
        return window
    }

    /// Closing the window leaves only the menu bar item. Checks go on.
    func windowWillClose(_ notification: Notification) {
        model.windowClosed()
        OpenedFiles.removeAll()
        NSApp.setActivationPolicy(.accessory)
    }

    /// By default an open sheet refuses to let the app quit, which also blocks a restart.
    func windowWillBeginSheet(_ notification: Notification) {
        Task { window?.attachedSheet?.preventsApplicationTerminationWhenModal = false }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        openWindow()
        return false
    }

    // MARK: The reminder's buttons

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification) async -> UNNotificationPresentationOptions { [.banner, .list, .sound] }

    func userNotificationCenter(_ center: UNUserNotificationCenter, didReceive response: UNNotificationResponse) async {
        await model.start()
        switch response.actionIdentifier {
        case Reminder.run: await model.check(trigger: "reminder")
        case Reminder.snooze: await model.remindTomorrow()
        case UNNotificationDefaultActionIdentifier: openWindow()
        default: break
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        ZStack {
            switch model.phase {
            case .starting: ProgressView()
            case .setup: SetupView()
            case .recovery(let key): RecoveryKeyView(key: key)
            case .needsKey: EnterKeyView()
            case .failed(let text): ContentUnavailableView("The archive could not be opened", systemImage: "exclamationmark.triangle", description: Text(text))
            // The content is taken away, not covered.
            case .ready: if model.lock.isLocked { LockView() } else { MainView() }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        // Also reachable from setup, on a new Mac.
        .sheet(item: Bindable(model).restore) { RestoreView(restore: $0) }
    }
}

struct MainView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        NavigationSplitView {
            SidebarView().navigationSplitViewColumnWidth(min: 190, ideal: 210, max: 280)
        } detail: {
            switch model.section {
            case .home: HomeView()
            case .notes: NotesView()
            case .memos: MemosView()
            case .backup: BackupView()
            case .settings: SettingsView()
            }
        }
        .toolbar {
            // On every screen, so the window's top keeps one height.
            ToolbarItemGroup(placement: .primaryAction) {
                Button { Task { await model.check() } } label: {
                    if model.isChecking { ProgressView().controlSize(.small) } else { Label("Check Now", systemImage: "arrow.clockwise") }
                }
                .disabled(model.isChecking).help(model.isChecking ? "Checking for changes" : "Check for changes now")
                Button("Lock", systemImage: "lock") { model.lock.lockNow() }.help("Lock the archive")
            }
        }
        .alert("The file could not be opened", isPresented: $model.openProblem.isPresent) {} message: { Text(model.openProblem ?? "") }
    }
}

/// Something loaded for a sheet or popover. Passing it as the `item` hands the content
/// its value. With `isPresented` the content can be built from the old, empty one.
struct Loaded<Value>: Identifiable {
    let id = UUID()
    let value: Value
}

extension Optional {
    var isPresent: Bool {
        get { self != nil }
        set { if !newValue { self = nil } }
    }
}

struct SidebarView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        @Bindable var model = model
        List(selection: $model.sidebar) {
            ForEach(AppModel.Section.allCases) { Label($0.rawValue, systemImage: $0.symbol).tag(AppModel.SidebarItem.section($0)) }
            let tree = model.folders
            if !tree.isEmpty {
                ForEach(tree, id: \.account) { group in
                    Section(group.account) {
                        ForEach(group.folders, id: \.self) { f in
                            // "Trips / Norway" is shown as Norway, one step in.
                            let parts = f.components(separatedBy: " / ")
                            Label(parts.last ?? f, systemImage: "folder").padding(.leading, CGFloat(parts.count - 1) * 12).tag(AppModel.SidebarItem.folder(account: group.account, f)).help(f)
                        }
                    }
                }
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) { CheckStatusView() }
    }
}

struct CheckStatusView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Divider().padding(.bottom, 6)
            Text("Archived through").fontWeight(.semibold)
            Text(model.status?.archivedThrough.map(Format.moment) ?? "Never checked")
            NextCheckText(prefix: "Next check ").foregroundStyle(.secondary)
            if model.checkProblem != nil { Text("The last check failed. See Home.").foregroundStyle(Palette.warningText) }
            else if let waiting = model.waitingFiles { Text(waiting).foregroundStyle(Palette.warningText) }
        }
        .font(.callout).padding(.horizontal, 16).padding(.bottom, 14).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// "in 12 min", kept current.
struct NextCheckText: View {
    let prefix: String
    @Environment(AppModel.self) private var model

    var body: some View {
        TimelineView(.periodic(from: .now, by: 15)) { context in
            let text = model.nextCheckText(now: context.date)
            Text(prefix.isEmpty ? text.prefix(1).uppercased() + text.dropFirst() : prefix + text)
        }
    }
}
