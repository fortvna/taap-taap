import XCTest

@MainActor
final class ArcadeUITests: XCTestCase {
    func testThemesGameplayAndPause() throws {
        continueAfterFailure = false
        let app = XCUIApplication()
        XCUIDevice.shared.orientation = .portrait
        defer { XCUIDevice.shared.orientation = .portrait }
        app.launchArguments.append("-fixed-game-clock")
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
            XCTAssertTrue(app.buttons["tile.23"].label.contains("Row 6, column 4"))
            let target = app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "bright target")).firstMatch
            XCTAssertTrue(target.waitForExistence(timeout: 3))
            tapCenter(of: target, in: app)
            XCTAssertTrue(app.staticTexts["1 taps"].waitForExistence(timeout: 2))
            tapCenter(of: app.buttons.matching(NSPredicate(format: "label CONTAINS %@", "unlit")).firstMatch, in: app)
            XCTAssertEqual(app.descendants(matching: .any)["game.feedback"].label, "FIND YOUR RHYTHM")
            capture("\(theme)-game", app: app)
            try assertPlayableBoard(in: app)
            app.buttons["game.pause"].tap()
            XCTAssertTrue(app.buttons["game.resume"].waitForExistence(timeout: 3))
            capture("\(theme)-pause", app: app)
            app.buttons["game.resume"].tap()
            XCTAssertTrue(app.buttons["game.pause"].waitForExistence(timeout: 3))
            XCUIDevice.shared.orientation = .landscapeLeft
            waitForOrientation(landscape: true, app: app)
            XCTAssertTrue(app.buttons["game.resume"].waitForExistence(timeout: 5), "Reflow must pause the run")
            app.buttons["game.resume"].tap()
            XCTAssertTrue(app.buttons["tile.23"].label.contains("Row 4, column 6"))
            try assertPlayableBoard(in: app)
            capture("\(theme)-landscape", app: app)
            app.buttons["game.pause"].tap()
            app.buttons["game.leave"].tap()
            assertHomeFits(app)
            XCUIDevice.shared.orientation = .portrait
            waitForOrientation(landscape: false, app: app)
        }
    }

    private func assertPlayableBoard(in app: XCUIApplication) throws {
        // Check every touch target, then exercise the bottom row using screen coordinates.
        let board = try app.descendants(matching: .any)["game.board"].snapshot()
        let tiles = board.children.filter { $0.identifier.hasPrefix("tile.") }
        XCTAssertEqual(tiles.count, 24)
        let window = app.frame
        for tile in tiles {
            let frame = tile.frame
            XCTAssertGreaterThanOrEqual(frame.width, 44, tile.identifier)
            XCTAssertGreaterThanOrEqual(frame.height, 44, tile.identifier)
            XCTAssertTrue(window.contains(frame), "Tile outside the window: \(tile.identifier)")
        }
        let feedback = app.descendants(matching: .any)["game.feedback"]
        let previous = feedback.value as? String
        XCTAssertNotNil(previous)
        tapCenter(of: app.buttons["tile.23"], in: app)
        XCTAssertNotEqual(feedback.value as? String, previous, "The last tile must receive a physical tap")
    }

    private func tapCenter(of element: XCUIElement, in app: XCUIApplication) {
        let frame = element.frame
        let window = app.frame
        let point = CGPoint(x: frame.midX, y: frame.midY)
        XCTAssertTrue(window.contains(point), "Touch target outside the window: \(frame)")
        app.coordinate(withNormalizedOffset: .zero)
            .withOffset(CGVector(dx: point.x - window.minX, dy: point.y - window.minY)).tap()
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
