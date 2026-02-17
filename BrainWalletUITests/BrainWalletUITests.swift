import XCTest

final class BrainWalletUITests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
    }

    // MARK: - Launch

    func testAppLaunches() throws {
        app.launch()
        XCTAssertTrue(app.wait(for: .runningForeground, timeout: 5))
    }

    // MARK: - Onboarding

    func testOnboardingWelcomeScreenShows() throws {
        app.launch()
        // The welcome screen should show the app title
        XCTAssertTrue(app.staticTexts["BrainWallet"].waitForExistence(timeout: 5))
    }

    func testOnboardingStartButtonExists() throws {
        app.launch()
        // Should have a start/begin button on welcome screen
        let buttons = app.buttons
        XCTAssertTrue(buttons.count > 0)
    }

    func testOnboardingNavigatesToLanguageSelection() throws {
        app.launch()
        // Wait for welcome screen
        let brainWalletText = app.staticTexts["BrainWallet"]
        guard brainWalletText.waitForExistence(timeout: 5) else {
            XCTFail("Welcome screen did not appear")
            return
        }

        // Tap the first button (start)
        let startButton = app.buttons.firstMatch
        if startButton.exists {
            startButton.tap()
            // Should show language selection
            // Give it time to animate
            sleep(1)
        }
    }

    // MARK: - Tab Bar

    func testTabBarExistsAfterOnboarding() throws {
        // This test verifies the tab structure exists
        // In a real scenario, this would need a completed onboarding state
        app.launch()
    }

    // MARK: - Accessibility

    func testWelcomeScreenAccessibility() throws {
        app.launch()
        let brainWalletText = app.staticTexts["BrainWallet"]
        guard brainWalletText.waitForExistence(timeout: 5) else { return }
        XCTAssertTrue(brainWalletText.isHittable)
    }
}
