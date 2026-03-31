import 'package:flutter/material.dart';

// ─── Design Tokens ──────────────────────────────────────────────────────────
const Color bgColor       = Color(0xFF080808);   // near-pure black canvas
const Color surfaceColor  = Color(0xFF111111);   // card surface
const Color surface2Color = Color(0xFF181818);   // slightly lighter surface
const Color borderColor   = Color(0xFF242424);   // subtle card border
const Color accentColor   = Color(0xFFFF5F5F);   // coral-red accent
const Color accentDim     = Color(0xFF3A1010);   // dim red for icon backgrounds
const Color labelColor    = Color(0xFF666666);   // muted labels
const Color textPrimary   = Colors.white;
const Color textSecondary = Color(0xFFAAAAAA);
// ─────────────────────────────────────────────────────────────────────────────

// ─── Shared UI Helpers ───────────────────────────────────────────────────────

class PrecisionDialog extends StatelessWidget {
  final String title;
  final List<Widget> children;
  final VoidCallback onConfirm;
  final String confirmLabel;

  const PrecisionDialog({
    super.key,
    required this.title,
    required this.children,
    required this.onConfirm,
    this.confirmLabel = "CONFIRM",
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
        title.toUpperCase(),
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
          child: Text(confirmLabel.toUpperCase(), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.5)),
        ),
      ],
    );
  }
}

Widget precisionField(TextEditingController ctrl, String label) {
  return TextField(
    controller: ctrl,
    style: const TextStyle(color: textPrimary, fontWeight: FontWeight.w600, fontSize: 14),
    decoration: InputDecoration(
      labelText: label.toUpperCase(),
      labelStyle: const TextStyle(color: labelColor, fontSize: 10, letterSpacing: 1.8, fontWeight: FontWeight.bold),
      enabledBorder: const UnderlineInputBorder(borderSide: BorderSide(color: borderColor)),
      focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: accentColor, width: 1.5)),
    ),
  );
}

Widget precisionCard({required Widget child, EdgeInsets padding = const EdgeInsets.all(20)}) {
  return Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: surfaceColor,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: borderColor, width: 1),
    ),
    child: child,
  );
}
