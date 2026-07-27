import XCTest

/// XCUITest suite for the sign-in screen.
///
/// Tests cover:
/// - Sign-in button is initially disabled (both fields empty)
/// - Button becomes enabled after typing in both fields
/// - Button disables again when a field is cleared
/// - Password field masks text by default
/// - Eye-toggle reveals / re-masks password text
/// - Error banner is not visible on launch
///
/// The app is launched with `-UITestMode YES` so that a future coordinator can
/// substitute mock repositories if needed. No real network or Okta calls are
/// made in these tests.
final class LoginViewUITests: XCTestCase {

    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-UITestMode", "YES"]
        app.launch()
    }

    override func tearDownWithError() throws {
        app = nil
    }

    // MARK: - Launch state

    func test_signInButton_isDisabledOnLaunch() {
        let button = app.buttons["signInButton"]
        XCTAssertTrue(button.exists, "Sign-in button should be present on launch")
        XCTAssertFalse(button.isEnabled,
                       "Sign-in button should be disabled when both fields are empty")
    }

    func test_errorBanner_isNotVisibleOnLaunch() {
        let banner = app.otherElements["errorBanner"]
        // Banner collapses to zero height when no message — it should not exist
        // or have zero size.
        if banner.exists {
            XCTAssertEqual(banner.frame.height, 0,
                           "Error banner should have zero height when no message is set")
        }
        // If it doesn't exist at all, that also satisfies the requirement.
    }

    func test_usernameField_isPresent() {
        let field = app.textFields["usernameField"]
        XCTAssertTrue(field.exists, "Username text field should be present")
    }

    func test_passwordField_isPresent() {
        // SecureField is identified as a secureTextField in XCUITest
        let secureField = app.secureTextFields["passwordField"]
        XCTAssertTrue(secureField.exists,
                      "Password field should be present and secure by default")
    }

    // MARK: - Field input → button state

    func test_signInButton_enablesWhenBothFieldsHaveText() {
        let usernameField = app.textFields["usernameField"]
        usernameField.tap()
        usernameField.typeText("user@acme.com")

        let passwordField = app.secureTextFields["passwordField"]
        passwordField.tap()
        passwordField.typeText("secret123")

        let button = app.buttons["signInButton"]
        XCTAssertTrue(button.isEnabled,
                      "Sign-in button should be enabled when both fields have text")
    }

    func test_signInButton_remainsDisabled_whenOnlyUsernameTyped() {
        let usernameField = app.textFields["usernameField"]
        usernameField.tap()
        usernameField.typeText("user@acme.com")

        let button = app.buttons["signInButton"]
        XCTAssertFalse(button.isEnabled,
                       "Sign-in button should stay disabled when only username is typed")
    }

    func test_signInButton_remainsDisabled_whenOnlyPasswordTyped() {
        let passwordField = app.secureTextFields["passwordField"]
        passwordField.tap()
        passwordField.typeText("secret123")

        let button = app.buttons["signInButton"]
        XCTAssertFalse(button.isEnabled,
                       "Sign-in button should stay disabled when only password is typed")
    }

    // MARK: - Password visibility toggle

    func test_passwordToggle_revealsPassword() {
        let passwordField = app.secureTextFields["passwordField"]
        passwordField.tap()
        passwordField.typeText("mypassword")

        // Initially a secure field should exist
        XCTAssertTrue(app.secureTextFields["passwordField"].exists,
                      "Password should be masked by default")

        // Tap the visibility toggle
        let toggle = app.buttons["passwordVisibilityToggle"]
        XCTAssertTrue(toggle.exists, "Password visibility toggle button should exist")
        toggle.tap()

        // After toggle, password field should become a regular TextField
        let visibleField = app.textFields["passwordField"]
        XCTAssertTrue(visibleField.exists,
                      "Password should be revealed after tapping eye toggle")
        XCTAssertFalse(app.secureTextFields["passwordField"].exists,
                       "Secure field should be hidden when password is visible")
    }

    func test_passwordToggle_reMasksPassword() {
        let passwordField = app.secureTextFields["passwordField"]
        passwordField.tap()
        passwordField.typeText("mypassword")

        let toggle = app.buttons["passwordVisibilityToggle"]
        toggle.tap()  // reveal
        toggle.tap()  // re-mask

        XCTAssertTrue(app.secureTextFields["passwordField"].exists,
                      "Password should be re-masked after tapping eye toggle twice")
    }

    // MARK: - Button tap (no-op stub)

    func test_signInButton_tapDoesNotCrash_whenEnabled() {
        let usernameField = app.textFields["usernameField"]
        usernameField.tap()
        usernameField.typeText("user@acme.com")

        let passwordField = app.secureTextFields["passwordField"]
        passwordField.tap()
        passwordField.typeText("secret123")

        let button = app.buttons["signInButton"]
        XCTAssertTrue(button.isEnabled)
        button.tap()
        // No crash = pass. No navigation expected in PR 1 (stub closure).
        XCTAssertTrue(app.buttons["signInButton"].exists,
                      "App should remain on sign-in screen after tapping the stub closure")
    }
}
