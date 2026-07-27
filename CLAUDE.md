# AcmeBank — Agent / Developer Reference

## Project Overview
AcmeBank is an iOS banking demo app that lets users sign in via Okta OIDC, view
their accounts and recent transactions, initiate transfers, and manage cards.
The current repository contains the **Hello-World bootstrap** — a runnable shell
that proves the toolchain works. All feature work builds on top of this scaffold.

## Tech Stack
| Item | Value |
|---|---|
| Platform | iOS 17+ |
| Language | Swift 5.10 |
| UI Framework | SwiftUI |
| Architecture | MVVM + Coordinator (`NavigationStack`) |
| Auth | Okta OIDC via `okta-mobile-swift` (deferred) |
| Networking | `URLSession` + async/await (deferred) |
| Dependency Injection | Constructor injection; no service locator |
| Project file | XcodeGen (`project.yml`) — never hand-edit `.xcodeproj` |
| Test framework | XCTest (unit) + XCUITest (critical flows, deferred) |
| Min Xcode | 16.0 |
| Bundle ID | `com.acmebank.mobile` |

## How to Run Locally
```bash
git clone <repo>
cd <repo>
./setup.sh        # installs xcodegen if needed, generates .xcodeproj, opens Xcode
```
Manual fallback:
```bash
brew install xcodegen && xcodegen generate && open AcmeBank.xcodeproj
```

## How to Run Tests
```bash
xcodebuild test \
  -scheme AcmeBank \
  -destination 'platform=iOS Simulator,name=iPhone 16'
```

## Key Directory Structure
```
project.yml              ← XcodeGen spec (source of truth — never edit .xcodeproj)
setup.sh                 ← one-shot setup script
AcmeBank/
  App/
    AcmeBankApp.swift    ← @main SwiftUI entry point (implemented ✓)
    AppCoordinator.swift ← root coordinator (deferred)
    RootView.swift       ← auth-state switcher (deferred)
  ContentView.swift      ← Hello-World placeholder (implemented ✓)
  Core/
    Auth/                ← AuthService, KeychainStore, UserSession (deferred)
    Networking/          ← APIClient, APIRouter, APIError (deferred)
    Notifications/       ← AppNotification, NotificationPublisher (deferred)
    Extensions/          ← Decimal+Currency, Date+Greeting, String+Initials (deferred)
  Domain/
    Models/              ← Account, Transaction, Customer, TransferRequest (deferred)
    Repositories/        ← protocol-only repository interfaces (deferred)
  Data/
    Remote/              ← API repository implementations (deferred)
    Mock/                ← Mock repository fixtures (deferred)
  Features/
    Login/               ← LoginView, LoginViewModel, LoginCoordinator (deferred)
    Home/                ← HomeView, HomeViewModel, HomeCoordinator (deferred)
    Accounts/            ← (deferred)
    Transfer/            ← (deferred)
    Cards/               ← (deferred)
  DesignSystem/
    Colors.swift         ← monochrome navy+white palette (deferred)
    Typography.swift     ← font scale helpers (deferred)
  Resources/
    Assets.xcassets      ← AppIcon stub (implemented ✓)
  AcmeBank.entitlements  ← keychain-access-groups stub (implemented ✓)
  PrivacyInfo.xcprivacy  ← required-reason API manifest (implemented ✓)
AcmeBankTests/
  AcmeBankTests.swift    ← bootstrap smoke test (implemented ✓)
```

## Planned Architecture (from spec)

### MVVM + Coordinator
- **View** — SwiftUI `View` struct; zero business logic; renders from ViewModel `@Published` state. *(deferred — future PR)*
- **ViewModel** — `final class: ObservableObject`; holds `@Published` state; calls repositories; framework-free. *(deferred — future PR)*
- **Coordinator** — `ObservableObject` owning `NavigationPath`; creates child Views+ViewModels; injects deps. *(deferred — future PR)*
- **Repository protocols** — live in `Domain/`; concrete impls in `Data/`. *(deferred — future PR)*

