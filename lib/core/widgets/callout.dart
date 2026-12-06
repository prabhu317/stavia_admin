import 'package:flutter/material.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';

enum CalloutTone {
  zinc(
    AppColors.zinc50,
    AppColors.zinc200,
    AppColors.zinc600,
    AppColors.zinc900,
  ),
  amber(
    Color(0xFFFFFBEB),
    Color(0xFFFDE68A),
    AppColors.amber600,
    Color(0xFF78350F),
  ),
  red(
    Color(0xFFFEF2F2),
    Color(0xFFFECACA),
    AppColors.red600,
    Color(0xFF7F1D1D),
  );

  const CalloutTone(this.background, this.border, this.icon, this.text);

  final Color background;
  final Color border;
  final Color icon;
  final Color text;
}

class Callout extends StatelessWidget {
  const Callout({
    required this.icon,
    required this.text,
    this.heading,
    this.tone = CalloutTone.zinc,
    super.key,
  });

  final IconData icon;
  final String? heading;
  final String text;
  final CalloutTone tone;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: tone.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: tone.icon),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (heading != null) ...[
                  Text(
                    heading!,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: tone.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                ],
                Text(text, style: TextStyle(fontSize: 13.5, color: tone.text)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
