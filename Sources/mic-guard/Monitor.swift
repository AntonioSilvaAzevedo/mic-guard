import CoreAudio
import Foundation
import MicGuardCore

@MainActor
final class Monitor {
    private var rule: MicGuard
    private var knownInputs: Set<AudioDeviceID>

    init(window: Double) {
        rule = MicGuard(window: window)
        knownInputs = Set(Audio.inputDeviceIDs())
    }

    func start() {
        if let current = Audio.defaultInputID() {
            handle(.started(defaultInput: Audio.device(current), at: now()))
        }
        listen(kAudioHardwarePropertyDevices) { $0.inputsChanged() }
        listen(kAudioHardwarePropertyDefaultInputDevice) { $0.defaultInputChanged() }
    }

    private func inputsChanged() {
        let inputs = Set(Audio.inputDeviceIDs())
        let added = inputs.subtracting(knownInputs)
        knownInputs = inputs
        for id in added {
            handle(.deviceAppeared(Audio.device(id), at: now()))
        }
    }

    private func defaultInputChanged() {
        guard let id = Audio.defaultInputID() else { return }
        handle(.defaultInputChanged(Audio.device(id), at: now()))
    }

    private func handle(_ event: Event) {
        let builtIn = Audio.builtInInputID()
        guard rule.handle(event, builtInAvailable: builtIn != nil) == .switchToBuiltIn,
              let builtIn,
              let current = Audio.defaultInputID(),
              current != builtIn else { return }
        let from = Audio.name(of: current)
        let to = Audio.name(of: builtIn)
        Log.write(Audio.setDefaultInput(builtIn) ? "\(from) -> \(to)" : "failed to switch \(from) -> \(to)")
    }

    private func listen(_ selector: AudioObjectPropertySelector, _ handler: @escaping @MainActor @Sendable (Monitor) -> Void) {
        var address = Audio.globalAddress(selector)
        AudioObjectAddPropertyListenerBlock(AudioObjectID(kAudioObjectSystemObject), &address, nil, Self.listener(for: self, handler))
    }

    private nonisolated static func listener(
        for monitor: Monitor,
        _ handler: @escaping @MainActor @Sendable (Monitor) -> Void
    ) -> AudioObjectPropertyListenerBlock {
        { [weak monitor] _, _ in
            DispatchQueue.main.async {
                guard let monitor else { return }
                handler(monitor)
            }
        }
    }

    private func now() -> Double {
        ProcessInfo.processInfo.systemUptime
    }
}