### Authentication — Okta OIDC *(deferred — future PR)*
- SDK: `okta-mobile-swift` 2.x via SPM (`OktaOidc`, `WebAuthenticationUI`)
- `AuthService` signs in/out, refreshes token, persists to Keychain
- `UserSession` value type carries userId, displayName, email, accessToken, authTimestamp, deviceName
- `Okta.plist` is gitignored; provide `.plist.example`

### Networking *(deferred — future PR)*
- `APIClient` wraps `URLSession`; decodes with `.convertFromSnakeCase` + `.iso8601`
- `APIRouter` enum with associated values for all endpoints
- `RequestInterceptor` injects Bearer token; on 401 posts `AppNotification.sessionExpired`
- Base URL from `Info.plist` key `API_BASE_URL`; never hardcoded

### Internal Notifications *(deferred — future PR)*
- `AppNotification` enum of typed `Notification.Name` constants
- `NotificationPublisher` static helper; subscriptions live in coordinators, NOT ViewModels

### Design System *(deferred — future PR)*
- Strictly monochrome: navy (`#1B2A4A`), background (`#F2F3F5`), surface (white), text (`#1A1A1A`), subtext (`#6B7280`)
- No semantic colours (no red/green for amounts)
- Typography: `acmeTitle`, `acmeHeadline`, `acmeBody`, `acmeCaption`, `acmeMonoBalance`

### Testing *(partially deferred)*
- XCTest bootstrap smoke test — **implemented in this PR**
- XCTest for every ViewModel (≥80% coverage on `Core/` + `Features/`) — deferred
- XCUITest for critical flows (Login, Transfer, Sign-out) — deferred

### Keychain usage (for future feature agents)
Any code that calls Keychain APIs (`SecItemAdd`, `SecItemCopyMatching`, etc.) **MUST**
include `kSecUseDataProtectionKeychain: true` in every query dictionary — this is
required for CI simulator builds where `CODE_SIGNING_ALLOWED=NO`:
```swift
var query: [String: Any] = [
  kSecClass as String:                     kSecClassGenericPassword,
  kSecAttrService as String:               "com.acmebank.mobile",
  kSecAttrAccount as String:               "accessToken",
  kSecUseDataProtectionKeychain as String: true,   // ← required for CI
]
```

## Deferred Work (future PRs)
- Okta OIDC auth (`AuthService`, `KeychainStore`, `UserSession`, `Okta.plist`)
- MVVM+Coordinator pattern (all coordinators, `RootView`)
- Networking layer (`APIClient`, `APIRouter`, `APIError`, `RequestInterceptor`)
- Domain models (`Account`, `Transaction`, `Customer`, `TransferRequest`)
- Repository protocols and concrete implementations (remote + mock)
- Login, Home, Accounts, Transfer, Cards, More feature screens
- Design system (`Colors.swift`, `Typography.swift`)
- Internal notifications (`AppNotification`, `NotificationPublisher`)
- Core extensions (`Decimal+Currency`, `Date+Greeting`, `String+Initials`)
- XCUITest flows (Login, Transfer, Sign-out)
- SwiftLint config (`.swiftlint.yml`)
- CI pipeline (`ios-build.yml`, xcconfig injection for Okta + `API_BASE_URL`)
- `Localizable.strings` / i18n

## Git Workflow

> **Default PR target branch: `develop`.** Every feature/refactor/docs PR
> opens against `develop`. PRs are only opened against `qa`, `uat`, or
> `main` for explicit promotion PRs.

**Branch model (`develop` → `qa` → `uat` → `main`):**

| Branch  | Role                                 | Receives PRs from              | Promotes to |
|---------|--------------------------------------|--------------------------------|-------------|
| develop | Default integration branch           | feature branches               | qa          |
| qa      | First quality gate                   | develop (promotion PR)         | uat         |
| uat     | Pre-prod acceptance                  | qa (promotion PR)              | main        |
| main    | Production / release tags            | uat (promotion PR)             | tagged only |

All feature PRs MUST target `develop`. Never open a feature PR against
`qa`, `uat`, or `main`. Promotions happen via dedicated promotion PRs.
