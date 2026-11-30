import XCTest

@MainActor
final class ArcadeUITests: XCTestCase {
    func testThemesGameplayAndPause() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launch()
        for theme in ["studio", "sakura", "cyber"] {
            reveal(app.buttons["theme.\(theme)"], in: app, down: true)
            app.buttons["theme.\(theme)"].tap()
            capture("\(theme)-home", app: app)
            reveal(app.buttons["player.add"], in: app)
            app.buttons["player.add"].tap()
            let name = app.textFields["player.name"]
            XCTAssertTrue(name.waitForExistence(timeout: 5))
            name.tap()
            name.typeText("Arcade tester\n")
            reveal(app.buttons["mode.zen"], in: app)
            app.buttons["mode.zen"].tap()
            reveal(app.buttons["game.start"], in: app)
            app.buttons["game.start"].tap()
            XCTAssertTrue(app.buttons["game.pause"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "tile.")).count, 24)
            XCTAssertTrue(app.buttons["tile.23"].isHittable, "The last row must be reachable in portrait")
            XCTAssertTrue(app.buttons["tile.23"].label.contains("Row 6, column 4"))
            assertPlayableBoard(in: app)
            let target = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "bright target")).firstMatch
            XCTAssertTrue(target.waitForExistence(timeout: 3))
            target.tap()
            capture("\(theme)-game", app: app)
            app.buttons["game.pause"].tap()
            XCTAssertTrue(app.buttons["game.resume"].waitForExistence(timeout: 3))
            capture("\(theme)-pause", app: app)
            app.buttons["game.resume"].tap()
            XCTAssertTrue(app.buttons["game.pause"].waitForExistence(timeout: 3))
            XCUIDevice.shared.orientation = .landscapeLeft
            waitForOrientation(landscape: true, app: app)
            XCTAssertTrue(app.buttons["game.resume"].waitForExistence(timeout: 5), "Reflow must pause the run")
            app.buttons["game.resume"].tap()
            XCTAssertTrue(app.buttons["tile.23"].isHittable, "The last row must be reachable in landscape")
            XCTAssertTrue(app.buttons["tile.23"].label.contains("Row 4, column 6"))
            assertPlayableBoard(in: app)
            capture("\(theme)-landscape", app: app)
            app.buttons["game.pause"].tap()
            app.buttons["game.leave"].tap()
            XCUIDevice.shared.orientation = .portrait
            waitForOrientation(landscape: false, app: app)
        }
    }

    private func assertPlayableBoard(in app: XCUIApplication) {
        let tiles = app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "tile."))
        for tile in tiles.allElementsBoundByIndex {
            let frame = tile.frame
            XCTAssertGreaterThanOrEqual(frame.width, 44, tile.identifier)
            XCTAssertGreaterThanOrEqual(frame.height, 44, tile.identifier)
            XCTAssertTrue(app.frame.contains(frame), "Tile outside the window: \(tile.identifier)")
            XCTAssertTrue(tile.isHittable, tile.identifier)
        }
    }

    private func waitForOrientation(landscape: Bool, app: XCUIApplication) {
        let settled = XCTNSPredicateExpectation(predicate: NSPredicate { _, _ in
            let frame = app.frame
            return landscape ? frame.width > frame.height : frame.height > frame.width
        }, object: nil)
        XCTAssertEqual(XCTWaiter.wait(for: [settled], timeout: 10), .completed)
    }

    private func reveal(_ element: XCUIElement, in app: XCUIApplication, down: Bool = false) {
        for _ in 0..<8 {
            if element.isHittable { return }
            if down { app.swipeDown() } else { app.swipeUp() }
        }
        XCTAssertTrue(element.isHittable)
    }

    private func capture(_ name: String, app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
