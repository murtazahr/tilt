import AppKit
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSPopoverDelegate {
    private let model = TiltModel()
    private let popover = NSPopover()
    private var statusItem: NSStatusItem!
    private var hotKey: HotKey?
    private var observers = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.target = self
        statusItem.button?.action = #selector(togglePanel)

        popover.delegate = self
        popover.contentViewController = NSHostingController(rootView: PanelView(model: model))

        hotKey = HotKey { [weak self] in self?.model.isEnabled.toggle() }

        model.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.updateIcon() }
            .store(in: &observers)
        updateIcon()

        if !UserDefaults.standard.bool(forKey: "hasLaunched") {
            UserDefaults.standard.set(true, forKey: "hasLaunched")
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in self?.showPanel() }
        }
    }

    /// Opening the app again from Finder or Spotlight shows the panel.
    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        showPanel()
        return false
    }

    @objc private func togglePanel() {
        popover.isShown ? popover.performClose(nil) : showPanel(staysOpen: false)
    }

    /// When the app opens the panel itself, another app can take focus back straight away,
    /// which would close a transient popover before anyone sees it.
    private func showPanel(staysOpen: Bool = true) {
        guard let button = statusItem.button, !popover.isShown else { return }
        popover.behavior = staysOpen ? .semitransient : .transient
        model.cover.isBelowPanel = true
        NSApp.activate(ignoringOtherApps: true)
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.level = .popUpMenu
        popover.contentViewController?.view.window?.makeKey()
    }

    func popoverDidClose(_ notification: Notification) {
        model.cover.isBelowPanel = false
    }

    private func updateIcon() {
        let (name, label): (String, String)
        if model.angle == nil {
            (name, label) = ("exclamationmark.triangle", "Tilt: no hinge sensor")
        } else if !model.isEnabled {
            (name, label) = ("eye.slash", "Tilt: off")
        } else {
            (name, label) = ("laptopcomputer", "Tilt: on")
        }
        guard statusItem.button?.toolTip != label else { return }
        statusItem.button?.image = NSImage(systemSymbolName: name, accessibilityDescription: label)
        statusItem.button?.toolTip = label
    }
}
