/// Represents a custom action from Iterable
class IterableAction {
  /// The type of action
  final String type;

  /// Optional data associated with the action
  final Map<String, dynamic>? data;

  /// Optional user input for the action
  final String? userInput;

  const IterableAction({
    required this.type,
    this.data,
    this.userInput,
  });

  /// Create an action from a map
  factory IterableAction.fromMap(Map<String, dynamic> map) {
    return IterableAction(
      type: map['type'] as String,
      data: map['data'] as Map<String, dynamic>?,
      userInput: map['userInput'] as String?,
    );
  }

  /// Convert the action to a map
  Map<String, dynamic> toMap() {
    return {
      'type': type,
      if (data != null) 'data': data,
      if (userInput != null) 'userInput': userInput,
    };
  }

  @override
  String toString() {
    return 'IterableAction(type: $type, data: $data, userInput: $userInput)';
  }
}

/// Context information for an action
class IterableActionContext {
  /// The action being performed
  final IterableAction? action;

  /// The source of the action (push, inApp, etc.)
  final IterableActionSource? source;

  const IterableActionContext({
    this.action,
    this.source,
  });

  /// Create a context from a map
  factory IterableActionContext.fromMap(Map<String, dynamic> map) {
    return IterableActionContext(
      action: map['action'] != null
          ? IterableAction.fromMap(map['action'] as Map<String, dynamic>)
          : null,
      source: map['source'] != null
          ? IterableActionSource.fromString(map['source'] as String)
          : null,
    );
  }

  /// Convert the context to a map
  Map<String, dynamic> toMap() {
    return {
      if (action != null) 'action': action!.toMap(),
      if (source != null) 'source': source!.toString(),
    };
  }

  @override
  String toString() {
    return 'IterableActionContext(action: $action, source: $source)';
  }
}

/// Source of an action
enum IterableActionSource {
  push,
  inApp,
  universalLink,
  unknown;

  /// Create action source from string
  static IterableActionSource fromString(String value) {
    switch (value.toLowerCase()) {
      case 'push':
        return IterableActionSource.push;
      case 'inapp':
        return IterableActionSource.inApp;
      case 'universallink':
        return IterableActionSource.universalLink;
      default:
        return IterableActionSource.unknown;
    }
  }

  @override
  String toString() {
    switch (this) {
      case IterableActionSource.push:
        return 'push';
      case IterableActionSource.inApp:
        return 'inApp';
      case IterableActionSource.universalLink:
        return 'universalLink';
      case IterableActionSource.unknown:
        return 'unknown';
    }
  }
}
