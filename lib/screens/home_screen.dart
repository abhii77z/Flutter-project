import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/logo_app_bar.dart';
import '../widgets/daily_quote.dart';
import '../theme/design_tokens.dart';

import '../theme/design_tokens.dart';

class HomeScreen extends StatefulWidget {
  final Function(int)? onNavigate;

  const HomeScreen({super.key, this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String username    = "User";
  String userEmail   = "user@example.com";
  String userPhone   = "0000000000";
  double? currentBmi;
  String bmiCategory = "Not calculated yet";
  Color bmiColor     = labelColor;

  @override
  void initState() {
    super.initState();
    _loadProfileData();
  }

  Future<void> _loadProfileData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username   = prefs.getString('username') ?? "User";
      userEmail  = prefs.getString('email')    ?? "user@example.com";
      userPhone  = prefs.getString('phone')    ?? "0000000000";
      currentBmi = prefs.getDouble('saved_bmi');
      if (currentBmi != null) _setBmiCategory(currentBmi!);
    });
  }

  void _setBmiCategory(double bmi) {
    if (bmi < 18.5) {
      bmiCategory = "Underweight";
      bmiColor    = const Color(0xFF5B9BD5);
    } else if (bmi < 24.9) {
      bmiCategory = "Normal Weight";
      bmiColor    = const Color(0xFF4CAF79);
    } else if (bmi < 29.9) {
      bmiCategory = "Overweight";
      bmiColor    = const Color(0xFFFFAA44);
    } else {
      bmiCategory = "Obese";
      bmiColor    = accentColor;
    }
  }

  // ─── Dialogs ──────────────────────────────────────────────────────────────

  void _showBMIDialog() {
    final weightCtrl = TextEditingController();
    final heightCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => _PrecisionDialog(
        title: "UPDATE BMI",
        children: [
          _dialogField(weightCtrl, "WEIGHT (KG)", keyboardType: TextInputType.number),
          const SizedBox(height: 14),
          _dialogField(heightCtrl, "HEIGHT (CM)", keyboardType: TextInputType.number),
        ],
        onConfirm: () async {
          if (weightCtrl.text.isNotEmpty && heightCtrl.text.isNotEmpty) {
            final w   = double.parse(weightCtrl.text);
            final hM  = double.parse(heightCtrl.text) / 100;
            final bmi = w / (hM * hM);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setDouble('saved_bmi', bmi);
            setState(() {
              currentBmi = bmi;
              _setBmiCategory(bmi);
            });
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  void _showEditProfileDialog() {
    final nameCtrl  = TextEditingController(text: username);
    final emailCtrl = TextEditingController(text: userEmail);
    final phoneCtrl = TextEditingController(text: userPhone);

    showDialog(
      context: context,
      builder: (_) => _PrecisionDialog(
        title: "EDIT PROFILE",
        children: [
          _dialogField(nameCtrl,  "USERNAME"),
          const SizedBox(height: 14),
          _dialogField(emailCtrl, "EMAIL", keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 14),
          _dialogField(phoneCtrl, "PHONE", keyboardType: TextInputType.phone),
        ],
        onConfirm: () async {
          if (nameCtrl.text.isNotEmpty && emailCtrl.text.isNotEmpty && phoneCtrl.text.isNotEmpty) {
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('username', nameCtrl.text);
            await prefs.setString('email',    emailCtrl.text);
            await prefs.setString('phone',    phoneCtrl.text);
            setState(() {
              username  = nameCtrl.text;
              userEmail = emailCtrl.text;
              userPhone = phoneCtrl.text;
            });
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: LogoAppBar(
        title: "Daily Updates",
        showBackButton: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline, color: textPrimary),
            onPressed: _showEditProfileDialog,
            tooltip: "PROFILE",
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Column(
          children: [
            const SizedBox(height: 22),

            // ── Profile Card ───────────────────────────────────────────────
            _profileCard(),

            const SizedBox(height: 18),

            // ── BMI Metric Row ─────────────────────────────────────────────
            _bmiMetricCard(),

            const SizedBox(height: 18),

            // ── Daily Quote ────────────────────────────────────────────────
            _quoteCard(),

            const SizedBox(height: 22),

            // ── Navigation Menu ────────────────────────────────────────────
            _buildMenuButton("UPDATE BMI",   Icons.monitor_weight_outlined, _showBMIDialog,   isPrimary: true),
            const SizedBox(height: 10),
            _buildMenuButton("MY NOTES",     Icons.note_alt_outlined,       () { widget.onNavigate?.call(3); }),
            const SizedBox(height: 10),
            _buildMenuButton("GYM TRACKER",  Icons.fitness_center_outlined,  () { widget.onNavigate?.call(2); }),
            const SizedBox(height: 10),
            _buildMenuButton("FOOD LOG",     Icons.restaurant_outlined,      () { widget.onNavigate?.call(1); }),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  // ─── Profile Card ─────────────────────────────────────────────────────────
  Widget _profileCard() {
    return precisionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accentDim,
                  border: Border.all(color: accentColor.withOpacity(0.35), width: 1.5),
                ),
                child: const Icon(Icons.person, size: 26, color: accentColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "WELCOME BACK",
                      style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      username,
                      style: const TextStyle(color: textPrimary, fontSize: 20, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.email_outlined, size: 12, color: labelColor),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            userEmail,
                            style: const TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w500),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        const Icon(Icons.phone_outlined, size: 12, color: labelColor),
                        const SizedBox(width: 6),
                        Text(
                          userPhone,
                          style: const TextStyle(color: labelColor, fontSize: 11, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              // Edit button
              GestureDetector(
                onTap: _showEditProfileDialog,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: surface2Color,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: borderColor),
                  ),
                  child: const Icon(Icons.edit_outlined, color: textSecondary, size: 16),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── BMI Metric Card ──────────────────────────────────────────────────────
  Widget _bmiMetricCard() {
    final double bmiProgress = (currentBmi != null)
        ? (currentBmi! / 40).clamp(0.0, 1.0)
        : 0.0;

    return precisionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "BODY MASS INDEX",
                style: TextStyle(color: labelColor, fontSize: 10, letterSpacing: 2.2, fontWeight: FontWeight.w600),
              ),
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(shape: BoxShape.circle, color: bmiColor),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                currentBmi != null ? currentBmi!.toStringAsFixed(1) : "--",
                style: const TextStyle(
                  color: textPrimary,
                  fontSize: 48,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                  height: 1,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  "/ 40 MAX",
                  style: TextStyle(color: labelColor, fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          // Progress bar
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: bmiProgress,
              minHeight: 5,
              backgroundColor: borderColor,
              valueColor: AlwaysStoppedAnimation<Color>(bmiColor),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                bmiCategory.toUpperCase(),
                style: TextStyle(color: bmiColor, fontSize: 11, letterSpacing: 1.8, fontWeight: FontWeight.w700),
              ),
              if (currentBmi != null)
                Text(
                  "${(bmiProgress * 100).toStringAsFixed(0)}% RANGE",
                  style: const TextStyle(color: accentColor, fontSize: 11, letterSpacing: 1.2, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ─── Quote Card ───────────────────────────────────────────────────────────
  Widget _quoteCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
            child: Text(
              "WEEKLY INSIGHT",
              style: TextStyle(color: accentColor, fontSize: 10, letterSpacing: 2.5, fontWeight: FontWeight.w700),
            ),
          ),
          const DailyQuoteWidget(),
        ],
      ),
    );
  }

  // ─── Menu Button ──────────────────────────────────────────────────────────
  Widget _buildMenuButton(String title, IconData icon, VoidCallback onPressed, {bool isPrimary = false}) {
    return SizedBox(
      width: double.infinity,
      height: 64,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF1A0808) : surfaceColor,
          foregroundColor: textPrimary,
          elevation: 0,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(
              color: isPrimary ? accentColor.withOpacity(0.4) : borderColor,
              width: 1,
            ),
          ),
        ),
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              // Icon container
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: isPrimary ? accentDim : surface2Color,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isPrimary ? accentColor.withOpacity(0.3) : borderColor,
                    width: 1,
                  ),
                ),
                child: Icon(icon, color: isPrimary ? accentColor : textSecondary, size: 18),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                    color: isPrimary ? textPrimary : textSecondary,
                  ),
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: isPrimary ? accentColor.withOpacity(0.7) : labelColor,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Shared Card Shell ────────────────────────────────────────────────────
  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: child,
    );
  }

  // ─── Reusable dialog text field ───────────────────────────────────────────
  Widget _dialogField(TextEditingController ctrl, String label, {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: keyboardType,
      style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: labelColor, fontSize: 11, letterSpacing: 1.8),
        enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
        focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: accentColor, width: 1.5)),
      ),
    );
  }
}

// ─── Shared Dialog Widget ─────────────────────────────────────────────────────
class _PrecisionDialog extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback onConfirm;

  const _PrecisionDialog({
    required this.title,
    required this.children,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: const Color(0xFF141414),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: borderColor, width: 1),
      ),
      title: Text(
        title,
        style: const TextStyle(
          color: textPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w800,
          letterSpacing: 2.0,
        ),
      ),
      content: Column(mainAxisSize: MainAxisSize.min, children: children),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text("CANCEL", style: TextStyle(color: labelColor, fontSize: 11, letterSpacing: 1.5)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: accentColor,
            foregroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          ),
          onPressed: onConfirm,
          child: const Text("CONFIRM", style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        ),
      ],
    );
  }
}
