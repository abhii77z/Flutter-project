import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../screens/login_screen.dart';

class LogoAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String title;
  final List<Widget>? actions;
  final bool showBackButton;

  const LogoAppBar({
    Key? key,
    required this.title,
    this.actions,
    this.showBackButton = true,
  }) : super(key: key);

  void _logout(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isLoggedIn', false);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Combine provided actions with a Logout button
    List<Widget> combinedActions = actions != null ? List.from(actions!) : [];
    combinedActions.add(
      IconButton(
        icon: const Icon(Icons.logout, color: Colors.white),
        onPressed: () => _logout(context),
        tooltip: 'Logout',
      ),
    );

    return AppBar(
      backgroundColor: Colors.black,
      elevation: 0,
      centerTitle: true,
      leading: showBackButton && Navigator.canPop(context)
          ? IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            )
          : null,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // The Premium Logo
          Image.asset(
            'assets/images/dart_logo.png',
            height: 35,
            fit: BoxFit.contain,
          ),
          const SizedBox(width: 10),
          // Gradient Title Text or styled text
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 20,
              letterSpacing: 1.2,
              shadows: [
                Shadow(
                  color: Colors.redAccent,
                  blurRadius: 8,
                ),
              ],
            ),
          ),
        ],
      ),
      actions: combinedActions,
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(1.0),
        child: Container(
          color: Colors.red.withOpacity(0.5),
          height: 1.0,
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
