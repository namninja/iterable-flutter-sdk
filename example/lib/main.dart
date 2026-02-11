import 'package:flutter/material.dart';
import 'package:iterable_flutter_sdk/iterable_flutter_sdk.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _initialized = false;
  String? _email;
  String? _userId;
  List<IterableInAppMessage> _inAppMessages = [];
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _eventNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initializeSDK();
  }

  Future<void> _initializeSDK() async {
    try {
      // Initialize the SDK with your API key
      await IterableFlutterSdk.initialize(
        apiKey: 'YOUR_API_KEY', // Replace with your actual API key
        config: IterableConfig(
          pushIntegrationName: 'my-push-integration',
          autoPushRegistration: true,
          enableEmbeddedMessaging: true,
          logLevel: 3, // Debug level
        ),
      );

      // Set up URL handler
      IterableFlutterSdk.setUrlHandler((url, context) {
        debugPrint('Received URL: $url');
        // Handle deep links here
        return true;
      });

      // Set up custom action handler
      IterableFlutterSdk.setCustomActionHandler((action, context) {
        debugPrint('Received custom action: ${action.type}');
        // Handle custom actions here
        return true;
      });

      setState(() {
        _initialized = true;
      });

      _refreshUserInfo();
    } catch (e) {
      debugPrint('Error initializing SDK: $e');
    }
  }

  Future<void> _refreshUserInfo() async {
    final email = await IterableFlutterSdk.getEmail();
    final userId = await IterableFlutterSdk.getUserId();
    setState(() {
      _email = email;
      _userId = userId;
    });
  }

  Future<void> _setEmail() async {
    if (_emailController.text.isNotEmpty) {
      await IterableFlutterSdk.setEmail(_emailController.text);
      _refreshUserInfo();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Email set successfully')),
        );
      }
    }
  }

  Future<void> _trackEvent() async {
    if (_eventNameController.text.isNotEmpty) {
      await IterableFlutterSdk.track(
        eventName: _eventNameController.text,
        dataFields: {
          'timestamp': DateTime.now().toIso8601String(),
          'source': 'example_app',
        },
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Tracked event: ${_eventNameController.text}')),
        );
      }
    }
  }

  Future<void> _updateUserProfile() async {
    await IterableFlutterSdk.updateUser(
      dataFields: {
        'firstName': 'John',
        'lastName': 'Doe',
        'age': 30,
        'preferences': {
          'notifications': true,
          'newsletter': true,
        },
      },
      mergeNestedObjects: true,
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('User profile updated')),
      );
    }
  }

  Future<void> _trackPurchase() async {
    await IterableFlutterSdk.trackPurchase(
      total: 99.99,
      items: [
        CommerceItem(
          id: 'prod-123',
          name: 'Example Product',
          price: 99.99,
          quantity: 1,
          sku: 'SKU-123',
          categories: ['Electronics', 'Gadgets'],
        ),
      ],
      dataFields: {
        'orderNumber': 'ORD-12345',
      },
    );
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Purchase tracked')),
      );
    }
  }

  Future<void> _getInAppMessages() async {
    final messages = await IterableFlutterSdk.getInAppMessages();
    setState(() {
      _inAppMessages = messages;
    });
  }

  Future<void> _registerForPush() async {
    await IterableFlutterSdk.registerForPush();
    final token = await IterableFlutterSdk.getToken();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Registered for push. Token: ${token ?? "null"}')),
      );
    }
  }

  Future<void> _logout() async {
    await IterableFlutterSdk.logout();
    _refreshUserInfo();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Logged out')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Iterable Flutter SDK Example'),
          backgroundColor: Colors.blue,
        ),
        body: _initialized
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'User Info',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text('Email: ${_email ?? "Not set"}'),
                            Text('User ID: ${_userId ?? "Not set"}'),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _setEmail,
                              child: const Text('Set Email'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            TextField(
                              controller: _eventNameController,
                              decoration: const InputDecoration(
                                labelText: 'Event Name',
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _trackEvent,
                              child: const Text('Track Event'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _updateUserProfile,
                      child: const Text('Update User Profile'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _trackPurchase,
                      child: const Text('Track Purchase'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _registerForPush,
                      child: const Text('Register for Push'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _getInAppMessages,
                      child: const Text('Get In-App Messages'),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('Logout'),
                    ),
                    const SizedBox(height: 16),
                    if (_inAppMessages.isNotEmpty)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'In-App Messages',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              ..._inAppMessages.map((message) => ListTile(
                                    title: Text('Message: ${message.messageId}'),
                                    subtitle: Text(
                                      'Campaign: ${message.campaignId ?? "N/A"}\n'
                                      'Read: ${message.read}',
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.visibility),
                                      onPressed: () async {
                                        await IterableFlutterSdk.showMessage(
                                          messageId: message.messageId,
                                        );
                                      },
                                    ),
                                  )),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              )
            : const Center(
                child: CircularProgressIndicator(),
              ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _eventNameController.dispose();
    super.dispose();
  }
}
