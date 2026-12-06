import AppKit
import XCTest
@testable import TinyTodo

final class LaunchContextTests: XCTestCase {
    func testLoginItemLaunchIsDetected() {
        let event = openApplicationEvent(
            propData: NSAppleEventDescriptor(enumCode: LaunchContext.loginItemLaunch)
        )
        XCTAssertTrue(LaunchContext.isLoginLaunch(event: event))
    }

    func testManualLaunchIsNotALoginLaunch() {
        XCTAssertFalse(LaunchContext.isLoginLaunch(event: openApplicationEvent(propData: nil)))
        XCTAssertFalse(LaunchContext.isLoginLaunch(event: nil))
    }

    func testNonOpenApplicationEventsAreIgnored() {
        // Even with the marker, a reopen event must not be mistaken for a login launch.
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kCoreEventClass),
            eventID: AEEventID(kAEReopenApplication),
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        event.setParam(
            NSAppleEventDescriptor(enumCode: LaunchContext.loginItemLaunch),
            forKeyword: AEKeyword(keyAEPropData)
        )
        XCTAssertFalse(LaunchContext.isLoginLaunch(event: event))
    }

    private func openApplicationEvent(propData: NSAppleEventDescriptor?) -> NSAppleEventDescriptor {
        let event = NSAppleEventDescriptor(
            eventClass: AEEventClass(kCoreEventClass),
            eventID: AEEventID(kAEOpenApplication),
            targetDescriptor: nil,
            returnID: AEReturnID(kAutoGenerateReturnID),
            transactionID: AETransactionID(kAnyTransactionID)
        )
        if let propData {
            event.setParam(propData, forKeyword: AEKeyword(keyAEPropData))
        }
        return event
    }
}
