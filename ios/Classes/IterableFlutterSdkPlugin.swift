import Flutter
import UIKit
import IterableSDK

public class IterableFlutterSdkPlugin: NSObject, FlutterPlugin {
  private static var eventSink: FlutterEventSink?
  private static var urlHandler: ((URL, IterableActionContext) -> Bool)?
  private static var customActionHandler: ((IterableAction, IterableActionContext) -> Bool)?
  private static var cachedDeviceToken: String?
  
  public static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(name: "iterable_flutter_sdk", binaryMessenger: registrar.messenger())
    let eventChannel = FlutterEventChannel(name: "iterable_flutter_sdk_events", binaryMessenger: registrar.messenger())
    
    let instance = IterableFlutterSdkPlugin()
    registrar.addMethodCallDelegate(instance, channel: channel)
    eventChannel.setStreamHandler(instance)
  }

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "initialize":
      initialize(call, result: result)
    case "setEmail":
      setEmail(call, result: result)
    case "setUserId":
      setUserId(call, result: result)
    case "getEmail":
      getEmail(result: result)
    case "getUserId":
      getUserId(result: result)
    case "logout":
      logout(result: result)
    case "track":
      track(call, result: result)
    case "trackPurchase":
      trackPurchase(call, result: result)
    case "updateCart":
      updateCart(call, result: result)
    case "updateUser":
      updateUser(call, result: result)
    case "updateEmail":
      updateEmail(call, result: result)
    case "updateSubscriptions":
      updateSubscriptions(call, result: result)
    case "registerForPush":
      registerForPush(result: result)
    case "disablePush":
      disablePush(result: result)
    case "getToken":
      getToken(result: result)
    case "getInAppMessages":
      getInAppMessages(result: result)
    case "showMessage":
      showMessage(call, result: result)
    case "removeInAppMessage":
      removeInAppMessage(call, result: result)
    case "setInAppMessageRead":
      setInAppMessageRead(call, result: result)
    case "trackInAppOpen":
      trackInAppOpen(call, result: result)
    case "trackInAppClick":
      trackInAppClick(call, result: result)
    case "trackInAppClose":
      trackInAppClose(call, result: result)
    case "setAttributionInfo":
      setAttributionInfo(call, result: result)
    case "trackPushOpen":
      trackPushOpen(call, result: result)
    case "getLastPushPayload":
      getLastPushPayload(result: result)
    case "handleUniversalLink":
      handleUniversalLink(call, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
  
  private func initialize(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let apiKey = args["apiKey"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing API key", details: nil))
      return
    }
    
    let config = IterableConfig()
    
    if let pushIntegrationName = args["pushIntegrationName"] as? String {
      config.pushIntegrationName = pushIntegrationName
    }
    
    if let autoPushRegistration = args["autoPushRegistration"] as? Bool {
      config.autoPushRegistration = autoPushRegistration
    }
    
    // Note: logLevel is no longer a direct property in iOS SDK 6.6.6
    // It's now controlled via logDelegate. If log level control is needed,
    // implement a custom IterableLogDelegate
    // if let logLevel = args["logLevel"] as? Int {
    //   config.logDelegate = CustomLogDelegate(level: LogLevel(rawValue: logLevel) ?? .info)
    // }
    
    if let checkForDeferredDeeplink = args["checkForDeferredDeeplink"] as? Bool {
      config.checkForDeferredDeeplink = checkForDeferredDeeplink
    }
    
    if let inAppDisplayInterval = args["inAppDisplayInterval"] as? Double {
      config.inAppDisplayInterval = inAppDisplayInterval
    }
    
    // Set up URL handler
    config.urlDelegate = FlutterIterableURLDelegate { url, context in
      Self.sendEvent(type: "urlReceived", data: [
        "url": url.absoluteString,
        "context": self.actionContextToMap(context)
      ])
      return false
    }
    
    // Set up custom action handler
    config.customActionDelegate = FlutterIterableCustomActionDelegate { action, context in
      Self.sendEvent(type: "customActionReceived", data: [
        "action": self.actionToMap(action),
        "context": self.actionContextToMap(context)
      ])
      return false
    }
    
    IterableAPI.initialize(apiKey: apiKey, launchOptions: nil, config: config)
    result(nil)
  }
  
  private func setEmail(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let email = args["email"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing email", details: nil))
      return
    }
    // Use setEmail() method instead of property setter to trigger auto-registration
    IterableAPI.setEmail(email, nil, nil, nil, nil)
    result(nil)
  }
  
  private func setUserId(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let userId = args["userId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing userId", details: nil))
      return
    }
    // Use setUserId() method instead of property setter to trigger auto-registration
    IterableAPI.setUserId(userId, nil, nil, nil, nil)
    result(nil)
  }
  
  private func getEmail(result: @escaping FlutterResult) {
    result(IterableAPI.email)
  }
  
  private func getUserId(result: @escaping FlutterResult) {
    result(IterableAPI.userId)
  }
  
  private func logout(result: @escaping FlutterResult) {
    // Use setEmail() method to properly clear user identity
    IterableAPI.setEmail(nil, nil, nil, nil, nil)
    result(nil)
  }
  
  private func track(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let eventName = args["eventName"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing eventName", details: nil))
      return
    }
    
    let dataFields = args["dataFields"] as? [String: Any]
    IterableAPI.track(event: eventName, dataFields: dataFields)
    result(nil)
  }
  
  private func trackPurchase(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let total = args["total"] as? Double,
          let itemsArray = args["items"] as? [[String: Any]] else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing purchase data", details: nil))
      return
    }
    
    let items = itemsArray.compactMap { itemMap -> CommerceItem? in
      guard let id = itemMap["id"] as? String,
            let name = itemMap["name"] as? String,
            let price = itemMap["price"] as? Double,
            let quantity = itemMap["quantity"] as? Int else {
        return nil
      }
      return CommerceItem(
        id: id,
        name: name,
        price: NSNumber(value: price),
        quantity: UInt(quantity),
        sku: itemMap["sku"] as? String,
        description: itemMap["description"] as? String,
        url: itemMap["url"] as? String,
        imageUrl: itemMap["imageUrl"] as? String,
        categories: itemMap["categories"] as? [String],
        dataFields: itemMap["dataFields"] as? [String: Any]
      )
    }
    
    let dataFields = args["dataFields"] as? [String: Any]
    IterableAPI.track(purchase: NSNumber(value: total), items: items, dataFields: dataFields)
    result(nil)
  }
  
  private func updateCart(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let itemsArray = args["items"] as? [[String: Any]] else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing items", details: nil))
      return
    }
    
    let items = itemsArray.compactMap { itemMap -> CommerceItem? in
      guard let id = itemMap["id"] as? String,
            let name = itemMap["name"] as? String,
            let price = itemMap["price"] as? Double,
            let quantity = itemMap["quantity"] as? Int else {
        return nil
      }
      return CommerceItem(
        id: id,
        name: name,
        price: NSNumber(value: price),
        quantity: UInt(quantity),
        sku: itemMap["sku"] as? String,
        description: itemMap["description"] as? String,
        url: itemMap["url"] as? String,
        imageUrl: itemMap["imageUrl"] as? String,
        categories: itemMap["categories"] as? [String],
        dataFields: itemMap["dataFields"] as? [String: Any]
      )
    }
    
    IterableAPI.updateCart(items: items)
    result(nil)
  }
  
  private func updateUser(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let dataFields = args["dataFields"] as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing dataFields", details: nil))
      return
    }
    
    let mergeNestedObjects = args["mergeNestedObjects"] as? Bool ?? false
    IterableAPI.updateUser(dataFields, mergeNestedObjects: mergeNestedObjects)
    result(nil)
  }
  
  private func updateEmail(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let email = args["email"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing email", details: nil))
      return
    }
    // iOS SDK 6.6.6 requires onSuccess and onFailure parameters
    IterableAPI.updateEmail(email, onSuccess: nil, onFailure: nil)
    result(nil)
  }
  
  private func updateSubscriptions(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any] else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing arguments", details: nil))
      return
    }
    
    let emailListIds = (args["emailListIds"] as? [Int])?.map { NSNumber(value: $0) }
    let unsubscribedChannelIds = (args["unsubscribedChannelIds"] as? [Int])?.map { NSNumber(value: $0) }
    let unsubscribedMessageTypeIds = (args["unsubscribedMessageTypeIds"] as? [Int])?.map { NSNumber(value: $0) }
    let subscribedMessageTypeIds = (args["subscribedMessageTypeIds"] as? [Int])?.map { NSNumber(value: $0) }
    let campaignId = (args["campaignId"] as? Int).map { NSNumber(value: $0) }
    let templateId = (args["templateId"] as? Int).map { NSNumber(value: $0) }
    
    // iOS SDK 6.6.6 requires onSuccess and onFailure parameters
    IterableAPI.updateSubscriptions(
      emailListIds,
      unsubscribedChannelIds: unsubscribedChannelIds,
      unsubscribedMessageTypeIds: unsubscribedMessageTypeIds,
      subscribedMessageTypeIds: subscribedMessageTypeIds,
      campaignId: campaignId,
      templateId: templateId,
      onSuccess: nil,
      onFailure: nil
    )
    result(nil)
  }
  
  private func registerForPush(result: @escaping FlutterResult) {
    // With autoPushRegistration: true, this happens automatically when setEmail/setUserId is called
    // This method now just requests permissions (already done in AppDelegate)
    // The actual token registration is handled by the SDK when user identity is set
    result(nil)
  }
  
  // Public method to store device token for later retrieval
  public static func storeDeviceToken(_ token: Data) {
    let tokenParts = token.map { data in String(format: "%02.2hhx", data) }
    cachedDeviceToken = tokenParts.joined()
  }
  
  private func disablePush(result: @escaping FlutterResult) {
    IterableAPI.disableDeviceForCurrentUser()
    result(nil)
  }
  
  private func getToken(result: @escaping FlutterResult) {
    // Return cached device token (iOS SDK 6.6.6 doesn't expose it publicly)
    result(Self.cachedDeviceToken)
  }
  
  private func getInAppMessages(result: @escaping FlutterResult) {
    let messages = IterableAPI.inAppManager.getMessages().map { message -> [String: Any?] in
      return [
        "messageId": message.messageId,
        "campaignId": message.campaignId?.intValue,
        "read": message.read,
        "createdAt": message.createdAt?.timeIntervalSince1970,
        "expiresAt": message.expiresAt?.timeIntervalSince1970,
        "customPayload": message.customPayload,
        "priorityLevel": message.priorityLevel,
        "trigger": message.trigger.type.rawValue
      ]
    }
    result(messages)
  }
  
  private func showMessage(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    let consume = args["consume"] as? Bool ?? false
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      IterableAPI.inAppManager.show(message: message, consume: consume, callback: nil)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func removeInAppMessage(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      // consume parameter no longer exists in iOS SDK 6.6.6
      IterableAPI.inAppManager.remove(message: message, location: .inbox, source: .deleteButton)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func setInAppMessageRead(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      // Method signature changed in iOS SDK 6.6.6
      IterableAPI.inAppManager.set(read: true, forMessage: message)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func trackInAppOpen(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      // dataFields parameter removed in iOS SDK 6.6.6
      IterableAPI.track(inAppOpen: message, location: .inbox)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func trackInAppClick(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      // clickedUrl is now required (non-optional) and dataFields removed in iOS SDK 6.6.6
      let clickedUrl = args["clickedUrl"] as? String ?? ""
      IterableAPI.track(inAppClick: message, location: .inbox, clickedUrl: clickedUrl)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func trackInAppClose(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing messageId", details: nil))
      return
    }
    
    if let message = IterableAPI.inAppManager.getMessages().first(where: { $0.messageId == messageId }) {
      // API changed in iOS SDK 6.6.6: now uses source parameter instead of closeAction and dataFields
      let clickedUrl = args["clickedUrl"] as? String
      let source: InAppCloseSource = clickedUrl != nil ? .link : .back
      IterableAPI.track(inAppClose: message, location: .inbox, source: source, clickedUrl: clickedUrl)
      result(nil)
    } else {
      result(FlutterError(code: "MESSAGE_NOT_FOUND", message: "Message not found", details: nil))
    }
  }
  
  private func setAttributionInfo(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let campaignId = args["campaignId"] as? Int,
          let templateId = args["templateId"] as? Int,
          let messageId = args["messageId"] as? String else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing attribution info", details: nil))
      return
    }
    
    let attributionInfo = IterableAttributionInfo(
      campaignId: NSNumber(value: campaignId),
      templateId: NSNumber(value: templateId),
      messageId: messageId
    )
    // setAttributionInfo() method changed to property in iOS SDK 6.6.6
    IterableAPI.attributionInfo = attributionInfo
    result(nil)
  }
  
  private func trackPushOpen(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let campaignId = args["campaignId"] as? Int,
          let templateId = args["templateId"] as? Int else {
      result(FlutterError(code: "INVALID_ARGUMENTS", message: "Missing campaign or template ID", details: nil))
      return
    }
    
    let messageId = args["messageId"] as? String
    let dataFields = args["dataFields"] as? [String: Any]
    
    // iOS SDK 6.6.6 requires appAlreadyRunning parameter and non-optional messageId
    let appAlreadyRunning = UIApplication.shared.applicationState == .active
    let unwrappedMessageId = messageId ?? ""
    
    IterableAPI.track(
      pushOpen: campaignId as NSNumber,
      templateId: templateId as NSNumber,
      messageId: unwrappedMessageId,
      appAlreadyRunning: appAlreadyRunning,
      dataFields: dataFields
    )
    result(nil)
  }
  
  private func getLastPushPayload(result: @escaping FlutterResult) {
    result(IterableAPI.lastPushPayload)
  }
  
  private func handleUniversalLink(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let args = call.arguments as? [String: Any],
          let urlString = args["url"] as? String,
          let url = URL(string: urlString) else {
      result(false)
      return
    }
    
    let handled = IterableAPI.handle(universalLink: url)
    result(handled)
  }
  
  // Helper methods
  private func actionToMap(_ action: IterableAction) -> [String: Any] {
    var map: [String: Any] = [
      "type": action.type
    ]
    if let data = action.data {
      map["data"] = data
    }
    if let userInput = action.userInput {
      map["userInput"] = userInput
    }
    return map
  }
  
  private func actionContextToMap(_ context: IterableActionContext) -> [String: Any] {
    var map: [String: Any] = [:]
    
    // In iOS SDK 6.6.6, action and source are non-optional properties
    map["action"] = actionToMap(context.action)
    map["source"] = sourceToString(context.source)
    
    return map
  }
  
  private func sourceToString(_ source: IterableActionSource) -> String {
    switch source {
    case .push:
      return "push"
    case .inApp:
      return "inApp"
    case .universalLink:
      return "universalLink"
    @unknown default:
      return "unknown"
    }
  }
  
  private static func sendEvent(type: String, data: [String: Any]) {
    guard let sink = eventSink else { return }
    sink([
      "type": type,
      "data": data
    ])
  }
}

// Event channel handler
extension IterableFlutterSdkPlugin: FlutterStreamHandler {
  public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    Self.eventSink = events
    return nil
  }
  
  public func onCancel(withArguments arguments: Any?) -> FlutterError? {
    Self.eventSink = nil
    return nil
  }
}

// URL delegate wrapper
class FlutterIterableURLDelegate: NSObject, IterableURLDelegate {
  private let handler: (URL, IterableActionContext) -> Bool
  
  init(handler: @escaping (URL, IterableActionContext) -> Bool) {
    self.handler = handler
    super.init()
  }
  
  func handle(iterableURL url: URL, inContext context: IterableActionContext) -> Bool {
    return handler(url, context)
  }
}

// Custom action delegate wrapper
class FlutterIterableCustomActionDelegate: NSObject, IterableCustomActionDelegate {
  private let handler: (IterableAction, IterableActionContext) -> Bool
  
  init(handler: @escaping (IterableAction, IterableActionContext) -> Bool) {
    self.handler = handler
    super.init()
  }
  
  func handle(iterableCustomAction action: IterableAction, inContext context: IterableActionContext) -> Bool {
    return handler(action, context)
  }
}
