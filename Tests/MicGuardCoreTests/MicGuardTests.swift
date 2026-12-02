import Testing
@testable import MicGuardCore

let airPods = InputDevice(id: 10, transport: .bluetooth)

@Test func startupWithBluetoothInputSwitchesToBuiltIn() {
    var guardRule = MicGuard()
    let action = guardRule.handle(.started(defaultInput: airPods, at: 0), builtInAvailable: true)
    #expect(action == .switchToBuiltIn)
}

@Test(arguments: [Transport.builtIn, .usb, .virtual, .other])
func startupWithNonBluetoothInputDoesNothing(transport: Transport) {
    var guardRule = MicGuard()
    let device = InputDevice(id: 20, transport: transport)
    let action = guardRule.handle(.started(defaultInput: device, at: 0), builtInAvailable: true)
    #expect(action == .none)
}

@Test func startupWithBluetoothInputAndNoBuiltInDoesNothing() {
    var guardRule = MicGuard()
    let action = guardRule.handle(.started(defaultInput: airPods, at: 0), builtInAvailable: false)
    #expect(action == .none)
}

@Test func bluetoothBecomingInputRightAfterAppearingSwitchesToBuiltIn() {
    var guardRule = MicGuard()
    _ = guardRule.handle(.deviceAppeared(airPods, at: 100), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 102), builtInAvailable: true)
    #expect(action == .switchToBuiltIn)
}

@Test func bluetoothBecomingInputAfterTheWindowDoesNothing() {
    var guardRule = MicGuard()
    _ = guardRule.handle(.deviceAppeared(airPods, at: 100), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 106), builtInAvailable: true)
    #expect(action == .none)
}

@Test func manualChoiceOfLongConnectedBluetoothDoesNothing() {
    var guardRule = MicGuard()
    let builtIn = InputDevice(id: 1, transport: .builtIn)
    _ = guardRule.handle(.started(defaultInput: builtIn, at: 0), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 600), builtInAvailable: true)
    #expect(action == .none)
}

@Test(arguments: [Transport.usb, .virtual, .builtIn, .other])
func nonBluetoothDeviceBecomingInputRightAfterAppearingDoesNothing(transport: Transport) {
    var guardRule = MicGuard()
    let device = InputDevice(id: 30, transport: transport)
    _ = guardRule.handle(.deviceAppeared(device, at: 100), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(device, at: 101), builtInAvailable: true)
    #expect(action == .none)
}

@Test func reconnectingTheSameHeadphonesSwitchesAgain() {
    var guardRule = MicGuard()
    _ = guardRule.handle(.deviceAppeared(airPods, at: 100), builtInAvailable: true)
    _ = guardRule.handle(.defaultInputChanged(airPods, at: 101), builtInAvailable: true)
    _ = guardRule.handle(.deviceAppeared(airPods, at: 900), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 901), builtInAvailable: true)
    #expect(action == .switchToBuiltIn)
}

@Test func connectionWithoutBuiltInAvailableDoesNothing() {
    var guardRule = MicGuard()
    _ = guardRule.handle(.deviceAppeared(airPods, at: 100), builtInAvailable: false)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 101), builtInAvailable: false)
    #expect(action == .none)
}

@Test func customWindowIsRespected() {
    var guardRule = MicGuard(window: 10)
    _ = guardRule.handle(.deviceAppeared(airPods, at: 100), builtInAvailable: true)
    let action = guardRule.handle(.defaultInputChanged(airPods, at: 108), builtInAvailable: true)
    #expect(action == .switchToBuiltIn)
}

@Test func bluetoothBecomingInputJustBeforeAppearingSwitchesToBuiltIn() {
    var guardRule = MicGuard()
    _ = guardRule.handle(.defaultInputChanged(airPods, at: 100), builtInAvailable: true)
    let action = guardRule.handle(.deviceAppeared(airPods, at: 101), builtInAvailable: true)
    #expect(action == .switchToBuiltIn)
}
