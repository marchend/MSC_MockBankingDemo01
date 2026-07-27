import SwiftUI

/// Root sign-in screen for Acme Bank.
///
/// Lays out the Okta header branding strip, hex logo, title/subtitle, text
/// fields, inline error banner, Sign-in button, and Okta footer strip.
/// The `onSignIn` closure is wired by the caller (app entry-point in PR 1,
/// coordinator in a future PR); this view is unaware of auth infrastructure.
///
/// Design system rules enforced here:
/// - `.preferredColorScheme(.light)` — screen is always light-mode
/// - Strictly monochrome navy/white palette — no blue/tinted accents
/// - All touch targets ≥ 44×44 pt
/// - All text honours Dynamic Type via `.font(.body)` etc.
struct LoginView: View {

    // MARK: - Initialisation

    /// Closure called by the Sign-in button when `isSignInEnabled` is true.
    /// Default no-op lets SwiftUI previews and unit tests instantiate without
    /// wiring a coordinator.
    var onSignIn: (String, String) -> Void

    init(onSignIn: @escaping (String, String) -> Void = { _, _ in }) {
        self.onSignIn = onSignIn
    }

    // MARK: - ViewModel

    @StateObject private var vm = LoginViewModel()

    // MARK: - Local UI state

    @State private var isPasswordVisible: Bool = false

    // MARK: - Body

    var body: some View {
        VStack(spacing: 0) {

            // ── Top branding strip ────────────────────────────────────────
            OktaHeaderView()

            Spacer(minLength: 32)

            // ── Logo + title ──────────────────────────────────────────────
            VStack(spacing: 12) {
                HexLogoView(size: 80)

                Text("Acme Bank")
                    .font(.title.weight(.bold))
                    .foregroundColor(Color(hex: "#1B2A4A"))
                    .accessibilityIdentifier("loginTitleLabel")

                Text("Sign in to your account")
                    .font(.subheadline)
                    .foregroundColor(Color(.secondaryLabel))
                    .accessibilityIdentifier("loginSubtitleLabel")
            }
            .padding(.horizontal, 24)

            Spacer(minLength: 32)

            // ── Fields ────────────────────────────────────────────────────
            VStack(spacing: 16) {

                // Username field
                TextField("Username or email", text: $vm.username)
                    .keyboardType(.emailAddress)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                    .tint(Color(.label))
                    .padding()
                    .background(Color(.systemBackground))
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .stroke(Color(.separator), lineWidth: 1)
                    )
                    .accessibilityIdentifier("usernameField")

                // Password field with visibility toggle
                HStack(spacing: 0) {
                    Group {
                        if isPasswordVisible {
                            TextField("Password", text: $vm.password)
                                .autocorrectionDisabled()
                                .textInputAutocapitalization(.never)
                                .accessibilityIdentifier("passwordField")
                        } else {
                            SecureField("Password", text: $vm.password)
                                .accessibilityIdentifier("passwordField")
                        }
                    }
                    .tint(Color(.label))
                    .padding(.leading)
                    .padding(.vertical)

                    // Eye toggle — minimum 44×44 tap target
                    Button {
                        isPasswordVisible.toggle()
                    } label: {
                        Image(systemName: isPasswordVisible ? "eye.slash" : "eye")
                            .foregroundColor(Color(.secondaryLabel))
                            .frame(width: 44, height: 44)
                    }
                    .accessibilityIdentifier("passwordVisibilityToggle")
                    .accessibilityLabel(isPasswordVisible ? "Hide password" : "Show password")
                    .padding(.trailing, 4)
                }
                .background(Color(.systemBackground))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color(.separator), lineWidth: 1)
                )
            }
            .padding(.horizontal, 24)

            // ── Inline error banner ───────────────────────────────────────
            AnimatedErrorBanner(message: vm.errorMessage)
                .padding(.horizontal, 24)
                .padding(.top, 12)

            Spacer(minLength: 24)

            // ── Sign-in button ────────────────────────────────────────────
            Button {
                onSignIn(vm.username, vm.password)
            } label: {
                Text("Sign in")
                    .font(.body.weight(.semibold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        vm.isSignInEnabled
                            ? Color(hex: "#1B2A4A")
                            : Color(hex: "#1B2A4A").opacity(0.4)
                    )
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .disabled(!vm.isSignInEnabled)
            .padding(.horizontal, 24)
            .accessibilityIdentifier("signInButton")

            Spacer(minLength: 40)

            // ── Bottom branding strip ─────────────────────────────────────
            OktaFooterView()
                .padding(.bottom, 16)
        }
        .background(Color(.systemGroupedBackground).ignoresSafeArea())
        .preferredColorScheme(.light)
    }
}

// MARK: - Animated error banner wrapper

/// Wraps `InlineErrorBannerView` in an `animation` modifier so the banner
/// fades in/out when `message` changes without affecting the rest of the layout.
private struct AnimatedErrorBanner: View {
    let message: String?

    var body: some View {
        InlineErrorBannerView(message: message)
            .animation(.easeInOut(duration: 0.2), value: message)
    }
}

// MARK: - Preview

#Preview {
    LoginView()
}
