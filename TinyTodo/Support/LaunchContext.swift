import AppKit
import os

/// Tells a login-item launch apart from a launch the user started.
///
/// macOS marks a login launch by putting `kAELaunchedAsLogInItem` (`'lgit'`) in the
/// `keyAEPropData` (`'prdt'`) parameter of the open-application AppleEvent. That event is
/// only current while `applicationDidFinishLaunching` runs, so the answer is captured there
/// and read later from `launchedAtLogin`.
enum LaunchContext {
    /// `kAELaunchedAsLogInItem`; the Carbon constant is not imported into Swift.
    static let loginItemLaunch: OSType = 0x6C_67_69_74 // 'lgit'

    private static let logger = Logger(subsystem: AppInfo.subsystem, category: "launch")

    private(set) static var launchedAtLogin = false

    /// Must run from `applicationDidFinishLaunching`, before the launch event is released.
    static func capture() {
        launchedAtLogin = isLoginLaunch(event: NSAppleEventManager.shared().currentAppleEvent)
        logger.info("launchedAtLogin=\(launchedAtLogin, privacy: .public)")
    }

    static func isLoginLaunch(event: NSAppleEventDescriptor?) -> Bool {
        guard let event,
              event.eventClass == AEEventClass(kCoreEventClass),
              event.eventID == AEEventID(kAEOpenApplication)
        else { return false }
        return event.paramDescriptor(forKeyword: AEKeyword(keyAEPropData))?.enumCodeValue == loginItemLaunch
    }
}
