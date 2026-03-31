import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart'; 
import 'package:shared_preferences/shared_preferences.dart'; // Added import
import 'screens/notescreen.dart';
import 'screens/gym_screen.dart';
import 'screens/foodscreen.dart';
import 'screens/navigation_screen.dart';
import 'screens/login_screen.dart'; // Added import
import 'widgets/logo_app_bar.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive for all platforms
  await Hive.initFlutter(); 

  // 🔥 CLEAN ARCHITECTURE: Open separate boxes for each feature!
  await Hive.openBox('notesBox');
  await Hive.openBox('gymBox');  
  await Hive.openBox('foodBox'); 

  // Initialize Notifications
  await NotificationService.init();

  // Auth Check
  final prefs = await SharedPreferences.getInstance();
  final bool isLoggedIn = prefs.getBool('isLoggedIn') ?? false;

  runApp(MyApp(isLoggedIn: isLoggedIn));
}

class MyApp extends StatelessWidget {
  final bool isLoggedIn;
  const MyApp({super.key, required this.isLoggedIn});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Daily Tracker',
      theme: ThemeData(
        scaffoldBackgroundColor: Colors.black,
      ),
      home: isLoggedIn ? const NavigationScreen() : LoginScreen(),
    );
  }
}