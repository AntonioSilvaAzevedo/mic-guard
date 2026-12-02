import Foundation

let window = CommandLine.arguments.dropFirst().first.flatMap(Double.init).flatMap { $0 > 0 ? $0 : nil } ?? 5
let monitor = Monitor(window: window)
monitor.start(applyStartupRule: Session.isFirstRunSinceLogin())
RunLoop.main.run()
