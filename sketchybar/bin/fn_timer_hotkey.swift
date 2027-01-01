import ApplicationServices
import Cocoa
import Foundation

private let kVKAnsiT: Int64 = 17
private let timerCLIPath = NSHomeDirectory() + "/.local/bin/timer"

final class HotkeyMonitor {
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var isPromptRunning = false
    private var retryTimer: Timer?
    private var didPromptTrust = false

    func start() {
        if installTap() {
            return
        }

        if !didPromptTrust {
            didPromptTrust = true
            let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
            _ = AXIsProcessTrustedWithOptions(opts)
        }

        retryTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.installTap() {
                self.retryTimer?.invalidate()
                self.retryTimer = nil
            }
        }
    }

    private func installTap() -> Bool {
        let mask = CGEventMask(1 << CGEventType.keyDown.rawValue)
        let selfPtr = Unmanaged.passUnretained(self).toOpaque()

        guard let tap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: mask,
            callback: { _, type, event, refcon -> Unmanaged<CGEvent>? in
                guard let refcon = refcon else {
                    return Unmanaged.passUnretained(event)
                }
                let monitor = Unmanaged<HotkeyMonitor>.fromOpaque(refcon).takeUnretainedValue()
                return monitor.handleEvent(type: type, event: event)
            },
            userInfo: selfPtr
        ) else {
            return false
        }

        eventTap = tap
        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, tap, 0)
        runLoopSource = source
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: tap, enable: true)
        return true
    }

    private func handleEvent(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            if let tap = eventTap {
                CGEvent.tapEnable(tap: tap, enable: true)
            }
            return Unmanaged.passUnretained(event)
        }

        guard type == .keyDown else {
            return Unmanaged.passUnretained(event)
        }

        let keycode = event.getIntegerValueField(.keyboardEventKeycode)
        let flags = event.flags
        let disallowed: CGEventFlags = [.maskCommand, .maskControl, .maskAlternate, .maskShift]

        if keycode == kVKAnsiT,
           flags.contains(.maskSecondaryFn),
           flags.intersection(disallowed).isEmpty
        {
            let isRepeat = event.getIntegerValueField(.keyboardEventAutorepeat)
            if isRepeat == 0 {
                triggerPrompt()
            }
            return nil
        }

        return Unmanaged.passUnretained(event)
    }

    private func triggerPrompt() {
        DispatchQueue.main.async { [weak self] in
            guard let self = self, !self.isPromptRunning else { return }
            self.isPromptRunning = true

            let process = Process()
            process.executableURL = URL(fileURLWithPath: timerCLIPath)
            process.arguments = ["prompt"]
            process.terminationHandler = { [weak self] _ in
                DispatchQueue.main.async {
                    self?.isPromptRunning = false
                }
            }
            do {
                try process.run()
            } catch {
                self.isPromptRunning = false
            }
        }
    }
}

let monitor = HotkeyMonitor()
monitor.start()
CFRunLoopRun()
