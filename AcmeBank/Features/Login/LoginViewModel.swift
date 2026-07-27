import Foundation

/// ViewModel for the sign-in screen.
///
/// Exposes @Published state for username/password/errorMessage so `LoginView`
/// can bind directly. The `onSignIn` closure is the seam through which a
/// future coordinator wires real auth; in PR 1 the app-level caller supplies a
/// no-op stub so the screen is fully exercisable without auth infrastructure.
final class LoginViewModel: ObservableObject {

    // MARK: - Published state

    @Published var username: String = ""
    @Published var password: String = ""
    @Published var errorMessage: String? = nil

    // MARK: - Derived state

    /// True only when both username and password are non-empty.
    var isSignInEnabled: Bool {
        !username.isEmpty && !password.isEmpty
    }

    // MARK: - Coordination seam

    /// Called when the user taps "Sign in" and `isSignInEnabled` is true.
    /// The closure receives the current username and password values.
    /// PR 1: caller supplies a no-op stub; a future auth PR wires the real flow.
    var onSignIn: (String, String) -> Void = { _, _ in }

    // MARK: - Actions

    /// Invoked by the Sign-in button. Guards on `isSignInEnabled`; forwards
    /// credentials to `onSignIn`.
    @MainActor
    func signInTapped() {
        guard isSignInEnabled else { return }
        onSignIn(username, password)
    }
}
