import 'package:flutter/material.dart';
import '../theme.dart';
import 'pressable.dart';

enum NavDirection { prev, next }

class NavArrowButton extends StatelessWidget {
  final NavDirection direction;
  final VoidCallback? onTap;

  const NavArrowButton({
    super.key,
    required this.direction,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isEnabled = onTap != null;
    final isPrev = direction == NavDirection.prev;

    return Pressable(
      onTap: onTap,
      scaleTo: 0.88,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacing16,
          vertical: AppTheme.spacing12,
        ),
        decoration: BoxDecoration(
          color: isEnabled ? AppTheme.colorSurface : AppTheme.colorBackground,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isEnabled ? AppTheme.colorBorder : AppTheme.colorBorder.withValues(alpha: 0.5),
            width: 2,
          ),
          boxShadow: isEnabled
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isPrev) ...[
              Icon(
                Icons.arrow_back_rounded,
                color: isEnabled ? AppTheme.colorTextPrimary : AppTheme.colorBorder,
                size: 20,
              ),
              const SizedBox(width: AppTheme.spacing4),
              Text(
                'Back',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isEnabled ? AppTheme.colorTextPrimary : AppTheme.colorBorder,
                ),
              ),
            ] else ...[
              Text(
                'Next',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: isEnabled ? AppTheme.colorPrimary : AppTheme.colorBorder,
                ),
              ),
              const SizedBox(width: AppTheme.spacing4),
              Icon(
                Icons.arrow_forward_rounded,
                color: isEnabled ? AppTheme.colorPrimary : AppTheme.colorBorder,
                size: 20,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
