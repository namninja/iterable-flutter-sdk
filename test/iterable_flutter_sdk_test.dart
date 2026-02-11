import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:iterable_flutter_sdk/iterable_flutter_sdk.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('iterable_flutter_sdk');
  const EventChannel eventChannel = EventChannel('iterable_flutter_sdk_events');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
      switch (methodCall.method) {
        case 'initialize':
          return null;
        case 'setEmail':
          return null;
        case 'getEmail':
          return 'test@example.com';
        case 'setUserId':
          return null;
        case 'getUserId':
          return 'user123';
        case 'track':
          return null;
        case 'updateUser':
          return null;
        case 'getInAppMessages':
          return [];
        case 'registerForPush':
          return null;
        case 'getToken':
          return 'test-token';
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('IterableFlutterSdk', () {
    test('initialize with API key', () async {
      await IterableFlutterSdk.initialize(apiKey: 'test-api-key');
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('setEmail sets the email', () async {
      await IterableFlutterSdk.setEmail('test@example.com');
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('getEmail returns email', () async {
      final email = await IterableFlutterSdk.getEmail();
      expect(email, 'test@example.com');
    });

    test('setUserId sets the user ID', () async {
      await IterableFlutterSdk.setUserId('user123');
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('getUserId returns user ID', () async {
      final userId = await IterableFlutterSdk.getUserId();
      expect(userId, 'user123');
    });

    test('track event with data fields', () async {
      await IterableFlutterSdk.track(
        eventName: 'test_event',
        dataFields: {'key': 'value'},
      );
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('updateUser with data fields', () async {
      await IterableFlutterSdk.updateUser(
        dataFields: {'firstName': 'John', 'lastName': 'Doe'},
      );
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('getInAppMessages returns list', () async {
      final messages = await IterableFlutterSdk.getInAppMessages();
      expect(messages, isA<List<IterableInAppMessage>>());
    });

    test('registerForPush', () async {
      await IterableFlutterSdk.registerForPush();
      // If we get here without throwing, the test passes
      expect(true, true);
    });

    test('getToken returns token', () async {
      final token = await IterableFlutterSdk.getToken();
      expect(token, 'test-token');
    });
  });

  group('IterableConfig', () {
    test('toMap converts config to map', () {
      const config = IterableConfig(
        pushIntegrationName: 'test-integration',
        autoPushRegistration: false,
        logLevel: 3,
      );

      final map = config.toMap();
      expect(map['pushIntegrationName'], 'test-integration');
      expect(map['autoPushRegistration'], false);
      expect(map['logLevel'], 3);
    });

    test('fromMap creates config from map', () {
      final map = {
        'pushIntegrationName': 'test-integration',
        'autoPushRegistration': false,
        'logLevel': 3,
      };

      final config = IterableConfig.fromMap(map);
      expect(config.pushIntegrationName, 'test-integration');
      expect(config.autoPushRegistration, false);
      expect(config.logLevel, 3);
    });
  });

  group('CommerceItem', () {
    test('toMap converts commerce item to map', () {
      const item = CommerceItem(
        id: 'item-123',
        name: 'Test Item',
        price: 99.99,
        quantity: 2,
        sku: 'SKU-123',
      );

      final map = item.toMap();
      expect(map['id'], 'item-123');
      expect(map['name'], 'Test Item');
      expect(map['price'], 99.99);
      expect(map['quantity'], 2);
      expect(map['sku'], 'SKU-123');
    });

    test('fromMap creates commerce item from map', () {
      final map = {
        'id': 'item-123',
        'name': 'Test Item',
        'price': 99.99,
        'quantity': 2,
        'sku': 'SKU-123',
      };

      final item = CommerceItem.fromMap(map);
      expect(item.id, 'item-123');
      expect(item.name, 'Test Item');
      expect(item.price, 99.99);
      expect(item.quantity, 2);
      expect(item.sku, 'SKU-123');
    });
  });

  group('IterableAction', () {
    test('toMap converts action to map', () {
      const action = IterableAction(
        type: 'openUrl',
        data: {'url': 'https://example.com'},
      );

      final map = action.toMap();
      expect(map['type'], 'openUrl');
      expect(map['data'], {'url': 'https://example.com'});
    });

    test('fromMap creates action from map', () {
      final map = {
        'type': 'openUrl',
        'data': {'url': 'https://example.com'},
      };

      final action = IterableAction.fromMap(map);
      expect(action.type, 'openUrl');
      expect(action.data, {'url': 'https://example.com'});
    });
  });

  group('IterableAttributionInfo', () {
    test('toMap converts attribution info to map', () {
      const info = IterableAttributionInfo(
        campaignId: 123,
        templateId: 456,
        messageId: 'msg-789',
      );

      final map = info.toMap();
      expect(map['campaignId'], 123);
      expect(map['templateId'], 456);
      expect(map['messageId'], 'msg-789');
    });

    test('fromMap creates attribution info from map', () {
      final map = {
        'campaignId': 123,
        'templateId': 456,
        'messageId': 'msg-789',
      };

      final info = IterableAttributionInfo.fromMap(map);
      expect(info.campaignId, 123);
      expect(info.templateId, 456);
      expect(info.messageId, 'msg-789');
    });
  });
}
