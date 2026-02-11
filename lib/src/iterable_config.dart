/// Configuration options for the Iterable SDK
class IterableConfig {
  /// The name of the push integration to use
  final String? pushIntegrationName;

  /// Whether to automatically register for push notifications
  final bool autoPushRegistration;

  /// Whether to enable embedded messaging
  final bool enableEmbeddedMessaging;

  /// Log level (0 = Error, 1 = Warning, 2 = Info, 3 = Debug)
  final int logLevel;

  /// Whether to check for deferred deep links on app launch
  final bool checkForDeferredDeeplink;

  /// The interval at which to poll for in-app messages (in seconds)
  final double inAppDisplayInterval;

  /// Whether to allow custom response actions
  final bool allowCustomResponseActions;

  /// Whether to enable offline mode
  final bool enableOfflineMode;

  const IterableConfig({
    this.pushIntegrationName,
    this.autoPushRegistration = true,
    this.enableEmbeddedMessaging = false,
    this.logLevel = 2,
    this.checkForDeferredDeeplink = false,
    this.inAppDisplayInterval = 30.0,
    this.allowCustomResponseActions = false,
    this.enableOfflineMode = true,
  });

  /// Convert config to map for native platform
  Map<String, dynamic> toMap() {
    return {
      if (pushIntegrationName != null)
        'pushIntegrationName': pushIntegrationName,
      'autoPushRegistration': autoPushRegistration,
      'enableEmbeddedMessaging': enableEmbeddedMessaging,
      'logLevel': logLevel,
      'checkForDeferredDeeplink': checkForDeferredDeeplink,
      'inAppDisplayInterval': inAppDisplayInterval,
      'allowCustomResponseActions': allowCustomResponseActions,
      'enableOfflineMode': enableOfflineMode,
    };
  }

  /// Create config from map
  factory IterableConfig.fromMap(Map<String, dynamic> map) {
    return IterableConfig(
      pushIntegrationName: map['pushIntegrationName'] as String?,
      autoPushRegistration: map['autoPushRegistration'] as bool? ?? true,
      enableEmbeddedMessaging:
          map['enableEmbeddedMessaging'] as bool? ?? false,
      logLevel: map['logLevel'] as int? ?? 2,
      checkForDeferredDeeplink:
          map['checkForDeferredDeeplink'] as bool? ?? false,
      inAppDisplayInterval: map['inAppDisplayInterval'] as double? ?? 30.0,
      allowCustomResponseActions:
          map['allowCustomResponseActions'] as bool? ?? false,
      enableOfflineMode: map['enableOfflineMode'] as bool? ?? true,
    );
  }
}
