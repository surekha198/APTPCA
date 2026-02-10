import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'home_page.dart';

void main() async {
  // Ensure Flutter bindings are initialized for async operations
  WidgetsFlutterBinding.ensureInitialized();

  // Get SharedPreferences instance
  SharedPreferences prefs = await SharedPreferences.getInstance();
  
  // Check login state
  bool isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  String userId = prefs.getString('user_id') ?? '';
  String phone = prefs.getString('phone') ?? '';

  // Run app with appropriate initial screen
  runApp(MyApp(isLoggedIn: isLoggedIn, userId: userId, phone: phone));
}

class MyApp extends StatefulWidget {
  final bool isLoggedIn;
  final String userId;
  final String phone;

  const MyApp({
    super.key,
    required this.isLoggedIn,
    required this.userId,
    required this.phone,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: widget.isLoggedIn
          ? HomePage(userId: widget.userId, phone: widget.phone)
          : const LoginScreen(userId: ''),
    );
  }
}