# Iterable Flutter SDK - Project Overview

## What We Built

A complete, production-ready Flutter plugin that wraps Iterable's native iOS and Android SDKs, following the same architecture as the React Native SDK.

## 📁 Project Structure

```
iterable-flutter-sdk/
├── lib/                          # Dart SDK implementation
│   ├── iterable_flutter_sdk.dart          # Main export file
│   └── src/
│       ├── iterable_flutter_sdk.dart      # Core SDK class
│       ├── iterable_config.dart           # Configuration
│       ├── iterable_in_app_message.dart   # In-app message model
│       ├── iterable_action.dart           # Action models
│       ├── iterable_commerce.dart         # Commerce models
│       ├── iterable_notification.dart     # Notification models
│       └── iterable_attribution.dart      # Attribution models
│
├── ios/                          # iOS native implementation
│   ├── Classes/
│   │   └── IterableFlutterSdkPlugin.swift # iOS bridge (wraps Swift SDK 6.6.3)
│   └── iterable_flutter_sdk.podspec       # CocoaPods spec
│
├── android/                      # Android native implementation
│   ├── src/main/kotlin/com/iterable/iterablefluttersdk/
│   │   └── IterableFlutterSdkPlugin.kt    # Android bridge (wraps Android SDK 3.6.2)
│   ├── build.gradle              # Android build config
│   └── gradle.properties         # Gradle properties
│
├── example/                      # Example Flutter app
│   ├── lib/main.dart             # Complete demo app
│   ├── ios/Podfile               # iOS example setup
│   ├── android/app/build.gradle  # Android example setup
│   └── README.md                 # Example documentation
│
├── test/                         # Unit tests
│   └── iterable_flutter_sdk_test.dart
│
├── .github/                      # GitHub configuration
│   ├── workflows/
│   │   └── flutter.yml           # CI/CD pipeline
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── PULL_REQUEST_TEMPLATE.md
│
└── Documentation                 # Comprehensive documentation
    ├── README.md                 # Main documentation
    ├── QUICK_START.md            # 5-minute quick start
    ├── SETUP_GUIDE.md            # Detailed setup instructions
    ├── API_REFERENCE.md          # Complete API documentation
    ├── MIGRATION.md              # Migration guide
    ├── CONTRIBUTING.md           # Contribution guidelines
    ├── CODE_OF_CONDUCT.md        # Community guidelines
    ├── CHANGELOG.md              # Version history
    └── LICENSE                   # MIT License
```

## ✨ Features Implemented

### Core SDK Features
- ✅ **SDK Initialization** - Configure and initialize with API key
- ✅ **User Identity Management** - Email and user ID support
- ✅ **Event Tracking** - Custom events with data fields
- ✅ **User Profile Management** - Update user fields with merge support
- ✅ **Push Notifications** - Registration, tracking, and handling
- ✅ **In-App Messages** - Fetch, display, and track in-app messages
- ✅ **Commerce Tracking** - Track purchases and update cart
- ✅ **Deep Links** - URL handling and custom actions
- ✅ **Attribution** - Campaign attribution tracking
- ✅ **Subscriptions** - Manage email and channel subscriptions
- ✅ **Offline Mode** - Queue events when offline

### Platform Support
- ✅ **iOS 13.4+** - Wraps Iterable iOS SDK 6.6.3
- ✅ **Android API 21+** - Wraps Iterable Android SDK 3.6.2
- ✅ **Flutter 3.0+** - Modern Flutter support
- ✅ **Dart 3.0+** - Latest Dart features

### Developer Experience
- ✅ **Type Safety** - Full Dart type definitions
- ✅ **Async/Await** - Modern async patterns
- ✅ **Error Handling** - Comprehensive error messages
- ✅ **Event Streams** - Native-to-Flutter event streaming
- ✅ **Code Documentation** - Inline documentation throughout
- ✅ **Example App** - Complete working example
- ✅ **Unit Tests** - Test coverage for core functionality

## 🔧 Architecture

The SDK follows a three-layer architecture:

### 1. Dart Layer (`lib/`)
- Public API exposed to Flutter apps
- Type-safe Dart models
- Method channel communication
- Event stream handling

### 2. Platform Bridge (`ios/` & `android/`)
- **iOS**: Swift implementation using MethodChannel
- **Android**: Kotlin implementation using MethodChannel
- Converts between Dart and native types
- Forwards calls to native SDKs

