/// Represents an in-app message from Iterable
class IterableInAppMessage {
  /// Unique identifier for the message
  final String messageId;

  /// Campaign ID associated with the message
  final int? campaignId;

  /// Whether the message has been read
  final bool read;

  /// When the message was created (timestamp in milliseconds)
  final int? createdAt;

  /// When the message expires (timestamp in milliseconds)
  final int? expiresAt;

  /// Custom data associated with the message
  final Map<String, dynamic>? customPayload;

  /// Priority level of the message
  final double? priorityLevel;

  /// Trigger type for the message
  final String? trigger;

  const IterableInAppMessage({
    required this.messageId,
    this.campaignId,
    this.read = false,
    this.createdAt,
    this.expiresAt,
    this.customPayload,
    this.priorityLevel,
    this.trigger,
  });

  /// Create an in-app message from a map
  factory IterableInAppMessage.fromMap(Map<String, dynamic> map) {
    return IterableInAppMessage(
      messageId: map['messageId'] as String,
      campaignId: map['campaignId'] as int?,
      read: map['read'] as bool? ?? false,
      createdAt: map['createdAt'] as int?,
      expiresAt: map['expiresAt'] as int?,
      customPayload: map['customPayload'] as Map<String, dynamic>?,
      priorityLevel: map['priorityLevel'] as double?,
      trigger: map['trigger'] as String?,
    );
  }

  /// Convert the in-app message to a map
  Map<String, dynamic> toMap() {
    return {
      'messageId': messageId,
      if (campaignId != null) 'campaignId': campaignId,
      'read': read,
      if (createdAt != null) 'createdAt': createdAt,
      if (expiresAt != null) 'expiresAt': expiresAt,
      if (customPayload != null) 'customPayload': customPayload,
      if (priorityLevel != null) 'priorityLevel': priorityLevel,
      if (trigger != null) 'trigger': trigger,
    };
  }

  @override
  String toString() {
    return 'IterableInAppMessage(messageId: $messageId, campaignId: $campaignId, read: $read)';
  }
}
