#  # Banking App

A SwiftUI retail banking demonstration. Sign in with `testuser` and `Password123.`.

## Architecture

Clean Architecture separates domain entities, repository protocols and use cases from data implementations and SwiftUI presentation. Observable, main-actor MVVM state is composed through protocol-based dependency injection. The authenticated session owns the shared profile and account state so tab changes do not repeat the request.

## Technology

Swift, SwiftUI, Observation, async/await and URLSession; Swift Testing for unit tests. No third-party libraries are required. A native launch storyboard appears while the app starts.

## Build and run

Open `BankingApp.xcodeproj` in Xcode, select the BankingApp scheme and an iOS simulator, and run. The project currently targets iOS 27.2. Internet access is needed to load the profile from JSONPlaceholder.

For tests, build the BankingApp scheme first, then select the BankingAppTests scheme and run its tests. The test bundle uses the built application as its host.

## Tests

Injected mocks cover empty and incorrect login, successful authentication, loading profile and accounts, error and retry, avoiding repeat loads, and discarding an in-flight result after logout. Tests make no network requests.

## Known limitations

Authentication and account balances are mock data; the password and session are not persisted. The profile is the first public JSONPlaceholder user and is unrelated to the mock login. Payments and Cards are placeholders. This demo is not a production banking application.


