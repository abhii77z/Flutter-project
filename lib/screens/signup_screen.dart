import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import '../theme/design_tokens.dart';

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _username = TextEditingController();
  final TextEditingController _password = TextEditingController();
  final TextEditingController _email = TextEditingController();
  final TextEditingController _phone = TextEditingController();

  void signup() async {
    if (_username.text.isEmpty || _password.text.isEmpty) {
      _showError("FIELDS CANNOT BE EMPTY");
      return;
    }
    if (!_email.text.contains('@')) {
      _showError("INVALID EMAIL FORMAT");
      return;
    }
    if (_phone.text.length < 10) {
      _showError("INVALID PHONE NUMBER");
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('username', _username.text);
    await prefs.setString('password', _password.text);
    await prefs.setString('email', _email.text);
    await prefs.setString('phone', _phone.text);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("SIGNUP SUCCESSFUL", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
        backgroundColor: Color(0xFF2ECC71),
      ),
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 1.5)),
        backgroundColor: accentColor,
      ),
    );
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
                height: 80,
              ),
              const SizedBox(height: 24),
              const Text("CREATE ACCOUNT",
                  style: TextStyle(fontSize: 24, color: textPrimary, fontWeight: FontWeight.w900, letterSpacing: 2)),
              const SizedBox(height: 8),
              const Text("JOIN THE PRECISION JOURNEY",
                  style: TextStyle(fontSize: 10, color: labelColor, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
              const SizedBox(height: 40),

              precisionField(_username, "USERNAME"),
              const SizedBox(height: 14),
              precisionField(_email, "EMAIL ADDRESS"),
              const SizedBox(height: 14),
              precisionField(_phone, "PHONE NUMBER"),
              const SizedBox(height: 14),
              _passwordField(_password, "SET PASSWORD"),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: signup,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("SIGNUP", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: 2)),
                ),
              ),

              const SizedBox(height: 18),

              TextButton(
                onPressed: () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginScreen()),
                  );
                },
                child: RichText(
                  text: const TextSpan(
                    style: TextStyle(fontSize: 13, letterSpacing: 0.5),
                    children: [
                      TextSpan(text: "ALREADY A MEMBER? ", style: TextStyle(color: labelColor, fontWeight: FontWeight.w500)),
                      TextSpan(text: "LOGIN", style: TextStyle(color: accentColor, fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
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