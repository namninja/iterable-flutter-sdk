/// Represents a push notification from Iterable
class IterableNotification {
  /// Campaign ID
  final int? campaignId;

  /// Template ID
  final int? templateId;

  /// Message ID
  final String? messageId;

  /// Whether this is a ghost push (silent notification)
  final bool isGhostPush;

  /// Additional data fields
  final Map<String, dynamic>? dataFields;

  const IterableNotification({
    this.campaignId,
    this.templateId,
    this.messageId,
    this.isGhostPush = false,
    this.dataFields,
  });

  /// Create a notification from a map
  factory IterableNotification.fromMap(Map<String, dynamic> map) {
    return IterableNotification(
      campaignId: map['campaignId'] as int?,
      templateId: map['templateId'] as int?,
      messageId: map['messageId'] as String?,
      isGhostPush: map['isGhostPush'] as bool? ?? false,
      dataFields: map['dataFields'] as Map<String, dynamic>?,
    );
  }

  /// Convert the notification to a map
  Map<String, dynamic> toMap() {
    return {
      if (campaignId != null) 'campaignId': campaignId,
      if (templateId != null) 'templateId': templateId,
      if (messageId != null) 'messageId': messageId,
      'isGhostPush': isGhostPush,
      if (dataFields != null) 'dataFields': dataFields,
    };
  }

  @override
  String toString() {
    return 'IterableNotification(campaignId: $campaignId, templateId: $templateId, messageId: $messageId)';
  }
}
