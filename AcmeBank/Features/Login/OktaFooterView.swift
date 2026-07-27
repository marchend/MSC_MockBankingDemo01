import SwiftUI

/// Static "Secured by Okta" footer strip at the bottom of the sign-in screen.
/// Non-interactive.
struct OktaFooterView: View {

    var body: some View {
        HStack(spacing: 6) {
            Text("Secured by")
                .font(.caption)
                .foregroundColor(Color(.systemGray))

            OktaLogoImage(height: 18)
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Secured by Okta")
        .accessibilityAddTraits(.isStaticText)
    }
}

#Preview {
    OktaFooterView()
        .padding()
}
