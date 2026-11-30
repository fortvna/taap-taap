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
            XCTAssertTrue(app.buttons["home.settings"].isHittable)
            XCTAssertFalse(app.buttons["theme.studio"].exists)
            app.buttons["home.settings"].tap()
            app.buttons["theme.\(theme)"].tap()
            app.buttons["settings.done"].tap()
            assertHomeFits(app)
            app.buttons["player.add"].tap()
            let name = app.textFields["player.name"]
            XCTAssertTrue(name.waitForExistence(timeout: 5))
            name.tap()
            name.typeText("\(theme) tester\n")
            XCTAssertTrue(app.staticTexts["player.current"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.staticTexts["player.current"].label, "\(theme) tester")
            if theme == "sakura" {
                app.buttons["player.switch"].tap()
                app.buttons["switch.studio tester"].tap()
                XCTAssertEqual(app.staticTexts["player.current"].label, "studio tester")
            }
            app.buttons["mode.zen"].tap()
            capture("\(theme)-home", app: app)
            app.buttons["game.start"].tap()
            XCTAssertTrue(app.buttons["game.pause"].waitForExistence(timeout: 5))
            XCTAssertEqual(app.buttons.matching(NSPredicate(format: "identifier BEGINSWITH %@", "tile.")).count, 24)
            XCTAssertTrue(app.buttons["tile.23"].isHittable, "The last row must be reachable in portrait")
            XCTAssertTrue(app.buttons["tile.23"].label.contains("Row 6, column 4"))
            let target = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "bright target")).firstMatch
            XCTAssertTrue(target.waitForExistence(timeout: 3))
            target.tap()
            XCTAssertTrue(app.staticTexts["1 taps"].waitForExistence(timeout: 2))
            app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "unlit")).firstMatch.tap()
            XCTAssertTrue(app.staticTexts["FIND YOUR RHYTHM"].waitForExistence(timeout: 2))
            capture("\(theme)-game", app: app)
            assertPlayableBoard(in: app)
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
            assertHomeFits(app)
            XCUIDevice.shared.orientation = .portrait
            waitForOrientation(landscape: false, app: app)
        }
    }

    private func assertPlayableBoard(in app: XCUIApplication) {
        for index in 0..<24 {
            let tile = app.buttons["tile.\(index)"]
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

    private func assertHomeFits(_ app: XCUIApplication) {
        XCTAssertTrue(app.buttons["home.settings"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.scrollViews.firstMatch.exists)
        let ids = ["mode.classic", "mode.rush", "mode.zen", "player.add", "game.start", "home.scores"]
        for id in ids {
            let control = app.buttons[id]
            XCTAssertTrue(app.frame.contains(control.frame), id)
            XCTAssertTrue(control.isHittable, id)
        }
        XCTAssertLessThan(app.buttons["mode.classic"].frame.maxY, app.buttons["player.add"].frame.minY)
    }

    private func capture(_ name: String, app: XCUIApplication) {
        let attachment = XCTAttachment(screenshot: XCUIScreen.main.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
