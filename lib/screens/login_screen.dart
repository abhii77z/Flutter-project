import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'navigation_screen.dart'; 
import 'signup_screen.dart'; 
import '../theme/design_tokens.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();

  void login() async {
    final prefs = await SharedPreferences.getInstance();
    
    String? savedUser = prefs.getString('username');
    String? savedPass = prefs.getString('password');

    if (_username.text == savedUser && _password.text == savedPass) {
      await prefs.setBool('isLoggedIn', true);

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const NavigationScreen()),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("INVALID CREDENTIALS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
          backgroundColor: accentColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor, 
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                'assets/images/icon.png', 
                height: 100,
              ),
              const SizedBox(height: 32),
              const Text(
                "PRECISION", 
                style: TextStyle(fontSize: 32, color: textPrimary, fontWeight: FontWeight.w900, letterSpacing: 4),
              ),
              const Text(
                "DAILY TRACKER", 
                style: TextStyle(fontSize: 12, color: accentColor, fontWeight: FontWeight.w800, letterSpacing: 2),
              ),
              const SizedBox(height: 48),

              precisionField(_username, "USERNAME"),
              const SizedBox(height: 18),
              _passwordField(_password, "PASSWORD"),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: login,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor, 
                    foregroundColor: Colors.white, 
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("LOGIN", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2)),
                ),
              ),

              const SizedBox(height: 24),

              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => SignupScreen()),
                  );
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 13, letterSpacing: 0.5),
                    children: [
                      TextSpan(text: "NEW HERE? ", style: TextStyle(color: labelColor, fontWeight: FontWeight.w500)),
                      TextSpan(text: "CREATE ACCOUNT", style: TextStyle(color: accentColor, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _passwordField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      obscureText: true,
      style: const TextStyle(color: textPrimary, fontSize: 14, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.0, fontWeight: FontWeight.bold),
        filled: true,
        fillColor: surfaceColor,
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: accentColor, width: 1.5)),
      ),
    );
  }
}