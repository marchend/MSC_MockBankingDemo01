import XCTest
@testable import AcmeBank

/// Unit tests for `LoginViewModel`.
///
/// Tests cover:
/// - Button-enabled logic (requires both fields non-empty)
/// - Error-message state (nil by default, settable)
/// - `signInTapped` guard behaviour
/// - `signInTapped` calls `onSignIn` with the correct credentials
final class LoginViewModelTests: XCTestCase {

    // MARK: - isSignInEnabled

    func test_isSignInEnabled_false_whenBothFieldsEmpty() {
        let vm = LoginViewModel()
        // Both start empty by default
        XCTAssertFalse(vm.isSignInEnabled,
                       "Sign-in should be disabled when both fields are empty")
    }

    func test_isSignInEnabled_false_whenUsernameOnlySet() {
        let vm = LoginViewModel()
        vm.username = "user@example.com"
        XCTAssertFalse(vm.isSignInEnabled,
                       "Sign-in should be disabled when only username is set")
    }

    func test_isSignInEnabled_false_whenPasswordOnlySet() {
        let vm = LoginViewModel()
        vm.password = "secret"
        XCTAssertFalse(vm.isSignInEnabled,
                       "Sign-in should be disabled when only password is set")
    }

    func test_isSignInEnabled_true_whenBothFieldsNonEmpty() {
        let vm = LoginViewModel()
        vm.username = "user@example.com"
        vm.password = "secret"
        XCTAssertTrue(vm.isSignInEnabled,
                      "Sign-in should be enabled when both fields are non-empty")
    }

    func test_isSignInEnabled_false_afterClearingUsername() {
        let vm = LoginViewModel()
        vm.username = "user@example.com"
        vm.password = "secret"
        XCTAssertTrue(vm.isSignInEnabled)

        vm.username = ""
        XCTAssertFalse(vm.isSignInEnabled,
                       "Sign-in should be disabled once username is cleared")
    }

    func test_isSignInEnabled_false_afterClearingPassword() {
        let vm = LoginViewModel()
        vm.username = "user@example.com"
        vm.password = "secret"
        XCTAssertTrue(vm.isSignInEnabled)

        vm.password = ""
        XCTAssertFalse(vm.isSignInEnabled,
                       "Sign-in should be disabled once password is cleared")
    }

    // MARK: - errorMessage

    func test_errorMessage_isNilByDefault() {
        let vm = LoginViewModel()
        XCTAssertNil(vm.errorMessage,
                     "errorMessage should be nil on initialisation")
    }

    func test_errorMessage_canBeSet() {
        let vm = LoginViewModel()
        vm.errorMessage = "Invalid credentials"
        XCTAssertEqual(vm.errorMessage, "Invalid credentials")
    }

    func test_errorMessage_canBeCleared() {
        let vm = LoginViewModel()
        vm.errorMessage = "Some error"
        vm.errorMessage = nil
        XCTAssertNil(vm.errorMessage,
                     "errorMessage should be clearable back to nil")
    }

    // MARK: - signInTapped

    func test_signInTapped_doesNotCallOnSignIn_whenFieldsEmpty() async {
        let vm = LoginViewModel()
        var callCount = 0
        vm.onSignIn = { _, _ in callCount += 1 }

        await vm.signInTapped()

        XCTAssertEqual(callCount, 0,
                       "onSignIn should not be called when isSignInEnabled is false")
    }

    func test_signInTapped_callsOnSignIn_whenBothFieldsSet() async {
        let vm = LoginViewModel()
        vm.username = "user@acme.com"
        vm.password = "p@ssw0rd"

        var receivedUser: String?
        var receivedPass: String?
        vm.onSignIn = { user, pass in
            receivedUser = user
            receivedPass = pass
        }

        await vm.signInTapped()

        XCTAssertEqual(receivedUser, "user@acme.com",
                       "onSignIn should forward the username")
        XCTAssertEqual(receivedPass, "p@ssw0rd",
                       "onSignIn should forward the password")
    }

    func test_signInTapped_passesCurrentCredentials() async {
        let vm = LoginViewModel()
        vm.username = "first@acme.com"
        vm.password = "pass1"

        var lastUser = ""
        var lastPass = ""
        vm.onSignIn = { user, pass in
            lastUser = user
            lastPass = pass
        }

        await vm.signInTapped()
        XCTAssertEqual(lastUser, "first@acme.com")
        XCTAssertEqual(lastPass, "pass1")

        // Update credentials and sign in again
        vm.username = "second@acme.com"
        vm.password = "pass2"
        await vm.signInTapped()
        XCTAssertEqual(lastUser, "second@acme.com",
                       "onSignIn should always forward the CURRENT username")
        XCTAssertEqual(lastPass, "pass2",
                       "onSignIn should always forward the CURRENT password")
    }
}
