import AppKit
import XCTest
@testable import MDTerm

final class SessionSidebarClickActionTests: XCTestCase {
    func testSingleClickOpensActivePaneImmediately() {
        XCTAssertEqual(
            SessionSidebarClickAction.resolve(clickCount: 1, modifierFlags: []),
            .openActivePane)
    }

    func testCommandClickOpensNewPane() {
        XCTAssertEqual(
            SessionSidebarClickAction.resolve(clickCount: 1, modifierFlags: .command),
            .openNewPane)
    }

    /// With "Open terminals in: New Split", a plain click keeps the panes
    /// already on screen and adds the session beside them.
    func testSingleClickOpensNewPaneWhenSplitPlacementIsChosen() {
        XCTAssertEqual(
            SessionSidebarClickAction.resolve(
                clickCount: 1,
                modifierFlags: [],
                opensInSplit: true),
            .openNewPane)
    }

    /// Command still inverts the default, so replacing the focused pane stays
    /// one modifier away.
    func testCommandClickReplacesActivePaneWhenSplitPlacementIsChosen() {
        XCTAssertEqual(
            SessionSidebarClickAction.resolve(
                clickCount: 1,
                modifierFlags: .command,
                opensInSplit: true),
            .openActivePane)
    }

    func testSecondClickStartsRenameRegardlessOfModifiers() {
        for modifiers: NSEvent.ModifierFlags in [[], .command] {
            XCTAssertEqual(
                SessionSidebarClickAction.resolve(
                    clickCount: 2,
                    modifierFlags: modifiers),
                .rename)
        }
    }
}
