import 'dart:async';

import 'package:flutter/services.dart';
import 'package:iterable_flutter_sdk/src/iterable_action.dart';
import 'package:iterable_flutter_sdk/src/iterable_config.dart';
import 'package:iterable_flutter_sdk/src/iterable_in_app_message.dart';
import 'package:iterable_flutter_sdk/src/iterable_commerce.dart';
import 'package:iterable_flutter_sdk/src/iterable_attribution.dart';

/// Main class for interacting with the Iterable SDK
class IterableFlutterSdk {
  static const MethodChannel _channel =
      MethodChannel('iterable_flutter_sdk');

  static const EventChannel _eventChannel =
      EventChannel('iterable_flutter_sdk_events');

  static Stream<dynamic>? _eventStream;

  /// URL handler callback
  static UrlHandler? _urlHandler;

  /// Custom action handler callback
  static CustomActionHandler? _customActionHandler;

  /// Initialize the Iterable SDK
  ///
  /// [apiKey] - Your Iterable API key
  /// [config] - Optional configuration settings
  static Future<void> initialize({
    required String apiKey,
    IterableConfig? config,
  }) async {
    final Map<String, dynamic> params = {
      'apiKey': apiKey,
      if (config != null) ...config.toMap(),
    };

    await _channel.invokeMethod('initialize', params);
    _setupEventListeners();
  }

  /// Set up event listeners for native callbacks
  static void _setupEventListeners() {
    _eventStream ??= _eventChannel.receiveBroadcastStream();
    _eventStream!.listen((dynamic event) {
      if (event is Map) {
        final String? type = event['type'] as String?;
        final Map<String, dynamic>? data = 
            event['data'] as Map<String, dynamic>?;

        switch (type) {
          case 'urlReceived':
            if (_urlHandler != null && data != null) {
              final String? url = data['url'] as String?;
              final Map<String, dynamic>? context =
                  data['context'] as Map<String, dynamic>?;
              if (url != null) {
                _urlHandler!(url, IterableActionContext.fromMap(context ?? {}));
              }
            }
            break;
          case 'customActionReceived':
            if (_customActionHandler != null && data != null) {
              final IterableAction? action = data['action'] != null
                  ? IterableAction.fromMap(data['action'] as Map<String, dynamic>)
                  : null;
              final Map<String, dynamic>? context =
                  data['context'] as Map<String, dynamic>?;
              if (action != null) {
                _customActionHandler!(
                    action, IterableActionContext.fromMap(context ?? {}));
              }
            }
            break;
        }
      }
    });
  }

  /// Set the user's email
  static Future<void> setEmail(String email) async {
    await _channel.invokeMethod('setEmail', {'email': email});
  }

  /// Set the user's ID
  static Future<void> setUserId(String userId) async {
    await _channel.invokeMethod('setUserId', {'userId': userId});
  }

  /// Get the current user's email
  static Future<String?> getEmail() async {
    return await _channel.invokeMethod<String>('getEmail');
  }

  /// Get the current user's ID
  static Future<String?> getUserId() async {
    return await _channel.invokeMethod<String>('getUserId');
  }

  /// Log out the current user
  static Future<void> logout() async {
    await _channel.invokeMethod('logout');
  }

