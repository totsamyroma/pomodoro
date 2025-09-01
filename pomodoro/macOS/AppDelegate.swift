// macOS/AppDelegate.swift
import Cocoa
import SwiftUI
import Combine

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Hide dock icon (optional)
        NSApp.setActivationPolicy(.accessory)

        // Create the status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "⏱︎"
        statusItem.button?.action = #selector(togglePopover(_:))

        // Create the SwiftUI view for the popover
        let store = TimerStore()
        let contentView = ContentView().environmentObject(store)

        popover = NSPopover()
        popover.contentSize = NSSize(width: 280, height: 200)
        popover.behavior = .transient
        popover.contentViewController = NSHostingController(rootView: contentView)

        // Update the menu bar title every tick
        store.$tick.sink { [weak self] _ in
            guard let self = self else { return }
            let remaining = store.state.remaining
            let mm = Int(remaining) / 60
            let ss = Int(remaining) % 60
            self.statusItem.button?.title = String(format: "⏱ %02d:%02d", mm, ss)
        }.store(in: &cancellables)
    }

    @objc func togglePopover(_ sender: AnyObject?) {
        if popover.isShown {
            popover.performClose(sender)
        } else if let button = statusItem.button {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
