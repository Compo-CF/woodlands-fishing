import Foundation

/// `-shot <map|spots|permits|detail|trout>` launch argument, used by the screenshot workflow to open one
/// real screen without the splash, prompts or ads. Always off in Release builds.
enum ScreenshotMode {
    static var screen: String? {
        #if DEBUG
        let args = ProcessInfo.processInfo.arguments
        guard let i = args.firstIndex(of: "-shot"), i + 1 < args.count else { return nil }
        return args[i + 1]
        #else
        return nil
        #endif
    }

    static var isOn: Bool { screen != nil }
}
