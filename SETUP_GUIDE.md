# Iterable Flutter SDK Setup Guide

This guide will help you set up the Iterable Flutter SDK in your Flutter application.

## Prerequisites

- Flutter 3.0.0 or higher
- Dart 3.0.0 or higher
- iOS 13.4+ (for iOS apps)
- Android API level 21+ (for Android apps)
- An Iterable account with an API key

## Installation

### 1. Add the dependency

Add this to your `pubspec.yaml` file:

```yaml
dependencies:
  iterable_flutter_sdk: ^0.1.0
```

Then run:

```bash
flutter pub get
```

### 2. iOS Setup

#### Update Podfile

Navigate to your iOS directory and update your `Podfile`:

```ruby
# At the top of the file, before the target
use_frameworks! :linkage => :dynamic

platform :ios, '13.4'

target 'Runner' do
  use_frameworks!
  use_modular_headers!

  flutter_install_all_ios_pods File.dirname(File.realpath(__FILE__))
  
  # Add the Iterable SDK
  pod 'IterableSDK', '~> 6.6.3'
end
```

#### Install Pods

```bash
cd ios
pod install
cd ..
```

#### Enable Push Notifications

1. Open your project in Xcode
2. Select your project in the navigator
3. Select your app target
4. Go to "Signing & Capabilities"
5. Click "+ Capability"
6. Add "Push Notifications"
7. Add "Background Modes" and enable "Remote notifications"

#### Update AppDelegate

Update your `ios/Runner/AppDelegate.swift`:

```swift
import UIKit
import Flutter
import IterableSDK

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    
    // Request notification permissions
    if #available(iOS 10.0, *) {
      UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .badge, .sound]) { granted, error in
        if granted {
          DispatchQueue.main.async {
            UIApplication.shared.registerForRemoteNotifications()
          }
        }
      }
    }
    
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
  
  override func application(_ application: UIApplication, didRegisterForRemoteNotificationsWithDeviceToken deviceToken: Data) {
    IterableAPI.register(token: deviceToken)
  }
  
  override func application(_ application: UIApplication, didReceiveRemoteNotification userInfo: [AnyHashable : Any], fetchCompletionHandler completionHandler: @escaping (UIBackgroundFetchResult) -> Void) {
    IterableAppIntegration.application(application, didReceiveRemoteNotification: userInfo, fetchCompletionHandler: completionHandler)
  }
}
```

### 3. Android Setup

#### Update build.gradle files

##### Project-level build.gradle (`android/build.gradle`)

```gradle
buildscript {
    ext.kotlin_version = '1.9.0'
    repositories {
        google()
        mavenCentral()
    }

    dependencies {
        classpath 'com.android.tools.build:gradle:8.1.0'
        classpath "org.jetbrains.kotlin:kotlin-gradle-plugin:$kotlin_version"
        // Add Google Services (if using Firebase for push)
        classpath 'com.google.gms:google-services:4.4.0'
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
```

##### App-level build.gradle (`android/app/build.gradle`)

```gradle
plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
    // Add if using Firebase
    id "com.google.gms.google-services"
}

android {
    namespace "com.yourcompany.yourapp"
    compileSdk 34

    defaultConfig {
        applicationId "com.yourcompany.yourapp"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0"
    }
}

dependencies {
    // Add Iterable SDK
    implementation 'com.iterable:iterableapi:3.6.2'
    
    // Add Firebase Messaging (for push notifications)
    implementation 'com.google.firebase:firebase-messaging:23.4.0'
}
```

#### Setup Firebase (for Push Notifications)

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select an existing one
3. Add your Android app to the project
4. Download `google-services.json`
5. Place it in `android/app/`

#### Update AndroidManifest.xml

