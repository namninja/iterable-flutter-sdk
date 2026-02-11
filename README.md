# Iterable's Flutter SDK

[![pub package](https://img.shields.io/pub/v/iterable_flutter_sdk.svg)](https://pub.dev/packages/iterable_flutter_sdk)

Iterable is a growth marketing platform that helps you to create better experiences for—and deeper relationships with—your customers. Use it to send customized email, SMS, push notification, in-app message and web push notification campaigns to your customers.

This SDK helps you integrate your Flutter-based iOS and Android apps with Iterable. It supports Dart and is built as a wrapper around Iterable's native iOS and Android SDKs.

## Features

- **User Identity Management** - Set user email, user ID, and manage authentication
- **Push Notifications** - Register devices for push notifications and handle push interactions
- **In-App Messages** - Display and track in-app messages
- **Events** - Track custom events and user actions
- **User Profile** - Update user profile fields and manage subscription preferences
- **Deep Links** - Handle deep links and custom actions
- **Offline Events** - Queue events when offline and sync when connection is restored

## Requirements

### iOS
- iOS 13.4+
- Xcode 12+
- Swift 5+
- Iterable iOS SDK 6.6.3+

### Android
- minSdkVersion 21+
- compileSdkVersion 31+
- Kotlin 1.7+
- Iterable Android SDK 3.6.2+

## Installation

Add this to your package's `pubspec.yaml` file:

```yaml
dependencies:
  iterable_flutter_sdk: ^0.1.0
```

Then run:

```bash
flutter pub get
```

### iOS Setup

1. Add the following to your `ios/Podfile`:

```ruby
# At the top of the file
use_frameworks! :linkage => :dynamic

# Inside the target block
pod 'IterableSDK', '~> 6.6.3'
```

2. Run `pod install` in the `ios` directory:

```bash
cd ios && pod install
```

3. For push notifications, add the Push Notifications capability in Xcode.

### Android Setup

1. Add the Iterable SDK dependency to your app's `android/app/build.gradle`:

```gradle
dependencies {
    implementation 'com.iterable:iterableapi:3.6.2'
}
```

2. For push notifications, add Firebase Cloud Messaging to your project.

## Usage

### Initialize the SDK

```dart
import 'package:iterable_flutter_sdk/iterable_flutter_sdk.dart';

// Initialize with API key
await IterableFlutterSdk.initialize(
  apiKey: 'YOUR_API_KEY',
  config: IterableConfig(
    pushIntegrationName: 'my-push-integration',
    // Optional configuration
    autoPushRegistration: true,
    enableEmbeddedMessaging: true,
  ),
);
```

### Set User Identity

```dart
// Set user email
await IterableFlutterSdk.setEmail('user@example.com');

// Or set user ID
await IterableFlutterSdk.setUserId('user123');
```

### Track Events

```dart
// Track a custom event
await IterableFlutterSdk.track(
  eventName: 'ProductViewed',
  dataFields: {
    'productId': '12345',
    'category': 'Electronics',
    'price': 99.99,
  },
);
```

### Update User Profile

```dart
// Update user profile fields
await IterableFlutterSdk.updateUser(
  dataFields: {
    'firstName': 'John',
    'lastName': 'Doe',
    'age': 30,
  },
  mergeNestedObjects: true,
);
```

### Handle Deep Links

```dart
// Set up a deep link handler
IterableFlutterSdk.setUrlHandler((url, context) {
  // Handle the URL
  print('Received deep link: $url');
  // Return true if handled, false otherwise
  return true;
});

// Set up a custom action handler
IterableFlutterSdk.setCustomActionHandler((action, context) {
  // Handle custom action
  print('Received custom action: ${action.type}');
  return true;
});
```

### Push Notifications

```dart
// Register for push notifications
await IterableFlutterSdk.registerForPush();

// Get the device token
String? token = await IterableFlutterSdk.getToken();

// Disable push notifications
await IterableFlutterSdk.disablePush();
```

### In-App Messages

```dart
// Get in-app messages
List<IterableInAppMessage> messages = 
    await IterableFlutterSdk.getInAppMessages();

// Show a specific message
await IterableFlutterSdk.showMessage(messageId: 'message123');

// Remove a message
await IterableFlutterSdk.removeInAppMessage(messageId: 'message123');
```

## Example App

See the [example](example/) directory for a complete sample application demonstrating all SDK features.

## Version Mapping

This Flutter SDK wraps the following native SDK versions:

| Flutter SDK | iOS SDK | Android SDK |
|------------|---------|-------------|
| 0.1.0      | 6.6.3   | 3.6.2       |

## Documentation

For detailed documentation, visit:
- [Iterable Developer Documentation](https://support.iterable.com/hc/en-us/categories/360002482512-Developers)
- [iOS SDK Documentation](https://github.com/Iterable/swift-sdk)
- [Android SDK Documentation](https://github.com/Iterable/iterable-android-sdk)

## Support

Please contact your customer success manager or visit [Iterable Support](https://support.iterable.com/) for assistance.

## License

This SDK is released under the MIT License. See [LICENSE](LICENSE) for more information.

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.
