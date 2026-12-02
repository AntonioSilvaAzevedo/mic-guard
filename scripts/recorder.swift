import CoreAudio
import Foundation
setvbuf(stdout, nil, _IOLBF, 0)
let system = AudioObjectID(kAudioObjectSystemObject)
func addr(_ s: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: s, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}
func u32(_ o: AudioObjectID, _ s: AudioObjectPropertySelector) -> UInt32 {
    var a = addr(s); var v: UInt32 = 0; var size = UInt32(4)
    AudioObjectGetPropertyData(o, &a, 0, nil, &size, &v); return v
}
func streams(_ id: AudioDeviceID, _ scope: AudioObjectPropertyScope) -> UInt32 {
    var a = addr(kAudioDevicePropertyStreams, scope); var size: UInt32 = 0
    AudioObjectGetPropertyDataSize(id, &a, 0, nil, &size); return size / 4
}
func name(_ id: AudioDeviceID) -> String {
    var a = addr(kAudioObjectPropertyName); var n: Unmanaged<CFString>?; var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
    AudioObjectGetPropertyData(id, &a, 0, nil, &size, &n); return (n?.takeRetainedValue() as String?) ?? "?"
}
func devices() -> [AudioDeviceID] {
    var a = addr(kAudioHardwarePropertyDevices); var size: UInt32 = 0
    AudioObjectGetPropertyDataSize(system, &a, 0, nil, &size)
    var ids = [AudioDeviceID](repeating: 0, count: Int(size) / 4)
    AudioObjectGetPropertyData(system, &a, 0, nil, &size, &ids); return ids
}
func fourcc(_ v: UInt32) -> String { String(bytes: [24,16,8,0].map { UInt8((v >> $0) & 0xff) }, encoding: .ascii) ?? "\(v)" }
func describe(_ id: AudioDeviceID) -> String { "\(id) \(name(id)) [\(fourcc(u32(id, kAudioDevicePropertyTransportType)))] in=\(streams(id, kAudioObjectPropertyScopeInput)) out=\(streams(id, kAudioObjectPropertyScopeOutput)) alive=\(u32(id, kAudioDevicePropertyDeviceIsAlive))" }
let t0 = Date()
func log(_ s: String) { print(String(format: "%7.3f ", Date().timeIntervalSince(t0)) + s) }
var known = Set(devices())
log("start defaultIn=\(describe(u32(system, kAudioHardwarePropertyDefaultInputDevice))) defaultOut=\(describe(u32(system, kAudioHardwarePropertyDefaultOutputDevice)))")
for d in known { log("  present \(describe(d))") }
var a1 = addr(kAudioHardwarePropertyDevices)
AudioObjectAddPropertyListenerBlock(system, &a1, DispatchQueue.main) { _, _ in
    let now = Set(devices())
    for d in now.subtracting(known) { log("ADDED \(describe(d))") }
    for d in known.subtracting(now) { log("REMOVED \(d)") }
    known = now
}
var a2 = addr(kAudioHardwarePropertyDefaultInputDevice)
AudioObjectAddPropertyListenerBlock(system, &a2, DispatchQueue.main) { _, _ in log("DEFAULT-IN \(describe(u32(system, kAudioHardwarePropertyDefaultInputDevice)))") }
var a3 = addr(kAudioHardwarePropertyDefaultOutputDevice)
AudioObjectAddPropertyListenerBlock(system, &a3, DispatchQueue.main) { _, _ in log("DEFAULT-OUT \(describe(u32(system, kAudioHardwarePropertyDefaultOutputDevice)))") }
RunLoop.main.run()