Update `android/app/src/main/AndroidManifest.xml`:

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <!-- Add permissions -->
    <uses-permission android:name="android.permission.INTERNET" />
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS" />

    <application
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:label="Your App Name">
        
        <!-- Add Iterable push notification service -->
        <service
            android:name="com.iterable.iterableapi.IterableFirebaseMessagingService"
            android:exported="false">
            <intent-filter>
                <action android:name="com.google.firebase.MESSAGING_EVENT" />
            </intent-filter>
        </service>
        
        <!-- Your other components -->
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
            
            <!-- Add deep link handling -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" />
                <data android:host="your-domain.com" />
            </intent-filter>
        </activity>
        
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
</manifest>
```

## Initialize the SDK

In your main Dart file (e.g., `lib/main.dart`):

```dart
import 'package:flutter/material.dart';
import 'package:iterable_flutter_sdk/iterable_flutter_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Iterable SDK
  await IterableFlutterSdk.initialize(
    apiKey: 'YOUR_API_KEY',  // Replace with your actual API key
    config: IterableConfig(
      pushIntegrationName: 'your-push-integration-name',
      autoPushRegistration: true,
      logLevel: 2,  // 0=Error, 1=Warning, 2=Info, 3=Debug
    ),
  );
  
  // Set up URL handler for deep links
  IterableFlutterSdk.setUrlHandler((url, context) {
    print('Received URL: $url');
    // Handle your deep links here
    return true;  // Return true if handled, false otherwise
  });
  
  // Set up custom action handler
  IterableFlutterSdk.setCustomActionHandler((action, context) {
    print('Received action: ${action.type}');
    // Handle your custom actions here
    return true;  // Return true if handled, false otherwise
  });
  
  runApp(const MyApp());
}
```

## Set User Identity

Before sending events or updating user profiles, set the user's identity:

```dart
// Set user email
await IterableFlutterSdk.setEmail('user@example.com');

// OR set user ID
await IterableFlutterSdk.setUserId('user-12345');
```

## Test Your Setup

### Test Event Tracking

```dart
await IterableFlutterSdk.track(
  eventName: 'test_event',
  dataFields: {
    'timestamp': DateTime.now().toIso8601String(),
    'source': 'mobile_app',
  },
);
```

### Test Push Registration

```dart
await IterableFlutterSdk.registerForPush();
final token = await IterableFlutterSdk.getToken();
print('Device token: $token');
```

## Troubleshooting

### iOS

**Problem**: Pod install fails  
**Solution**: 
- Make sure you have CocoaPods installed: `sudo gem install cocoapods`
- Try `pod repo update` before `pod install`
- Delete `Podfile.lock` and `Pods` directory, then run `pod install` again

**Problem**: Push notifications not working  
**Solution**:
- Verify Push Notifications capability is enabled in Xcode
- Check that you have a valid APNs certificate in your Iterable project
- Test on a physical device (push doesn't work on simulator)

### Android

**Problem**: Build fails with dependency conflicts  
**Solution**:
- Make sure all dependency versions are compatible
- Try `flutter clean` and rebuild
- Check that `google-services.json` is in the correct location

**Problem**: Push notifications not working  
**Solution**:
- Verify Firebase is properly configured
- Check that Server Key is added to Iterable project settings
- Test on a physical device with Google Play Services

### Common Issues

**Problem**: "API key is required"  
**Solution**: Make sure you're calling `initialize()` before any other SDK methods

**Problem**: Events not appearing in Iterable  
**Solution**: 
- Verify your API key is correct
- Check that user email or user ID is set
- Check network connectivity
- Look for errors in console logs

## Next Steps

- Read the [full documentation](README.md)
- Explore the [example app](example/)
- Check out [Iterable's documentation](https://support.iterable.com/hc/en-us/categories/360002482512-Developers)

## Getting Help

- Check existing [GitHub issues](https://github.com/Iterable/iterable-flutter-sdk/issues)
- Create a new issue if you find a bug
- Contact your Iterable customer success manager
- Visit [Iterable Support](https://support.iterable.com/)
