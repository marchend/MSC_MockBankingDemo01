# Bootstrap Plan — AcmeBank iOS App

## In scope (this PR)

### Project name + tech stack decisions
- **App name:** AcmeBank
- **Platform:** iOS 17+, Swift 5.10
- **UI Framework:** SwiftUI (`@main struct AcmeBankApp: App`)
- **Project file mechanism:** XcodeGen (`project.yml`) — no hand-crafted `.xcodeproj`
- **Test framework:** XCTest (unit tests only for bootstrap)
- **Minimum Xcode:** 16.0
- **Bundle ID:** `com.acmebank.mobile`

### Directory structure (bootstrap only)

```
.
├── project.yml                    # XcodeGen declarative project spec
├── setup.sh                       # One-shot clone → Xcode setup script
├── .gitignore                     # iOS/XcodeGen standard ignore rules
├── bootstrap_plan.md
├── CLAUDE.md
├── AGENT.md
├── AcmeBank/
│   ├── App/
│   │   └── AcmeBankApp.swift      # @main entry point (WindowGroup + ContentView)
│   ├── ContentView.swift          # Placeholder "AcmeBank" screen
│   ├── AcmeBank.entitlements      # Keychain access group stub
│   ├── PrivacyInfo.xcprivacy      # Required-reason API privacy manifest
│   └── Resources/
│       └── Assets.xcassets/
│           ├── Contents.json
│           └── AppIcon.appiconset/
│               └── Contents.json
└── AcmeBankTests/
    └── AcmeBankTests.swift        # ONE trivial test (ContentView initializes)
```

### Files this PR creates
All files above. Each directly supports the Hello World build.

### How to run locally
```bash
git clone <repo>
cd <repo>
./setup.sh        # installs xcodegen if needed, generates .xcodeproj, opens in Xcode
```

Manual fallback:
```bash
brew install xcodegen
xcodegen generate
open AcmeBank.xcodeproj
```

### How to run tests
```
xcodebuild test -scheme AcmeBank -destination 'platform=iOS Simulator,name=iPhone 16'
```

### Definition of Hello World
App launches to a single screen displaying the text **"AcmeBank"** centered on a white background.  
One XCTest passes: `test_contentView_initializes()` — proves the test target compiles and links.

---

## Out of scope — deferred to future work

- **Okta OIDC Authentication** (`AuthService`, `KeychainStore`, `UserSession`, `Okta.plist`) — future PR
- **MVVM + Coordinator pattern** (`AppCoordinator`, `RootView`, `LoginCoordinator`, `TabBarCoordinator`, feature coordinators) — future PR
- **Networking layer** (`APIClient`, `APIRouter`, `APIError`, `RequestInterceptor`) — future PR
- **Domain models** (`Account`, `Transaction`, `Customer`, `TransferRequest`) — future PR
- **Repository protocols** (`AccountRepositoryProtocol`, `TransactionRepositoryProtocol`, etc.) — future PR
- **Mock data layer** (`MockAccountRepository`, `MockTransactionRepository`, `MockCustomerRepository`) — future PR
- **Login screen** (`LoginView`, `LoginViewModel`) — future PR
- **Home Dashboard screen** (`HomeView`, `HomeViewModel`, `HomeRepository`) — future PR
- **Accounts, Transfer, Cards, More feature screens** — future PRs
- **Design system tokens** (`Colors.swift`, `Typography.swift`) — future PR
- **Internal notifications** (`AppNotification`, `NotificationPublisher`, `NotificationKey`) — future PR
- **Core extensions** (`Decimal+Currency`, `Date+Greeting`, `String+Initials`) — future PR
- **XCUITest flows** (Login UI test, Transfer UI test) — future PRs
- **SwiftLint** (`.swiftlint.yml`, CI `swiftlint` step) — future PR
- **CI pipeline** (`ios-build.yml`, xcconfig injection for `API_BASE_URL` and Okta secrets) — future PR
- **xcconfig build settings** (debug/release xcconfig files, `OTHER_SWIFT_FLAGS = -warnings-as-errors`) — future PR
- **`Localizable.strings`** and i18n — future PR
- **AcmeBankUITests target** — declared in `project.yml` only when a real XCUITest file ships; deferred to first critical-flow story
