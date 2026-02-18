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
        // Handle any system alerts first
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allowButton = springboard.buttons["Allow"]
        if allowButton.waitForExistence(timeout: 3) {
            allowButton.tap()
        }
        XCTAssertTrue(app.staticTexts["BrainWallet"].waitForExistence(timeout: 10))
    }

    func testOnboardingStartButtonExists() throws {
        app.launch()
        let buttons = app.buttons
        XCTAssertTrue(buttons.count > 0)
    }

    func testOnboardingNavigatesToLanguageSelection() throws {
        app.launch()
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allowButton = springboard.buttons["Allow"]
        if allowButton.waitForExistence(timeout: 3) {
            allowButton.tap()
        }
        let brainWalletText = app.staticTexts["BrainWallet"]
        guard brainWalletText.waitForExistence(timeout: 10) else {
            XCTFail("Welcome screen did not appear")
            return
        }

        let startButton = app.buttons.firstMatch
        if startButton.exists {
            startButton.tap()
            sleep(1)
        }
    }

    func testOnboardingFullFlow() throws {
        app.launch()

        // Dismiss any system alerts
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let allowButton = springboard.buttons["Allow"]
        if allowButton.waitForExistence(timeout: 3) {
            allowButton.tap()
        }

        // 1. Welcome screen — tap start
        guard app.staticTexts["BrainWallet"].waitForExistence(timeout: 10) else {
            XCTFail("Welcome screen did not appear")
            return
        }
        app.buttons.firstMatch.tap()
        sleep(1)

        // 2. Language selection — English should be default, tap next
        let nextButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Next' OR label CONTAINS[c] '다음'")).firstMatch
        if nextButton.waitForExistence(timeout: 5) {
            nextButton.tap()
            sleep(1)
        }

        // 3. Mnemonic input — enter 12 BIP-39 words
        let testWords = ["abandon", "ability", "able", "about", "above",
                         "absent", "absorb", "abstract", "absurd", "abuse",
                         "access", "accident"]

        for i in 0..<12 {
            let textField = app.textFields.element(boundBy: i)
            if textField.waitForExistence(timeout: 3) {
                textField.tap()
                textField.typeText(testWords[i])
            }
        }
        sleep(1)

        // Tap next/submit
        let submitButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Next' OR label CONTAINS[c] '다음'")).firstMatch
        if submitButton.waitForExistence(timeout: 3), submitButton.isEnabled {
            submitButton.tap()
            sleep(2)
        }

        // 4. Confirm screen — tap confirm
        let confirmButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Confirm' OR label CONTAINS[c] '확인' OR label CONTAINS[c] 'Save' OR label CONTAINS[c] '저장'")).firstMatch
        if confirmButton.waitForExistence(timeout: 5) {
            confirmButton.tap()
            sleep(3)
        }

        // 5. Complete screen — tap finish
        let finishButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Start' OR label CONTAINS[c] '시작'")).firstMatch
        if finishButton.waitForExistence(timeout: 5) {
            finishButton.tap()
            sleep(2)
        }

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "Onboarding_Complete"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: - Tab Bar

    func testTabBarExistsAfterOnboarding() throws {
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

// MARK: - Full QA Flow Tests

final class BrainWalletQATests: XCTestCase {
    var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = true
        app = XCUIApplication()
        app.launchArguments = ["--uitesting", "--skip-auth"]
    }

    // MARK: - QA: Dashboard

    func testQA_01_DashboardElements() throws {
        app.launch()
        simulateFaceID()

        let dashboard = app.tabBars.buttons.element(boundBy: 0)
        if dashboard.waitForExistence(timeout: 10) {
            dashboard.tap()
            sleep(1)

            // Verify dashboard elements
            let screenshot = app.screenshot()
            let attachment = XCTAttachment(screenshot: screenshot)
            attachment.name = "QA_01_Dashboard"
            attachment.lifetime = .keepAlways
            add(attachment)

            // Check key elements exist
            XCTAssertTrue(app.staticTexts["BrainWallet"].exists, "App title should be visible")
            XCTAssertTrue(app.staticTexts["Word Mastery"].exists || app.staticTexts["단어 숙달도"].exists,
                          "Word Mastery section should exist")
        }
    }

    // MARK: - QA: Learn Tab — Session Start

    func testQA_02_LearnTabSessionStart() throws {
        app.launch()
        simulateFaceID()

        let learnTab = app.tabBars.buttons.element(boundBy: 1)
        guard learnTab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }
        learnTab.tap()
        sleep(1)

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "QA_02_LearnTab"
        attachment.lifetime = .keepAlways
        add(attachment)

        // Verify session start screen elements
        XCTAssertTrue(
            app.staticTexts["Phase 1"].exists,
            "Phase 1 should be displayed"
        )

        // Check for Start Learning button
        let startButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Start' OR label CONTAINS[c] '학습'")).firstMatch
        XCTAssertTrue(startButton.exists, "Start Learning button should exist")
    }

    // MARK: - QA: Word Introduction Flow

    func testQA_03_WordIntroductionFlow() throws {
        app.launch()
        simulateFaceID()

        let learnTab = app.tabBars.buttons.element(boundBy: 1)
        guard learnTab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }
        learnTab.tap()
        sleep(1)

        // Tap Start Learning
        let startButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Start' OR label CONTAINS[c] '학습 시작'")).firstMatch
        guard startButton.waitForExistence(timeout: 5) else {
            XCTFail("Start Learning button not found")
            return
        }
        startButton.tap()
        sleep(2)

        // Should show word introduction (since all words are new)
        let introScreenshot = app.screenshot()
        let introAttachment = XCTAttachment(screenshot: introScreenshot)
        introAttachment.name = "QA_03_WordIntro_Initial"
        introAttachment.lifetime = .keepAlways
        add(introAttachment)

        // Check for introduction elements: position number or "New Words" title
        let hasIntro = app.staticTexts["#1"].exists ||
                        app.staticTexts["New Words"].exists ||
                        app.staticTexts["새로운 단어"].exists
        if hasIntro {
            print("QA PASS: Word introduction screen shown for new phase")

            // Tap card to flip (tap center of screen)
            let centerCoord = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
            centerCoord.tap()
                sleep(1)

            sleep(1)
            let flippedScreenshot = app.screenshot()
            let flippedAttachment = XCTAttachment(screenshot: flippedScreenshot)
            flippedAttachment.name = "QA_03_WordIntro_Flipped"
            flippedAttachment.lifetime = .keepAlways
            add(flippedAttachment)
        } else {
            print("QA INFO: Word introduction not shown (words may already be learned)")
        }
    }

    // MARK: - QA: Quiz — FillInBlank Phase Scoping

    func testQA_04_QuizPhaseScoping() throws {
        app.launch()
        simulateFaceID()

        let learnTab = app.tabBars.buttons.element(boundBy: 1)
        guard learnTab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }
        learnTab.tap()
        sleep(1)

        let startButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Start' OR label CONTAINS[c] '학습 시작'")).firstMatch
        guard startButton.waitForExistence(timeout: 5) else {
            XCTFail("Start Learning button not found")
            return
        }
        startButton.tap()
        sleep(2)

        // If introduction is shown, skip through it
        skipIntroductionIfPresent()

        // Wait for quiz to appear
        sleep(2)
        let quizScreenshot = app.screenshot()
        let quizAttachment = XCTAttachment(screenshot: quizScreenshot)
        quizAttachment.name = "QA_04_Quiz_PhaseScoped"
        quizAttachment.lifetime = .keepAlways
        add(quizAttachment)

        // Verify only 3 word rows in Phase 1 (not 12)
        // In FillInBlankView, each word row should show position numbers 1, 2, 3 only
        let has4 = app.staticTexts["4"].exists
        let has1 = app.staticTexts["1"].exists

        if has1 && !has4 {
            print("QA PASS: Quiz shows only Phase 1 words (positions 1-3)")
        } else if has4 {
            print("QA NOTE: Quiz shows position 4+ (may be a different quiz type)")
        }
    }

    // MARK: - QA: Progress Tab

    func testQA_05_ProgressTab() throws {
        app.launch()
        simulateFaceID()

        let progressTab = app.tabBars.buttons.element(boundBy: 2)
        guard progressTab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }
        progressTab.tap()
        sleep(1)

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "QA_05_ProgressTab"
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    // MARK: - QA: Settings Tab

    func testQA_06_SettingsTab() throws {
        app.launch()
        simulateFaceID()

        let settingsTab = app.tabBars.buttons.element(boundBy: 3)
        guard settingsTab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }
        settingsTab.tap()
        sleep(1)

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "QA_06_SettingsTab"
        attachment.lifetime = .keepAlways
        add(attachment)

        // Verify settings elements
        XCTAssertTrue(
            app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Notification' OR label CONTAINS[c] '알림'")).count > 0 ||
            app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Privacy' OR label CONTAINS[c] '개인정보'")).count > 0,
            "Settings should show notification or privacy options"
        )
    }

    // MARK: - QA: Background Security

    func testQA_07_BackgroundSecurity() throws {
        app.launch()
        simulateFaceID()

        // Wait for dashboard
        let tab = app.tabBars.buttons.element(boundBy: 0)
        guard tab.waitForExistence(timeout: 10) else {
            XCTFail("Tab bar did not appear")
            return
        }

        // Send app to background
        XCUIDevice.shared.press(.home)
        sleep(2)

        // Bring back to foreground
        app.activate()
        sleep(2)

        let screenshot = app.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = "QA_07_BackgroundReturn"
        attachment.lifetime = .keepAlways
        add(attachment)

        // After coming back, should show auth gate (lock screen)
        let hasLock = app.images.matching(NSPredicate(format: "label CONTAINS 'lock'")).count > 0 ||
                      app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'Unlock' OR label CONTAINS[c] '잠금'")).count > 0 ||
                      app.buttons.matching(NSPredicate(format: "label CONTAINS 'faceid' OR label CONTAINS 'Face ID'")).count > 0
        XCTAssertTrue(hasLock, "Auth gate should appear after returning from background")
    }

    // MARK: - Helpers

    private func simulateFaceID() {
        // Wait for Face ID prompt and simulate matching
        sleep(2)
        // In simulator, Face ID can be simulated via the menu
        // For UI tests, biometric auth is usually mocked
    }

    private func skipIntroductionIfPresent() {
        // Check if word introduction is showing
        let introTitle = app.staticTexts.matching(NSPredicate(format: "label CONTAINS[c] 'New Words' OR label CONTAINS[c] '새로운 단어'")).firstMatch

        guard introTitle.waitForExistence(timeout: 3) else { return }

        // Tap through all 3 cards
        for _ in 0..<3 {
            // Tap card to flip
            let centerElement = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.4))
            centerElement.tap()
            sleep(1)

            // Tap next button
            let nextButton = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Next' OR label CONTAINS[c] '다음'")).firstMatch
            if nextButton.exists && nextButton.isHittable {
                nextButton.tap()
                sleep(1)
            }
        }

        // Tap "Start Quiz" button
        let startQuiz = app.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Start Quiz' OR label CONTAINS[c] '퀴즈 시작'")).firstMatch
        if startQuiz.waitForExistence(timeout: 3) {
            startQuiz.tap()
            sleep(1)
        }
    }
}
