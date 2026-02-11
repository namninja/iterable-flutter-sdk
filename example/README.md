# Iterable Flutter SDK Example

This is an example app demonstrating how to use the Iterable Flutter SDK.

## Features Demonstrated

- **SDK Initialization** - Initialize the SDK with your API key and configuration
- **User Identity** - Set user email and user ID
- **Event Tracking** - Track custom events with data fields
- **User Profile Updates** - Update user profile fields
- **Commerce Tracking** - Track purchases with item details
- **Push Notifications** - Register for push notifications
- **In-App Messages** - Retrieve and display in-app messages
- **Deep Links** - Handle deep links and custom actions
- **Logout** - Clear user identity

## Getting Started

1. Replace `YOUR_API_KEY` in `lib/main.dart` with your actual Iterable API key
2. Run the app:

```bash
flutter pub get
flutter run
```

## iOS Setup

For iOS, make sure to:

1. Add the following to your `Podfile`:

```ruby
use_frameworks! :linkage => :dynamic
pod 'IterableSDK', '~> 6.6.3'
```

2. Run `pod install` in the `ios` directory
3. For push notifications, enable the Push Notifications capability in Xcode

## Android Setup

For Android, make sure to:

1. Add the Iterable SDK dependency to your `android/app/build.gradle`:

```gradle
dependencies {
    implementation 'com.iterable:iterableapi:3.6.2'
}
```

2. For push notifications, set up Firebase Cloud Messaging

## Usage

The example app provides buttons to:

- Set the user's email
- Track custom events
- Update user profile
- Track a purchase
- Register for push notifications
- Retrieve in-app messages
- Logout

Try each feature to see how the SDK works!
