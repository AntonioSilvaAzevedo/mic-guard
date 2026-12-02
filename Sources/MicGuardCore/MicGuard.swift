public enum Transport: Sendable, Equatable {
    case bluetooth
    case builtIn
    case usb
    case virtual
    case other
}

public struct InputDevice: Sendable, Equatable {
    public let id: UInt32
    public let transport: Transport

    public init(id: UInt32, transport: Transport) {
        self.id = id
        self.transport = transport
    }
}

public enum Event: Sendable, Equatable {
    case started(defaultInput: InputDevice, at: Double)
    case deviceAppeared(InputDevice, at: Double)
    case defaultInputChanged(InputDevice, at: Double)
}

public enum Action: Sendable, Equatable {
    case switchToBuiltIn
    case none
}

public struct MicGuard: Sendable {
    public let window: Double
    private var appearedAt: [UInt32: Double] = [:]
    private var lastDefault: (device: InputDevice, at: Double)?

    public init(window: Double = 5) {
        self.window = window
    }

    public mutating func handle(_ event: Event, builtInAvailable: Bool) -> Action {
        let action = decide(event)
        return builtInAvailable ? action : .none
    }

    private mutating func decide(_ event: Event) -> Action {
        switch event {
        case .started(let defaultInput, let time):
            lastDefault = (defaultInput, time)
            return defaultInput.transport == .bluetooth ? .switchToBuiltIn : .none
        case .deviceAppeared(let device, let time):
            appearedAt[device.id] = time
            guard device.transport == .bluetooth, let last = lastDefault, last.device.id == device.id else { return .none }
            return time - last.at <= window ? .switchToBuiltIn : .none
        case .defaultInputChanged(let device, let time):
            lastDefault = (device, time)
            guard device.transport == .bluetooth, let appeared = appearedAt[device.id] else { return .none }
            return time - appeared <= window ? .switchToBuiltIn : .none
        }
    }
}
