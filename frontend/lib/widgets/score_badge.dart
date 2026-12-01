import 'package:material_ui/material_ui.dart';

/// Color-coded match score pill:
/// - Green: 80+
/// - Yellow/Amber: 50-79
/// - Grey: below 50
class ScoreBadge extends StatelessWidget {
  final int score;
  final String label;

  const ScoreBadge({
    super.key,
    required this.score,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    Color bgColor;
    Color fgColor;
    Color borderColor;

    if (score >= 80) {
      bgColor = isDark ? const Color(0xFF064E3B) : const Color(0xFFDCFCE7);
      fgColor = isDark ? const Color(0xFF6EE7B7) : const Color(0xFF166534);
      borderColor = isDark ? const Color(0xFF059669) : const Color(0xFF86EFAC);
    } else if (score >= 50) {
      bgColor = isDark ? const Color(0xFF78350F) : const Color(0xFFFEF3C7);
      fgColor = isDark ? const Color(0xFFFCD34D) : const Color(0xFF92400E);
      borderColor = isDark ? const Color(0xFFD97706) : const Color(0xFFFDE68A);
    } else {
      bgColor = isDark ? const Color(0xFF334155) : const Color(0xFFF1F5F9);
      fgColor = isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
      borderColor = isDark ? const Color(0xFF475569) : const Color(0xFFCBD5E1);
    }

    return Semantics(
      label: label,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.verified_rounded, size: 15, color: fgColor),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: fgColor,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }
}