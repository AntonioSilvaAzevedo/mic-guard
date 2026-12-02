import Foundation

let window = CommandLine.arguments.dropFirst().first.flatMap(Double.init) ?? 5
let monitor = Monitor(window: window)
monitor.start()
RunLoop.main.run()
