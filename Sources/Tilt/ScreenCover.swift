import AppKit

enum CoverStyle: String, CaseIterable {
    case frost, dim
}

/// Click-through windows that frost or dim each covered display.
final class ScreenCover {
    var style = CoverStyle.frost { didSet { apply() } }
    var includeExternalDisplays = false { didSet { rebuild() } }
    /// While the settings panel is open, the cover sits just below it so changes can be seen live.
    var isBelowPanel = false { didSet { windows.forEach { $0.level = level } } }

    private(set) var coverage = 0.0
    private var windows: [NSWindow] = []

    private var level: NSWindow.Level {
        isBelowPanel ? NSWindow.Level(NSWindow.Level.popUpMenu.rawValue - 1) : .screenSaver
    }

    func setCoverage(_ value: Double) {
        guard value != coverage else { return }
        coverage = value
        apply()
    }

    func rebuild() {
        windows.forEach { $0.orderOut(nil) }
        windows = NSScreen.screens
            .filter { includeExternalDisplays || $0.isBuiltIn }
            .map(makeWindow)
        apply()
    }

    private func makeWindow(for screen: NSScreen) -> NSWindow {
        let window = NSWindow(contentRect: screen.frame, styleMask: .borderless, backing: .buffered, defer: false)
        window.isReleasedWhenClosed = false
        window.isOpaque = false
        window.hasShadow = false
        window.ignoresMouseEvents = true
        window.animationBehavior = .none
        window.level = level
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        window.setFrame(screen.frame, display: false)
        return window
    }

    private func apply() {
        for window in windows {
            guard coverage > 0 else {
                window.orderOut(nil)
                continue
            }
            if !window.isVisible { window.orderFrontRegardless() }
            // Dim is blurred too: near-black alone leaves text faintly readable.
            switch style {
            case .frost: window.backgroundColor = NSColor(white: 0.55, alpha: 0.02 + 0.5 * coverage)
            case .dim: window.backgroundColor = NSColor(white: 0, alpha: 0.02 + 0.92 * coverage)
            }
            WindowBlur.set(radius: Int((80 * coverage).rounded()), on: window)
        }
    }
}

/// Variable-radius blur of whatever is behind a window. The public NSVisualEffectView has one fixed
/// radius, so this uses the window-server call that terminal apps use for blurred backgrounds.
enum WindowBlur {
    private typealias MainConnection = @convention(c) () -> Int32
    private typealias SetRadius = @convention(c) (Int32, UInt32, Int32) -> Int32

    private static func symbol<T>(_ name: String, as type: T.Type) -> T? {
        dlsym(UnsafeMutableRawPointer(bitPattern: -2), name).map { unsafeBitCast($0, to: type) }
    }
    private static let connection = symbol("CGSMainConnectionID", as: MainConnection.self)
    private static let setRadius = symbol("CGSSetWindowBackgroundBlurRadius", as: SetRadius.self)

    static var isAvailable: Bool { connection != nil && setRadius != nil }

    static func set(radius: Int, on window: NSWindow) {
        guard let connection, let setRadius, window.windowNumber > 0 else { return }
        _ = setRadius(connection(), UInt32(window.windowNumber), Int32(radius))
    }
}

extension NSScreen {
    var isBuiltIn: Bool {
        guard let id = deviceDescription[NSDeviceDescriptionKey("NSScreenNumber")] as? CGDirectDisplayID else { return false }
        return CGDisplayIsBuiltin(id) != 0
    }
}
