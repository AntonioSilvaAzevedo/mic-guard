import CoreAudio
import Foundation

let system = AudioObjectID(kAudioObjectSystemObject)

func address(_ selector: AudioObjectPropertySelector, _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal) -> AudioObjectPropertyAddress {
    AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
}

func defaultInput() -> AudioDeviceID {
    var a = address(kAudioHardwarePropertyDefaultInputDevice)
    var id = AudioDeviceID(0)
    var size = UInt32(MemoryLayout<AudioDeviceID>.size)
    AudioObjectGetPropertyData(system, &a, 0, nil, &size, &id)
    return id
}

func inputs() -> [AudioDeviceID] {
    var a = address(kAudioHardwarePropertyDevices)
    var size: UInt32 = 0
    AudioObjectGetPropertyDataSize(system, &a, 0, nil, &size)
    var ids = [AudioDeviceID](repeating: 0, count: Int(size) / MemoryLayout<AudioDeviceID>.size)
    AudioObjectGetPropertyData(system, &a, 0, nil, &size, &ids)
    return ids.filter { id in
        var s = address(kAudioDevicePropertyStreams, kAudioObjectPropertyScopeInput)
        var streams: UInt32 = 0
        return AudioObjectGetPropertyDataSize(id, &s, 0, nil, &streams) == noErr && streams > 0
    }
}

func setDefaultInput(_ id: AudioDeviceID) -> Bool {
    var a = address(kAudioHardwarePropertyDefaultInputDevice)
    var value = id
    return AudioObjectSetPropertyData(system, &a, 0, nil, UInt32(MemoryLayout<AudioDeviceID>.size), &value) == noErr
}

let arguments = Array(CommandLine.arguments.dropFirst())
switch arguments.first {
case "get":
    print(defaultInput())
case "other":
    guard let other = inputs().first(where: { $0 != defaultInput() }) else { exit(1) }
    print(other)
case "set":
    guard arguments.count == 2, let id = AudioDeviceID(arguments[1]), setDefaultInput(id) else { exit(1) }
default:
    FileHandle.standardError.write("usage: audio-input.swift get | other | set <device-id>\n".data(using: .utf8)!)
    exit(2)
}
