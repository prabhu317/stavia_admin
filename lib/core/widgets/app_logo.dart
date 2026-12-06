import 'package:flutter/material.dart';
import 'package:stavia_admin/core/theme/app_colors.dart';
import 'package:stavia_admin/core/theme/app_theme.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({this.markSize = 44, super.key});

  final double markSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'assets/images/stavia-mark.png',
          width: markSize,
          height: markSize,
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'Stavia ',
                    style: AppTheme.serif(color: AppColors.gold500),
                  ),
                  TextSpan(
                    text: 'Living',
                    style: AppTheme.serif(color: AppColors.forest800),
                  ),
                ],
              ),
            ),
            const Text(
              "PREMIUM WOMEN'S PG",
              style: TextStyle(
                fontSize: 9.5,
                letterSpacing: 2,
                fontWeight: FontWeight.w600,
                color: AppColors.forest700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
