import 'package:flutter/material.dart';
import 'package:stark_vms_frontend/core/theme/app_colors.dart';

enum AppButtonVariant {
  primary,
  secondary,
  destructive,
  outline,
  ghost,
}

enum AppButtonSize {
  sm,
  md,
  lg,
}

/// Professional button component adhering to shadcn UI aesthetics.
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final bool isLoading;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isFullWidth;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.md,
    this.isLoading = false,
    this.icon,
    this.trailingIcon,
    this.isFullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null && !isLoading;

    Color bg;
    Color fg;
    Color border;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = isDisabled
            ? AppColors.corporateBlue.withValues(alpha: 0.45)
            : AppColors.corporateBlue;
        fg = Colors.white;
        border = isDisabled
            ? AppColors.corporateBlue.withValues(alpha: 0.45)
            : AppColors.corporateBlue;
        break;
      case AppButtonVariant.secondary:
        bg = AppColors.surfaceSecondary;
        fg = isDisabled ? AppColors.textMuted : AppColors.charcoal;
        border = AppColors.border;
        break;
      case AppButtonVariant.destructive:
        bg = isDisabled
            ? AppColors.red.withValues(alpha: 0.45)
            : AppColors.red;
        fg = Colors.white;
        border = isDisabled
            ? AppColors.red.withValues(alpha: 0.45)
            : AppColors.red;
        break;
      case AppButtonVariant.outline:
        bg = isDisabled ? AppColors.softGray : AppColors.white;
        fg = isDisabled ? AppColors.textMuted : AppColors.charcoal;
        border = isDisabled ? AppColors.borderSubtle : AppColors.border;
        break;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isDisabled ? AppColors.textMuted : AppColors.charcoal;
        border = Colors.transparent;
        break;
    }

    EdgeInsets padding;
    double fontSize;
    double iconSize;
    double height;

    switch (size) {
      case AppButtonSize.sm:
        padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 6);
        fontSize = 12.5;
        iconSize = 14;
        height = 34;
        break;
      case AppButtonSize.lg:
        padding = const EdgeInsets.symmetric(horizontal: 22, vertical: 12);
        fontSize = 14.5;
        iconSize = 18;
        height = 46;
        break;
      case AppButtonSize.md:
        padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 9);
        fontSize = 13.5;
        iconSize = 16;
        height = 40;
        break;
    }

    final buttonContent = Row(
      mainAxisSize: isFullWidth ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          SizedBox(
            width: iconSize,
            height: iconSize,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          ),
          const SizedBox(width: 8),
        ] else if (icon != null) ...[
          Icon(icon, size: iconSize, color: fg),
          const SizedBox(width: 7),
        ],
        Text(
          label,
          style: TextStyle(
            color: fg,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.1,
          ),
        ),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: 7),
          Icon(trailingIcon, size: iconSize, color: fg),
        ],
      ],
    );

    return SizedBox(
      height: height,
      width: isFullWidth ? double.infinity : null,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: border, width: 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: (isLoading || isDisabled) ? null : onPressed,
          hoverColor: variant == AppButtonVariant.primary
              ? AppColors.deepBlue.withValues(alpha: 0.14)
              : fg.withValues(alpha: 0.06),
          splashColor: fg.withValues(alpha: 0.1),
          child: Padding(
            padding: padding,
            child: buttonContent,
          ),
        ),
      ),
    );
  }
}
