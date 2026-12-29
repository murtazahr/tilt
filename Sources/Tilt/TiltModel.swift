import AppKit
import ServiceManagement
import TiltCore

final class TiltModel: ObservableObject {
    @Published private(set) var angle: Double?
    @Published private(set) var isPreviewing = false
    @Published private(set) var loginItemError: String?
    @Published private(set) var opensAtLogin = SMAppService.mainApp.status == .enabled

    @Published var isEnabled: Bool { didSet { defaults.set(isEnabled, forKey: "enabled"); retarget() } }
    @Published var privateAngle: Double { didSet { defaults.set(privateAngle, forKey: "privateAngle"); retarget() } }
    @Published var style: CoverStyle { didSet { defaults.set(style.rawValue, forKey: "style"); cover.style = style } }
    @Published var includeExternalDisplays: Bool {
        didSet {
            defaults.set(includeExternalDisplays, forKey: "externalDisplays")
            cover.includeExternalDisplays = includeExternalDisplays
        }
    }

    let cover = ScreenCover()
    var curve: PrivacyCurve { PrivacyCurve(privateAngle: privateAngle) }
    /// Where the screen is heading for the current angle: 0 clear, 1 private.
    var targetCoverage: Double {
        if isPreviewing { return 1 }
        guard isEnabled, let angle else { return 0 }
        return curve.coverage(at: angle)
    }

    private let defaults = UserDefaults.standard
    private let sensor = LidSensor()
    private var smoother = Smoother()
    private var pollTimer: Timer?
    private var animationTimer: Timer?
    private var lastMovement = Date.distantPast
    private var lastFrame = Date()

    init() {
        defaults.register(defaults: ["enabled": true, "privateAngle": 60.0, "style": CoverStyle.frost.rawValue])
        isEnabled = defaults.bool(forKey: "enabled")
        privateAngle = PrivacyCurve(privateAngle: defaults.double(forKey: "privateAngle")).privateAngle
        style = CoverStyle(rawValue: defaults.string(forKey: "style") ?? "") ?? .frost
        includeExternalDisplays = defaults.bool(forKey: "externalDisplays")
        cover.style = style
        cover.includeExternalDisplays = includeExternalDisplays
        cover.rebuild()

        NotificationCenter.default.addObserver(forName: NSApplication.didChangeScreenParametersNotification,
                                               object: nil, queue: .main) { [weak self] _ in self?.cover.rebuild() }
        poll()
    }

    func useCurrentAngle() {
        if let angle { privateAngle = PrivacyCurve(privateAngle: angle).privateAngle }
    }

    func preview() {
        guard !isPreviewing else { return }
        isPreviewing = true
        retarget()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
            self?.isPreviewing = false
            self?.retarget()
        }
    }

    func setOpensAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginItemError = nil
        } catch {
            loginItemError = error.localizedDescription
        }
        opensAtLogin = SMAppService.mainApp.status == .enabled
    }

    /// Checks five times a second while the lid is still, and thirty while it's moving.
    private func poll() {
        // `-simulateAngle 60` on the command line stands in for the sensor when testing.
        let reading = defaults.object(forKey: "simulateAngle") != nil
            ? defaults.double(forKey: "simulateAngle") : sensor.readAngle()
        if reading != angle {
            lastMovement = Date()
            angle = reading
            retarget()
        }
        let interval = Date().timeIntervalSince(lastMovement) < 2 ? 1.0 / 30 : 0.2
        let timer = Timer(timeInterval: interval, repeats: false) { [weak self] _ in self?.poll() }
        timer.tolerance = interval / 5
        RunLoop.main.add(timer, forMode: .common)
        pollTimer = timer
    }

    private func retarget() {
        smoother.target = targetCoverage
        guard !smoother.isSettled, animationTimer == nil else { return }
        lastFrame = Date()
        let timer = Timer(timeInterval: 1.0 / 60, repeats: true) { [weak self] _ in self?.animate() }
        RunLoop.main.add(timer, forMode: .common)
        animationTimer = timer
    }

    private func animate() {
        let now = Date()
        smoother.step(dt: now.timeIntervalSince(lastFrame))
        lastFrame = now
        cover.setCoverage(smoother.value)
        if smoother.isSettled {
            animationTimer?.invalidate()
            animationTimer = nil
        }
    }
}
