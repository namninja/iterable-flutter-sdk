/// Attribution information for tracking campaign performance
class IterableAttributionInfo {
  /// Campaign ID
  final int campaignId;

  /// Template ID
  final int templateId;

  /// Message ID
  final String messageId;

  const IterableAttributionInfo({
    required this.campaignId,
    required this.templateId,
    required this.messageId,
  });

  /// Create attribution info from a map
  factory IterableAttributionInfo.fromMap(Map<String, dynamic> map) {
    return IterableAttributionInfo(
      campaignId: map['campaignId'] as int,
      templateId: map['templateId'] as int,
      messageId: map['messageId'] as String,
    );
  }

  /// Convert the attribution info to a map
  Map<String, dynamic> toMap() {
    return {
      'campaignId': campaignId,
      'templateId': templateId,
      'messageId': messageId,
    };
  }

  @override
  String toString() {
    return 'IterableAttributionInfo(campaignId: $campaignId, templateId: $templateId, messageId: $messageId)';
  }
}
