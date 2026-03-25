import SwiftUI
import AppKit

@main
struct ClipBoardApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    init() {
        // Set accessory mode BEFORE any window appears to prevent flash
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        // Use a Window with default visibility of hidden to prevent any flash
        Settings {
            EmptyView()
        }
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem!
    var popover: NSPopover!
    var clipboardManager = ClipboardManager.shared
    var eventMonitor: Any?

    func applicationWillFinishLaunching(_ notification: Notification) {
        // Ensure accessory policy is set as early as possible
        NSApp.setActivationPolicy(.accessory)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        // Close any windows that SwiftUI may have created
        for window in NSApp.windows {
            window.close()
        }

        // Create the status bar item
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)

        if let button = statusItem.button {
            button.image = createMenuBarIcon()
            button.image?.isTemplate = true  // Adapts to light/dark menu bar automatically
            button.action = #selector(togglePopover)
            button.target = self
        }

        // Create the popover
        popover = NSPopover()
        popover.contentSize = NSSize(width: 380, height: 500)
        popover.behavior = .transient
        popover.animates = true
        popover.contentViewController = NSHostingController(rootView: ClipboardContentView())

        // Setup global hotkey: Cmd+Shift+V
        NSEvent.addGlobalMonitorForEvents(matching: .keyDown) { [weak self] event in
            if event.modifierFlags.contains([.command, .shift]) && event.keyCode == 9 { // V key
                DispatchQueue.main.async {
                    self?.showPopover()
                }
            }
        }

        // Monitor for clicks outside the popover
        eventMonitor = NSEvent.addGlobalMonitorForEvents(matching: [.leftMouseDown, .rightMouseDown]) { [weak self] _ in
            if let popover = self?.popover, popover.isShown {
                popover.performClose(nil)
            }
        }

        // Start monitoring clipboard
        clipboardManager.startMonitoring()
    }

    @objc func togglePopover() {
        if let popover = popover {
            if popover.isShown {
                popover.performClose(nil)
            } else {
                showPopover()
            }
        }
    }

    /// Creates a custom PasteFlow menu bar icon
    /// Clean clipboard shape with a small down-arrow indicating "paste flow"
    func createMenuBarIcon() -> NSImage {
        let size: CGFloat = 18
        let image = NSImage(size: NSSize(width: size, height: size))

        image.lockFocus()

        let lw: CGFloat = 1.35  // line weight

        // === Clipboard board (rounded rect) ===
        // Centered, takes most of the space
        let boardRect = NSRect(x: 3, y: 1, width: 12, height: 14)
        let boardPath = NSBezierPath(roundedRect: boardRect, xRadius: 1.8, yRadius: 1.8)
        NSColor.black.setStroke()
        boardPath.lineWidth = lw
        boardPath.stroke()

        // === Clip tab at top center ===
        let tabRect = NSRect(x: 6, y: 13.5, width: 6, height: 3)
        let tabPath = NSBezierPath(roundedRect: tabRect, xRadius: 1.2, yRadius: 1.2)
        NSColor.black.setFill()
        NSColor.black.setStroke()
        tabPath.lineWidth = lw
        tabPath.fill()
        tabPath.stroke()

        // === Down arrow inside clipboard (the "flow") ===
        // Vertical stem
        let stem = NSBezierPath()
        stem.move(to: NSPoint(x: 9, y: 11.5))
        stem.line(to: NSPoint(x: 9, y: 4.5))
        NSColor.black.setStroke()
        stem.lineWidth = 1.5
        stem.lineCapStyle = .round
        stem.stroke()

        // Arrow head (chevron)
        let chevron = NSBezierPath()
        chevron.move(to: NSPoint(x: 6.5, y: 6.5))
        chevron.line(to: NSPoint(x: 9, y: 4))
        chevron.line(to: NSPoint(x: 11.5, y: 6.5))
        NSColor.black.setStroke()
        chevron.lineWidth = 1.5
        chevron.lineCapStyle = .round
        chevron.lineJoinStyle = .round
        chevron.stroke()

        image.unlockFocus()
        image.accessibilityDescription = "PasteFlow"
        return image
    }

    func showPopover() {
        if let button = statusItem.button {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            // Use modern API if available
            if #available(macOS 14.0, *) {
                NSApp.activate()
            } else {
                NSApp.activate(ignoringOtherApps: true)
            }
        }
    }
}
