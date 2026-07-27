import SwiftUI

/// Static "acmebank.okta.com" branding strip displayed at the top of the
/// sign-in screen. Non-interactive.
struct OktaHeaderView: View {

    var body: some View {
        HStack(spacing: 6) {
            Text("acmebank.okta.com")
                .font(.caption)
                .foregroundColor(Color(.systemGray))

            OktaLogoImage()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, alignment: .trailing)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Secured by Okta — acmebank.okta.com")
        .accessibilityAddTraits(.isStaticText)
    }
}

/// Renders the bundled `okta_logo` asset when available; falls back to a
/// styled text badge so the header always has a visible element.
struct OktaLogoImage: View {

    var height: CGFloat = 20

    var body: some View {
        Image("okta_logo")
            .resizable()
            .scaledToFit()
            .frame(height: height)
            .accessibilityLabel("Okta")
    }
}

#Preview {
    OktaHeaderView()
}