  /// Track a custom event
  ///
  /// [eventName] - Name of the event to track
  /// [dataFields] - Optional data fields associated with the event
  static Future<void> track({
    required String eventName,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('track', {
      'eventName': eventName,
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Track a purchase
  static Future<void> trackPurchase({
    required double total,
    required List<CommerceItem> items,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('trackPurchase', {
      'total': total,
      'items': items.map((item) => item.toMap()).toList(),
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Update the shopping cart
  static Future<void> updateCart({required List<CommerceItem> items}) async {
    await _channel.invokeMethod('updateCart', {
      'items': items.map((item) => item.toMap()).toList(),
    });
  }

  /// Update user profile fields
  ///
  /// [dataFields] - Map of user profile fields to update
  /// [mergeNestedObjects] - Whether to merge nested objects or replace them
  static Future<void> updateUser({
    required Map<String, dynamic> dataFields,
    bool mergeNestedObjects = false,
  }) async {
    await _channel.invokeMethod('updateUser', {
      'dataFields': dataFields,
      'mergeNestedObjects': mergeNestedObjects,
    });
  }

  /// Update the user's email
  static Future<void> updateEmail(String email) async {
    await _channel.invokeMethod('updateEmail', {'email': email});
  }

  /// Update subscription preferences
  static Future<void> updateSubscriptions({
    List<int>? emailListIds,
    List<int>? unsubscribedChannelIds,
    List<int>? unsubscribedMessageTypeIds,
    List<int>? subscribedMessageTypeIds,
    int? campaignId,
    int? templateId,
  }) async {
    await _channel.invokeMethod('updateSubscriptions', {
      if (emailListIds != null) 'emailListIds': emailListIds,
      if (unsubscribedChannelIds != null)
        'unsubscribedChannelIds': unsubscribedChannelIds,
      if (unsubscribedMessageTypeIds != null)
        'unsubscribedMessageTypeIds': unsubscribedMessageTypeIds,
      if (subscribedMessageTypeIds != null)
        'subscribedMessageTypeIds': subscribedMessageTypeIds,
      if (campaignId != null) 'campaignId': campaignId,
      if (templateId != null) 'templateId': templateId,
    });
  }

  /// Register for push notifications
  static Future<void> registerForPush() async {
    await _channel.invokeMethod('registerForPush');
  }

  /// Disable push notifications for the current device
  static Future<void> disablePush() async {
    await _channel.invokeMethod('disablePush');
  }

  /// Get the current device token
  static Future<String?> getToken() async {
    return await _channel.invokeMethod<String>('getToken');
  }

  /// Set a URL handler for deep links
  static void setUrlHandler(UrlHandler handler) {
    _urlHandler = handler;
  }

  /// Set a custom action handler
  static void setCustomActionHandler(CustomActionHandler handler) {
    _customActionHandler = handler;
  }

  /// Get in-app messages
  static Future<List<IterableInAppMessage>> getInAppMessages() async {
    final List<dynamic>? result =
        await _channel.invokeListMethod('getInAppMessages');
    if (result == null) return [];
    return result
        .map((item) =>
            IterableInAppMessage.fromMap(item as Map<String, dynamic>))
        .toList();
  }

  /// Show an in-app message
  static Future<void> showMessage({
    required String messageId,
    bool consume = false,
  }) async {
    await _channel.invokeMethod('showMessage', {
      'messageId': messageId,
      'consume': consume,
    });
  }

  /// Remove an in-app message
  static Future<void> removeInAppMessage({
    required String messageId,
    bool consume = false,
  }) async {
    await _channel.invokeMethod('removeInAppMessage', {
      'messageId': messageId,
      'consume': consume,
    });
  }

  /// Set in-app message read status
  static Future<void> setInAppMessageRead({required String messageId}) async {
    await _channel.invokeMethod('setInAppMessageRead', {
      'messageId': messageId,
    });
  }

  /// Track an in-app open
  static Future<void> trackInAppOpen({
    required String messageId,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('trackInAppOpen', {
      'messageId': messageId,
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Track an in-app click
  static Future<void> trackInAppClick({
    required String messageId,
    String? clickedUrl,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('trackInAppClick', {
      'messageId': messageId,
      if (clickedUrl != null) 'clickedUrl': clickedUrl,
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Track an in-app close
  static Future<void> trackInAppClose({
    required String messageId,
    String? clickedUrl,
    String? closeAction,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('trackInAppClose', {
      'messageId': messageId,
      if (clickedUrl != null) 'clickedUrl': clickedUrl,
      if (closeAction != null) 'closeAction': closeAction,
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Set attribution information
  static Future<void> setAttributionInfo(
      IterableAttributionInfo attributionInfo) async {
    await _channel.invokeMethod(
        'setAttributionInfo', attributionInfo.toMap());
  }

  /// Track a push notification open
  static Future<void> trackPushOpen({
    required int campaignId,
    required int templateId,
    String? messageId,
    Map<String, dynamic>? dataFields,
  }) async {
    await _channel.invokeMethod('trackPushOpen', {
      'campaignId': campaignId,
      'templateId': templateId,
      if (messageId != null) 'messageId': messageId,
      if (dataFields != null) 'dataFields': dataFields,
    });
  }

  /// Get the last push payload
  static Future<Map<String, dynamic>?> getLastPushPayload() async {
    final Map<dynamic, dynamic>? result =
        await _channel.invokeMapMethod('getLastPushPayload');
    return result?.cast<String, dynamic>();
  }

  /// Handle a universal link (iOS) or app link (Android)
  static Future<bool> handleUniversalLink(String url) async {
    final bool? result = await _channel.invokeMethod<bool>(
      'handleUniversalLink',
      {'url': url},
    );
    return result ?? false;
  }
}

/// Callback type for URL handling
typedef UrlHandler = bool Function(String url, IterableActionContext context);

/// Callback type for custom action handling
typedef CustomActionHandler = bool Function(
    IterableAction action, IterableActionContext context);
