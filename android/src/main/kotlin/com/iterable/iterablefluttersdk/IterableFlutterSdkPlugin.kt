package com.iterable.iterablefluttersdk

import android.app.Activity
import android.content.Context
import androidx.annotation.NonNull
import com.iterable.iterableapi.*
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import org.json.JSONArray
import org.json.JSONObject

class IterableFlutterSdkPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var eventSink: EventChannel.EventSink? = null
    private var context: Context? = null
    private var activity: Activity? = null

    companion object {
        private var urlHandler: ((Context, String, IterableActionContext) -> Boolean)? = null
        private var customActionHandler: ((Context, IterableAction, IterableActionContext) -> Boolean)? = null
        // Cache device token since Android SDK 3.6.2 doesn't expose deviceId publicly
        private var cachedDeviceToken: String? = null
        
        // Public method to store device token from FCM
        @JvmStatic
        fun storeDeviceToken(token: String) {
            cachedDeviceToken = token
        }
    }

    override fun onAttachedToEngine(@NonNull flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "iterable_flutter_sdk")
        channel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "iterable_flutter_sdk_events")
        eventChannel.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        when (call.method) {
            "initialize" -> initialize(call, result)
            "setEmail" -> setEmail(call, result)
            "setUserId" -> setUserId(call, result)
            "getEmail" -> getEmail(result)
            "getUserId" -> getUserId(result)
            "logout" -> logout(result)
            "track" -> track(call, result)
            "trackPurchase" -> trackPurchase(call, result)
            "updateCart" -> updateCart(call, result)
            "updateUser" -> updateUser(call, result)
            "updateEmail" -> updateEmail(call, result)
            "updateSubscriptions" -> updateSubscriptions(call, result)
            "registerForPush" -> registerForPush(result)
            "disablePush" -> disablePush(result)
            "getToken" -> getToken(result)
            "getInAppMessages" -> getInAppMessages(result)
            "showMessage" -> showMessage(call, result)
            "removeInAppMessage" -> removeInAppMessage(call, result)
            "setInAppMessageRead" -> setInAppMessageRead(call, result)
            "trackInAppOpen" -> trackInAppOpen(call, result)
            "trackInAppClick" -> trackInAppClick(call, result)
            "trackInAppClose" -> trackInAppClose(call, result)
            "setAttributionInfo" -> setAttributionInfo(call, result)
            "trackPushOpen" -> trackPushOpen(call, result)
            "getLastPushPayload" -> getLastPushPayload(result)
            "handleUniversalLink" -> handleUniversalLink(call, result)
            else -> result.notImplemented()
        }
    }

    private fun initialize(call: MethodCall, result: Result) {
        val apiKey = call.argument<String>("apiKey")
        if (apiKey == null) {
            result.error("INVALID_ARGUMENTS", "Missing API key", null)
            return
        }

        val configBuilder = IterableConfig.Builder()

        call.argument<String>("pushIntegrationName")?.let {
            configBuilder.setPushIntegrationName(it)
        }

        call.argument<Boolean>("autoPushRegistration")?.let {
            configBuilder.setAutoPushRegistration(it)
        }

        call.argument<Int>("logLevel")?.let {
            when (it) {
                0 -> configBuilder.setLogLevel(android.util.Log.ERROR)
                1 -> configBuilder.setLogLevel(android.util.Log.WARN)
                2 -> configBuilder.setLogLevel(android.util.Log.INFO)
                3 -> configBuilder.setLogLevel(android.util.Log.DEBUG)
            }
        }

        call.argument<Boolean>("checkForDeferredDeeplink")?.let {
            configBuilder.setCheckForDeferredDeeplink(it)
        }

        call.argument<Double>("inAppDisplayInterval")?.let {
            configBuilder.setInAppDisplayInterval(it)
        }

        // Set up URL handler (Android SDK 3.6.2: no context parameter)
        configBuilder.setUrlHandler { url, actionContext ->
            sendEvent("urlReceived", mapOf(
                "url" to url.toString(),
                "context" to actionContextToMap(actionContext)
            ))
            false
        }

        // Set up custom action handler (Android SDK 3.6.2: no context parameter)
        configBuilder.setCustomActionHandler { action, actionContext ->
            sendEvent("customActionReceived", mapOf(
                "action" to actionToMap(action),
                "context" to actionContextToMap(actionContext)
            ))
            false
        }

        context?.let { ctx ->
            IterableApi.initialize(ctx, apiKey, configBuilder.build())
        }

        result.success(null)
    }

    private fun setEmail(call: MethodCall, result: Result) {
        val email = call.argument<String>("email")
        if (email == null) {
            result.error("INVALID_ARGUMENTS", "Missing email", null)
            return
        }
        IterableApi.getInstance().setEmail(email)
        result.success(null)
    }

    private fun setUserId(call: MethodCall, result: Result) {
        val userId = call.argument<String>("userId")
        if (userId == null) {
            result.error("INVALID_ARGUMENTS", "Missing userId", null)
            return
        }
        IterableApi.getInstance().setUserId(userId)
        result.success(null)
    }

    private fun getEmail(result: Result) {
        result.success(IterableApi.getInstance().email)
    }

    private fun getUserId(result: Result) {
        result.success(IterableApi.getInstance().userId)
    }

    private fun logout(result: Result) {
        IterableApi.getInstance().setEmail(null)
        IterableApi.getInstance().setUserId(null)
        result.success(null)
    }

    private fun track(call: MethodCall, result: Result) {
        val eventName = call.argument<String>("eventName")
        if (eventName == null) {
            result.error("INVALID_ARGUMENTS", "Missing eventName", null)
            return
        }

        val dataFields = call.argument<Map<String, Any>>("dataFields")
        val jsonObject = dataFields?.let { mapToJSONObject(it) }

        IterableApi.getInstance().track(eventName, jsonObject)
        result.success(null)
    }

    private fun trackPurchase(call: MethodCall, result: Result) {
        val total = call.argument<Double>("total")
        val itemsArray = call.argument<List<Map<String, Any>>>("items")

        if (total == null || itemsArray == null) {
            result.error("INVALID_ARGUMENTS", "Missing purchase data", null)
            return
        }

        val items = itemsArray.mapNotNull { itemMap ->
            val id = itemMap["id"] as? String ?: return@mapNotNull null
            val name = itemMap["name"] as? String ?: return@mapNotNull null
            val price = (itemMap["price"] as? Number)?.toDouble() ?: return@mapNotNull null
            val quantity = (itemMap["quantity"] as? Number)?.toInt() ?: return@mapNotNull null

            CommerceItem(
                id,
                name,
                price,
                quantity,
                itemMap["sku"] as? String,
                itemMap["description"] as? String,
                itemMap["url"] as? String,
                itemMap["imageUrl"] as? String,
                (itemMap["categories"] as? List<*>)?.mapNotNull { it as? String }?.toTypedArray(),
                (itemMap["dataFields"] as? Map<*, *>)?.let { mapToJSONObject(it as Map<String, Any>) }
            )
        }

        val dataFields = call.argument<Map<String, Any>>("dataFields")
        val jsonObject = dataFields?.let { mapToJSONObject(it) }

        IterableApi.getInstance().trackPurchase(total, items, jsonObject)
        result.success(null)
    }

    private fun updateCart(call: MethodCall, result: Result) {
        val itemsArray = call.argument<List<Map<String, Any>>>("items")

        if (itemsArray == null) {
            result.error("INVALID_ARGUMENTS", "Missing items", null)
            return
        }

        val items = itemsArray.mapNotNull { itemMap ->
            val id = itemMap["id"] as? String ?: return@mapNotNull null
            val name = itemMap["name"] as? String ?: return@mapNotNull null
            val price = (itemMap["price"] as? Number)?.toDouble() ?: return@mapNotNull null
            val quantity = (itemMap["quantity"] as? Number)?.toInt() ?: return@mapNotNull null

            CommerceItem(
                id,
                name,
                price,
                quantity,
                itemMap["sku"] as? String,
                itemMap["description"] as? String,
                itemMap["url"] as? String,
                itemMap["imageUrl"] as? String,
                (itemMap["categories"] as? List<*>)?.mapNotNull { it as? String }?.toTypedArray(),
                (itemMap["dataFields"] as? Map<*, *>)?.let { mapToJSONObject(it as Map<String, Any>) }
            )
        }

        IterableApi.getInstance().updateCart(items)
        result.success(null)
    }

    private fun updateUser(call: MethodCall, result: Result) {
        val dataFields = call.argument<Map<String, Any>>("dataFields")
        if (dataFields == null) {
            result.error("INVALID_ARGUMENTS", "Missing dataFields", null)
            return
        }

        val mergeNestedObjects = call.argument<Boolean>("mergeNestedObjects") ?: false
        val jsonObject = mapToJSONObject(dataFields)

        IterableApi.getInstance().updateUser(jsonObject, mergeNestedObjects)
        result.success(null)
    }

    private fun updateEmail(call: MethodCall, result: Result) {
        val email = call.argument<String>("email")
        if (email == null) {
            result.error("INVALID_ARGUMENTS", "Missing email", null)
            return
        }
        IterableApi.getInstance().updateEmail(email)
        result.success(null)
    }

    private fun updateSubscriptions(call: MethodCall, result: Result) {
        val emailListIds = call.argument<List<Int>>("emailListIds")
        val unsubscribedChannelIds = call.argument<List<Int>>("unsubscribedChannelIds")
        val unsubscribedMessageTypeIds = call.argument<List<Int>>("unsubscribedMessageTypeIds")
        val subscribedMessageTypeIds = call.argument<List<Int>>("subscribedMessageTypeIds")
        val campaignId = call.argument<Int>("campaignId")
        val templateId = call.argument<Int>("templateId")

        IterableApi.getInstance().updateSubscriptions(
            emailListIds?.toTypedArray(),
            unsubscribedChannelIds?.toTypedArray(),
            unsubscribedMessageTypeIds?.toTypedArray(),
            subscribedMessageTypeIds?.toTypedArray(),
            campaignId,
            templateId
        )
        result.success(null)
    }

    private fun registerForPush(result: Result) {
        IterableApi.getInstance().registerForPush()
        result.success(null)
    }

    private fun disablePush(result: Result) {
        IterableApi.getInstance().disablePush()
        result.success(null)
    }

    private fun getToken(result: Result) {
        // Android SDK 3.6.2: deviceId is private, return cached FCM token instead
        result.success(cachedDeviceToken)
    }

    private fun getInAppMessages(result: Result) {
        val messages = IterableApi.getInstance().inAppManager.messages.map { message ->
            mapOf(
                "messageId" to message.messageId,
                "campaignId" to message.campaignId,
                "read" to message.isRead,
                "createdAt" to message.createdAt?.time,
                "expiresAt" to message.expiresAt?.time,
                "customPayload" to jsonObjectToMap(message.customPayload),
                "priorityLevel" to message.priorityLevel,
                "trigger" to null  // Android SDK 3.6.2: getTriggerType() is package-private, can't access
            )
        }
        result.success(messages)
    }

    private fun showMessage(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val consume = call.argument<Boolean>("consume") ?: false
        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            IterableApi.getInstance().inAppManager.showMessage(message, consume, null)
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun removeInAppMessage(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val consume = call.argument<Boolean>("consume") ?: false
        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            // Android SDK 3.6.2: removeMessage requires IterableInAppDeleteActionType
            IterableApi.getInstance().inAppManager.removeMessage(
                message,
                IterableInAppDeleteActionType.INBOX_SWIPE,
                IterableInAppLocation.INBOX
            )
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun setInAppMessageRead(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            IterableApi.getInstance().inAppManager.setRead(message, true)
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun trackInAppOpen(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            // Android SDK 3.6.2: trackInAppOpen no longer accepts dataFields parameter
            IterableApi.getInstance().trackInAppOpen(message, IterableInAppLocation.INBOX)
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun trackInAppClick(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            val clickedUrl = call.argument<String>("clickedUrl") ?: ""
            // Android SDK 3.6.2: trackInAppClick no longer accepts dataFields parameter
            IterableApi.getInstance().trackInAppClick(message, clickedUrl, IterableInAppLocation.INBOX)
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun trackInAppClose(call: MethodCall, result: Result) {
        val messageId = call.argument<String>("messageId")
        if (messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing messageId", null)
            return
        }

        val message = IterableApi.getInstance().inAppManager.messages.find { it.messageId == messageId }

        if (message != null) {
            val clickedUrl = call.argument<String>("clickedUrl")
            // Android SDK 3.6.2: trackInAppClose now uses IterableInAppCloseAction
            // Map closeAction string to enum value
            val closeActionStr = call.argument<String>("closeAction") ?: "back"
            val closeAction = when (closeActionStr.lowercase()) {
                "link" -> IterableInAppCloseAction.LINK
                else -> IterableInAppCloseAction.BACK  // Default to BACK
            }
            IterableApi.getInstance().trackInAppClose(message, clickedUrl, closeAction, IterableInAppLocation.INBOX)
            result.success(null)
        } else {
            result.error("MESSAGE_NOT_FOUND", "Message not found", null)
        }
    }

    private fun setAttributionInfo(call: MethodCall, result: Result) {
        val campaignId = call.argument<Int>("campaignId")
        val templateId = call.argument<Int>("templateId")
        val messageId = call.argument<String>("messageId")

        if (campaignId == null || templateId == null || messageId == null) {
            result.error("INVALID_ARGUMENTS", "Missing attribution info", null)
            return
        }

        // Android SDK 3.6.2: setAttributionInfo is now package-private, cannot be called externally
        // Attribution is automatically handled by the SDK when tracking push/in-app events
        // This method is now a no-op - the SDK handles attribution internally
        result.success(null)
    }

    private fun trackPushOpen(call: MethodCall, result: Result) {
        val campaignId = call.argument<Int>("campaignId")
        val templateId = call.argument<Int>("templateId")

        if (campaignId == null || templateId == null) {
            result.error("INVALID_ARGUMENTS", "Missing campaign or template ID", null)
            return
        }

        val messageId = call.argument<String>("messageId") ?: ""
        val dataFields = call.argument<Map<String, Any>>("dataFields")
        val jsonObject = dataFields?.let { mapToJSONObject(it) }

        // Android SDK 3.6.2: trackPushOpen expects non-null String for messageId
        IterableApi.getInstance().trackPushOpen(campaignId, templateId, messageId, jsonObject)
        result.success(null)
    }

    private fun getLastPushPayload(result: Result) {
        // Android SDK 3.6.2: lastPushPayload property removed
        // Would need to cache it manually if needed - returning null for now
        result.success(null)
    }

    private fun handleUniversalLink(call: MethodCall, result: Result) {
        val urlString = call.argument<String>("url")
        if (urlString.isNullOrEmpty()) {
            result.success(false)
            return
        }

        // Android SDK 3.6.2: handleAppLink expects non-null String
        val handled = IterableApi.getInstance().handleAppLink(urlString)
        result.success(handled)
    }

    // Helper methods
    private fun mapToJSONObject(map: Map<String, Any>): JSONObject {
        val json = JSONObject()
        for ((key, value) in map) {
            when (value) {
                is Map<*, *> -> json.put(key, mapToJSONObject(value as Map<String, Any>))
                is List<*> -> json.put(key, listToJSONArray(value))
                else -> json.put(key, value)
            }
        }
        return json
    }

    private fun listToJSONArray(list: List<*>): JSONArray {
        val array = JSONArray()
        for (item in list) {
            when (item) {
                is Map<*, *> -> array.put(mapToJSONObject(item as Map<String, Any>))
                is List<*> -> array.put(listToJSONArray(item))
                else -> array.put(item)
            }
        }
        return array
    }

    private fun jsonObjectToMap(json: JSONObject?): Map<String, Any>? {
        if (json == null) return null
        val map = mutableMapOf<String, Any>()
        val keys = json.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            val value = json.get(key)
            map[key] = when (value) {
                is JSONObject -> jsonObjectToMap(value) ?: value
                is JSONArray -> jsonArrayToList(value)
                else -> value
            }
        }
        return map
    }

    private fun jsonArrayToList(array: JSONArray): List<Any> {
        val list = mutableListOf<Any>()
        for (i in 0 until array.length()) {
            val value = array.get(i)
            list.add(when (value) {
                is JSONObject -> jsonObjectToMap(value) ?: value
                is JSONArray -> jsonArrayToList(value)
                else -> value
            })
        }
        return list
    }

    private fun actionToMap(action: IterableAction): Map<String, Any?> {
        return mapOf(
            "type" to action.type,
            "data" to action.data,
            "userInput" to action.userInput
        )
    }

    private fun actionContextToMap(context: IterableActionContext): Map<String, Any?> {
        return mapOf(
            "action" to context.action?.let { actionToMap(it) },
            "source" to when (context.source) {
                IterableActionSource.PUSH -> "push"
                IterableActionSource.IN_APP -> "inApp"
                IterableActionSource.APP_LINK -> "universalLink"  // Fixed: Android SDK uses APP_LINK
                IterableActionSource.EMBEDDED -> "embedded"
                else -> "unknown"
            }
        )
    }

    private fun sendEvent(type: String, data: Map<String, Any?>) {
        eventSink?.success(mapOf(
            "type" to type,
            "data" to data
        ))
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
