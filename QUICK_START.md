# Quick Start Guide

Get up and running with the Iterable Flutter SDK in just a few minutes.

## 1. Install

Add to your `pubspec.yaml`:

```yaml
dependencies:
  iterable_flutter_sdk: ^0.1.0
```

Run:
```bash
flutter pub get
```

## 2. iOS Setup (2 minutes)

Edit `ios/Podfile`:

```ruby
use_frameworks! :linkage => :dynamic
platform :ios, '13.4'

target 'Runner' do
  pod 'IterableSDK', '~> 6.6.3'
end
```

Run:
```bash
cd ios && pod install && cd ..
```

## 3. Android Setup (1 minute)

Edit `android/app/build.gradle`:

```gradle
dependencies {
    implementation 'com.iterable:iterableapi:3.6.2'
}
```

## 4. Initialize SDK

In your `main.dart`:

```dart
import 'package:iterable_flutter_sdk/iterable_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await IterableFlutterSdk.initialize(
    apiKey: 'YOUR_API_KEY',
    config: IterableConfig(
      pushIntegrationName: 'my-push',
      autoPushRegistration: true,
    ),
  );
  
  runApp(MyApp());
}
```

## 5. Set User Identity

```dart
await IterableFlutterSdk.setEmail('user@example.com');
```

## 6. Track Events

```dart
await IterableFlutterSdk.track(
  eventName: 'app_opened',
  dataFields: {'timestamp': DateTime.now().toIso8601String()},
);
```

## 7. Handle Deep Links

```dart
IterableFlutterSdk.setUrlHandler((url, context) {
  print('Deep link: $url');
  return true;
});
```

## 8. Test

Run your app:
```bash
flutter run
```

Check the Iterable dashboard to see your events!

## What's Next?

- **Push Notifications**: See [SETUP_GUIDE.md](SETUP_GUIDE.md) for complete push setup
- **In-App Messages**: Learn about displaying in-app messages
- **User Profiles**: Update user profile fields
- **Commerce**: Track purchases and update cart

## Need Help?

- 📖 [Full Documentation](README.md)
- 🛠 [Setup Guide](SETUP_GUIDE.md)
- 📚 [API Reference](API_REFERENCE.md)
- 💬 [GitHub Issues](https://github.com/Iterable/iterable-flutter-sdk/issues)

---

**That's it!** You're now tracking events with Iterable. 🎉
