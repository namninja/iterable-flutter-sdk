# Iterable Flutter SDK API Reference

Complete API documentation for the Iterable Flutter SDK.

## Table of Contents

- [IterableFlutterSdk](#iterablefluttersdk)
- [IterableConfig](#iterableconfig)
- [Data Models](#data-models)

## IterableFlutterSdk

Main class for interacting with the Iterable SDK.

### Initialization

#### `initialize()`

Initialize the Iterable SDK.

```dart
static Future<void> initialize({
  required String apiKey,
  IterableConfig? config,
})
```

**Parameters:**
- `apiKey` (required): Your Iterable API key
- `config` (optional): Configuration options

**Example:**
```dart
await IterableFlutterSdk.initialize(
  apiKey: 'YOUR_API_KEY',
  config: IterableConfig(
    pushIntegrationName: 'my-push-integration',
    autoPushRegistration: true,
  ),
);
```

---

### User Identity

#### `setEmail()`

Set the user's email address.

```dart
static Future<void> setEmail(String email)
```

**Example:**
```dart
await IterableFlutterSdk.setEmail('user@example.com');
```

#### `setUserId()`

Set the user's ID.

```dart
static Future<void> setUserId(String userId)
```

**Example:**
```dart
await IterableFlutterSdk.setUserId('user-12345');
```

#### `getEmail()`

Get the current user's email.

```dart
static Future<String?> getEmail()
```

**Returns:** The user's email, or `null` if not set.

#### `getUserId()`

Get the current user's ID.

```dart
static Future<String?> getUserId()
```

**Returns:** The user's ID, or `null` if not set.

#### `logout()`

Clear the current user's identity.

```dart
static Future<void> logout()
```

---

### Event Tracking

#### `track()`

Track a custom event.

```dart
static Future<void> track({
  required String eventName,
  Map<String, dynamic>? dataFields,
})
```

**Parameters:**
- `eventName` (required): Name of the event
- `dataFields` (optional): Additional data to include with the event

**Example:**
```dart
await IterableFlutterSdk.track(
  eventName: 'ProductViewed',
  dataFields: {
    'productId': '12345',
    'category': 'Electronics',
    'price': 99.99,
  },
);
```

#### `trackPurchase()`

Track a purchase.

```dart
static Future<void> trackPurchase({
  required double total,
  required List<CommerceItem> items,
  Map<String, dynamic>? dataFields,
})
```

**Parameters:**
- `total` (required): Total purchase amount
- `items` (required): List of purchased items
- `dataFields` (optional): Additional purchase data

**Example:**
```dart
await IterableFlutterSdk.trackPurchase(
  total: 149.99,
  items: [
    CommerceItem(
      id: 'prod-001',
      name: 'Product Name',
      price: 99.99,
      quantity: 1,
    ),
  ],
  dataFields: {
    'orderNumber': 'ORD-12345',
    'currency': 'USD',
  },
);
```

---

### User Profile

#### `updateUser()`

Update user profile fields.

```dart
static Future<void> updateUser({
  required Map<String, dynamic> dataFields,
  bool mergeNestedObjects = false,
})
```

**Parameters:**
- `dataFields` (required): User profile fields to update
- `mergeNestedObjects` (optional): Whether to merge nested objects (default: false)

**Example:**
```dart
await IterableFlutterSdk.updateUser(
  dataFields: {
    'firstName': 'John',
    'lastName': 'Doe',
    'age': 30,
    'preferences': {
      'newsletter': true,
      'notifications': true,
    },
  },
  mergeNestedObjects: true,
);
```

#### `updateEmail()`

Update the user's email address.

```dart
static Future<void> updateEmail(String email)
```

#### `updateSubscriptions()`

Update subscription preferences.

```dart
static Future<void> updateSubscriptions({
  List<int>? emailListIds,
  List<int>? unsubscribedChannelIds,
  List<int>? unsubscribedMessageTypeIds,
  List<int>? subscribedMessageTypeIds,
  int? campaignId,
  int? templateId,
})
```

---

### Commerce

#### `updateCart()`

Update the user's shopping cart.

```dart
static Future<void> updateCart({
  required List<CommerceItem> items,
})
```

**Example:**
```dart
await IterableFlutterSdk.updateCart(
  items: [
    CommerceItem(
      id: 'prod-001',
      name: 'Product Name',
      price: 99.99,
      quantity: 2,
    ),
  ],
);
```

---

### Push Notifications

#### `registerForPush()`

Register the device for push notifications.

```dart
static Future<void> registerForPush()
```

#### `disablePush()`

Disable push notifications for the current device.

```dart
static Future<void> disablePush()
```

#### `getToken()`

Get the current device token.

```dart
static Future<String?> getToken()
```

**Returns:** The device token, or `null` if not available.

#### `trackPushOpen()`

Track a push notification open event.

```dart
static Future<void> trackPushOpen({
  required int campaignId,
  required int templateId,
  String? messageId,
  Map<String, dynamic>? dataFields,
})
```

---

### In-App Messages

#### `getInAppMessages()`

Get all in-app messages.

```dart
static Future<List<IterableInAppMessage>> getInAppMessages()
```

**Returns:** List of in-app messages.

#### `showMessage()`

Show a specific in-app message.

```dart
static Future<void> showMessage({
  required String messageId,
  bool consume = false,
})
```

**Parameters:**
- `messageId` (required): ID of the message to show
- `consume` (optional): Whether to consume the message after showing (default: false)

#### `removeInAppMessage()`

Remove a specific in-app message.

```dart
static Future<void> removeInAppMessage({
  required String messageId,
  bool consume = false,
})
```

#### `setInAppMessageRead()`

Mark an in-app message as read.

```dart
static Future<void> setInAppMessageRead({
  required String messageId,
})
```

#### `trackInAppOpen()`

Track an in-app message open.

```dart
static Future<void> trackInAppOpen({
  required String messageId,
  Map<String, dynamic>? dataFields,
})
```

#### `trackInAppClick()`

Track an in-app message click.

```dart
static Future<void> trackInAppClick({
  required String messageId,
  String? clickedUrl,
  Map<String, dynamic>? dataFields,
})
```

#### `trackInAppClose()`

Track an in-app message close.

```dart
static Future<void> trackInAppClose({
  required String messageId,
  String? clickedUrl,
  String? closeAction,
  Map<String, dynamic>? dataFields,
})
```

---

### Deep Links

#### `setUrlHandler()`

Set a handler for deep links.

```dart
static void setUrlHandler(UrlHandler handler)
```

**Type Definition:**
```dart
typedef UrlHandler = bool Function(String url, IterableActionContext context);
```

**Example:**
```dart
IterableFlutterSdk.setUrlHandler((url, context) {
  print('Received URL: $url');
  // Parse and handle the URL
  if (url.startsWith('myapp://product/')) {
    // Navigate to product page
    return true;
  }
  return false;
});
```

#### `setCustomActionHandler()`

Set a handler for custom actions.

```dart
static void setCustomActionHandler(CustomActionHandler handler)
```

**Type Definition:**
```dart
typedef CustomActionHandler = bool Function(
  IterableAction action, 
  IterableActionContext context
);
```

**Example:**
```dart
IterableFlutterSdk.setCustomActionHandler((action, context) {
  print('Received action: ${action.type}');
  switch (action.type) {
    case 'openProfile':
      // Navigate to profile
      return true;
    case 'addToCart':
      // Add item to cart
      return true;
    default:
      return false;
  }
});
```

#### `handleUniversalLink()`

Handle a universal link (iOS) or app link (Android).

```dart
static Future<bool> handleUniversalLink(String url)
```

**Returns:** `true` if the link was handled, `false` otherwise.

---

### Attribution

#### `setAttributionInfo()`

Set attribution information for tracking.

```dart
static Future<void> setAttributionInfo(
  IterableAttributionInfo attributionInfo
)
```

**Example:**
```dart
await IterableFlutterSdk.setAttributionInfo(
  IterableAttributionInfo(
    campaignId: 12345,
    templateId: 67890,
    messageId: 'msg-abc123',
  ),
);
```

---

## IterableConfig

Configuration options for the SDK.

```dart
class IterableConfig {
  final String? pushIntegrationName;
  final bool autoPushRegistration;
  final bool enableEmbeddedMessaging;
  final int logLevel;
  final bool checkForDeferredDeeplink;
  final double inAppDisplayInterval;
  final bool allowCustomResponseActions;
  final bool enableOfflineMode;
}
```

**Properties:**
- `pushIntegrationName`: Name of the push integration
- `autoPushRegistration`: Automatically register for push (default: `true`)
- `enableEmbeddedMessaging`: Enable embedded messaging (default: `false`)
- `logLevel`: Logging level (0=Error, 1=Warning, 2=Info, 3=Debug) (default: `2`)
- `checkForDeferredDeeplink`: Check for deferred deep links (default: `false`)
- `inAppDisplayInterval`: In-app message polling interval in seconds (default: `30.0`)
- `allowCustomResponseActions`: Allow custom response actions (default: `false`)
- `enableOfflineMode`: Enable offline event queueing (default: `true`)

---

## Data Models

### CommerceItem

Represents a commerce item for purchase tracking.

```dart
class CommerceItem {
  final String id;
  final String name;
  final double price;
  final int quantity;
  final String? sku;
  final String? description;
  final String? url;
  final String? imageUrl;
  final List<String>? categories;
  final Map<String, dynamic>? dataFields;
}
```

### IterableInAppMessage

Represents an in-app message.

```dart
class IterableInAppMessage {
  final String messageId;
  final int? campaignId;
  final bool read;
  final int? createdAt;
  final int? expiresAt;
  final Map<String, dynamic>? customPayload;
  final double? priorityLevel;
  final String? trigger;
}
```

### IterableAction

Represents a custom action.

```dart
class IterableAction {
  final String type;
  final Map<String, dynamic>? data;
  final String? userInput;
}
```

### IterableActionContext

Context information for an action.

```dart
class IterableActionContext {
  final IterableAction? action;
  final IterableActionSource? source;
}
```

### IterableActionSource

Source of an action.

```dart
enum IterableActionSource {
  push,
  inApp,
  universalLink,
  unknown
}
```

### IterableAttributionInfo

Attribution information for tracking.

```dart
class IterableAttributionInfo {
  final int campaignId;
  final int templateId;
  final String messageId;
}
```

### IterableNotification

Represents a push notification.

```dart
class IterableNotification {
  final int? campaignId;
  final int? templateId;
  final String? messageId;
  final bool isGhostPush;
  final Map<String, dynamic>? dataFields;
}
```
