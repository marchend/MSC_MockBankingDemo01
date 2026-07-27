import SwiftUI

/// Root content view — delegates immediately to `LoginView`.
///
/// The `onSignIn` closure is a no-op stub in PR 1; a future auth PR wires real
/// Okta sign-in here (or via a coordinator that replaces this view entirely).
struct ContentView: View {
    var body: some View {
        LoginView(onSignIn: { _, _ in })
    }
}

#Preview {
    ContentView()
}