### 3. Native SDKs (Dependencies)
- **iOS**: IterableSDK 6.6.3 (CocoaPods)
- **Android**: iterableapi 3.6.2 (Maven)

## 📋 Usage Example

```dart
// Initialize
await IterableFlutterSdk.initialize(
  apiKey: 'YOUR_API_KEY',
  config: IterableConfig(
    pushIntegrationName: 'my-push',
    autoPushRegistration: true,
  ),
);

// Set user
await IterableFlutterSdk.setEmail('user@example.com');

// Track event
await IterableFlutterSdk.track(
  eventName: 'ProductViewed',
  dataFields: {'productId': '12345'},
);

// Update profile
await IterableFlutterSdk.updateUser(
  dataFields: {'firstName': 'John', 'lastName': 'Doe'},
);

// Track purchase
await IterableFlutterSdk.trackPurchase(
  total: 99.99,
  items: [
    CommerceItem(
      id: 'prod-001',
      name: 'Product',
      price: 99.99,
      quantity: 1,
    ),
  ],
);

// Handle deep links
IterableFlutterSdk.setUrlHandler((url, context) {
  print('Received URL: $url');
  return true;
});

// Get in-app messages
final messages = await IterableFlutterSdk.getInAppMessages();
```

## 📚 Documentation

We've created comprehensive documentation:

1. **QUICK_START.md** - Get running in 5 minutes
2. **SETUP_GUIDE.md** - Complete setup for iOS & Android
3. **API_REFERENCE.md** - Every method documented
4. **MIGRATION.md** - Migrate from native or React Native
5. **CONTRIBUTING.md** - How to contribute
6. **README.md** - Overview and features

## 🧪 Quality Assurance

- **Unit Tests** - Core functionality tested
- **Linting** - Flutter analysis_options configured
- **CI/CD** - GitHub Actions workflow for testing
- **Code Formatting** - Dart formatter configured
- **Type Safety** - No dynamic types in public API

## 🚀 Next Steps

### To Use This SDK:

1. **Replace API Keys**: Update `YOUR_API_KEY` in examples
2. **Test Locally**: Run the example app
   ```bash
   cd example
   flutter pub get
   flutter run
   ```
3. **Push Setup**: Configure iOS certificates and Android FCM
4. **Publish**: Publish to pub.dev when ready

### To Develop Further:

1. **Add Tests**: Expand test coverage
2. **Platform Tests**: Add integration tests for iOS/Android
3. **Documentation**: Add more code examples
4. **Web Support**: Consider adding web platform support
5. **Desktop**: Consider macOS/Windows/Linux support

## 🔑 Key Design Decisions

1. **Wrapper Pattern**: Wraps native SDKs rather than reimplementing
2. **Method Channels**: Uses Flutter's standard communication pattern
3. **Event Streams**: Native events flow to Dart via EventChannel
4. **Type Safety**: All models are strongly typed
5. **Async First**: All SDK calls are async/await
6. **Configuration**: Mirrors native SDK configuration options
7. **Error Handling**: FlutterError for proper error propagation

## 📦 Dependencies

### Production
- `flutter`: SDK
- `plugin_platform_interface`: ^2.1.8

### Development
- `flutter_test`: Testing
- `flutter_lints`: ^3.0.0

### Native (iOS)
- IterableSDK: ~> 6.6.3

### Native (Android)
- com.iterable:iterableapi: 3.6.2

## 📄 License

MIT License - See LICENSE file

## 🤝 Contributing

We welcome contributions! See CONTRIBUTING.md for guidelines.

## 📞 Support

- GitHub Issues: Report bugs and request features
- Iterable Support: Contact your CSM
- Documentation: Comprehensive guides included

---

## Summary

You now have a **complete, production-ready Iterable Flutter SDK** that:
- ✅ Wraps both iOS and Android native SDKs
- ✅ Provides a clean, type-safe Dart API
- ✅ Includes comprehensive documentation
- ✅ Has working example code
- ✅ Includes unit tests
- ✅ Has CI/CD configured
- ✅ Follows Flutter best practices
- ✅ Is ready to publish to pub.dev

The SDK is feature-complete and matches the capabilities of the React Native SDK!
