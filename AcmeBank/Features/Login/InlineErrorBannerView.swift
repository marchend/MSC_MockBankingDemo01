import SwiftUI

/// Reusable inline error banner.
///
/// When `message` is nil or empty the view collapses to zero height (no blank
/// padding left behind). Uses monochrome colours (`.primary`/`.secondary`) per
/// the Acme Bank design system — no red/green semantic colours.
struct InlineErrorBannerView: View {

    let message: String?

    var body: some View {
        if let text = message, !text.isEmpty {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "exclamationmark.triangle")
                    .foregroundColor(.primary)
                    .accessibilityHidden(true)

                Text(text)
                    .font(.footnote)
                    .foregroundColor(.primary)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 0)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(Color(.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
            .transition(.opacity)
            .accessibilityIdentifier("errorBanner")
            .accessibilityElement(children: .combine)
            .accessibilityLabel("Error: \(text)")
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        InlineErrorBannerView(message: "Invalid username or password. Please try again.")
        InlineErrorBannerView(message: nil)
    }
    .padding()
}
