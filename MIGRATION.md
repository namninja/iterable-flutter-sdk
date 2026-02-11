# Migration Guide

This guide helps you migrate from other Iterable SDKs or older versions to the Iterable Flutter SDK.

## Migrating from Native iOS/Android SDKs

If you're migrating from a native iOS or Android implementation to Flutter, follow these steps:

### 1. Remove Native SDK Integration

#### iOS
Remove the native Iterable SDK initialization from your `AppDelegate`:
```swift
// Remove this:
// IterableAPI.initialize(apiKey: "YOUR_API_KEY", config: config)
```

#### Android
Remove the native Iterable SDK initialization from your `Application` class or `MainActivity`.

### 2. Install Flutter SDK

Follow the [Setup Guide](SETUP_GUIDE.md) to install the Flutter SDK.

### 3. Migrate Initialization

**Before (iOS):**
```swift
let config = IterableConfig()
config.pushIntegrationName = "my-push-integration"
config.autoPushRegistration = true
IterableAPI.initialize(apiKey: "YOUR_API_KEY", config: config)
```

**Before (Android):**
```kotlin
val config = IterableConfig.Builder()
    .setPushIntegrationName("my-push-integration")
    .setAutoPushRegistration(true)
    .build()
IterableApi.initialize(context, "YOUR_API_KEY", config)
```

**After (Flutter):**
```dart
await IterableFlutterSdk.initialize(
  apiKey: 'YOUR_API_KEY',
  config: IterableConfig(
    pushIntegrationName: 'my-push-integration',
    autoPushRegistration: true,
  ),
);
```

### 4. Migrate User Identity

**Before (iOS/Android):**
```swift
IterableAPI.email = "user@example.com"
```

**After (Flutter):**
```dart
await IterableFlutterSdk.setEmail('user@example.com');
```

### 5. Migrate Event Tracking

**Before (iOS):**
```swift
IterableAPI.track(event: "ProductViewed", dataFields: [
    "productId": "12345",
    "category": "Electronics"
])
```

**Before (Android):**
```kotlin
IterableApi.getInstance().track("ProductViewed", JSONObject().apply {
    put("productId", "12345")
    put("category", "Electronics")
})
```

**After (Flutter):**
```dart
await IterableFlutterSdk.track(
  eventName: 'ProductViewed',
  dataFields: {
    'productId': '12345',
    'category': 'Electronics',
  },
);
```

### 6. Migrate Deep Link Handling

**Before (iOS):**
```swift
config.urlDelegate = self

// Implement delegate
func handle(iterableURL url: URL, inContext context: IterableActionContext) -> Bool {
    // Handle URL
    return true
}
```

**Before (Android):**
```kotlin
config.setUrlHandler { context, url, actionContext ->
    // Handle URL
    true
}
```

**After (Flutter):**
```dart
IterableFlutterSdk.setUrlHandler((url, context) {
  // Handle URL
  print('Received URL: $url');
  return true;
});
```

### 7. Migrate In-App Message Handling

**Before (iOS):**
```swift
let messages = IterableAPI.inAppManager.getMessages()
```

**Before (Android):**
```kotlin
val messages = IterableApi.getInstance().inAppManager.messages
```

**After (Flutter):**
```dart
final messages = await IterableFlutterSdk.getInAppMessages();
```

## API Method Mapping

| iOS/Android | Flutter |
|-------------|---------|
| `IterableAPI.email` | `IterableFlutterSdk.getEmail()` / `setEmail()` |
| `IterableAPI.userId` | `IterableFlutterSdk.getUserId()` / `setUserId()` |
| `IterableAPI.track()` | `IterableFlutterSdk.track()` |
| `IterableAPI.updateUser()` | `IterableFlutterSdk.updateUser()` |
| `IterableAPI.trackPurchase()` | `IterableFlutterSdk.trackPurchase()` |
| `IterableAPI.register(token:)` | `IterableFlutterSdk.registerForPush()` |
| `IterableAPI.inAppManager.getMessages()` | `IterableFlutterSdk.getInAppMessages()` |
| `IterableAPI.inAppManager.show()` | `IterableFlutterSdk.showMessage()` |
| `IterableAPI.handle(universalLink:)` | `IterableFlutterSdk.handleUniversalLink()` |

## Breaking Changes from React Native SDK

If you're familiar with the Iterable React Native SDK, here are the key differences:

### 1. Async/Await Pattern

Flutter SDK uses Dart's async/await pattern consistently:

**React Native:**
```javascript
Iterable.setEmail('user@example.com')
  .then(() => console.log('Success'))
  .catch(error => console.error(error));
```

**Flutter:**
```dart
try {
  await IterableFlutterSdk.setEmail('user@example.com');
  print('Success');
} catch (error) {
  print('Error: $error');
}
```

### 2. Configuration Objects

Flutter uses Dart classes instead of plain objects:

**React Native:**
```javascript
const config = {
  pushIntegrationName: 'my-push',
  autoPushRegistration: true,
};
```

**Flutter:**
```dart
const config = IterableConfig(
  pushIntegrationName: 'my-push',
  autoPushRegistration: true,
);
```

### 3. Event Handlers

**React Native:**
```javascript
Iterable.setUrlHandler((url, context) => {
  console.log('URL:', url);
  return true;
});
```

**Flutter:**
```dart
IterableFlutterSdk.setUrlHandler((url, context) {
  print('URL: $url');
  return true;
});
```

## Common Migration Issues

### Issue: Events not appearing

**Solution:**
- Ensure you call `initialize()` before any other methods
- Verify user identity is set (email or userId)
- Check API key is correct
- Review console logs for errors

### Issue: Push notifications not working

**Solution:**
- Verify native push setup is complete (see [Setup Guide](SETUP_GUIDE.md))
- Check push certificates/keys are configured in Iterable
- Test on physical devices (not simulators)
- Ensure `registerForPush()` is called after initialization

### Issue: In-app messages not displaying

**Solution:**
- Call `getInAppMessages()` to verify messages exist
- Check message targeting and trigger conditions in Iterable
- Verify in-app display interval settings
- Ensure app is in foreground

## Need Help?

- Review the [Setup Guide](SETUP_GUIDE.md)
- Check the [example app](example/)
- Create an [issue on GitHub](https://github.com/Iterable/iterable-flutter-sdk/issues)
- Contact your Iterable customer success manager
