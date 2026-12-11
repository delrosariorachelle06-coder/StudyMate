import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class StudyCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const StudyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(StudySpacing.gutterMd),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final container = Container(
      decoration: BoxDecoration(
        color: StudyColors.surface,
        borderRadius: BorderRadius.circular(StudyRadius.lg),
        border: Border.all(color: StudyColors.outlineVariant),
        boxShadow: StudyShadows.sm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(StudyRadius.lg),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(StudyRadius.lg),
          hoverColor: StudyColors.surfaceVariant,
          splashColor: StudyColors.primary.withValues(alpha: 0.06),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
    return container;
  }
}

class StudyInputField extends StatelessWidget {
  final String label;
  final TextEditingController? controller;
  final String? hintText;
  final IconData? prefixIcon;
  final Widget? suffixIcon;
  final Widget? labelTrailing;
  final bool obscureText;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? helperText;

  const StudyInputField({
    super.key,
    required this.label,
    this.controller,
    this.hintText,
    this.prefixIcon,
    this.suffixIcon,
    this.labelTrailing,
    this.obscureText = false,
    this.keyboardType,
    this.maxLines = 1,
    this.helperText,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: StudyTypography.labelMd(color: StudyColors.onSurface),
            ),
            ?labelTrailing,
          ],
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          maxLines: maxLines,
          style: StudyTypography.bodyMd(color: StudyColors.onSurface),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: StudyTypography.bodyMd(
              color: StudyColors.onSurfaceVariant,
            ),
            filled: true,
            fillColor: StudyColors.surface,
            isDense: true,
            contentPadding: EdgeInsets.only(
              left: prefixIcon != null ? 40 : 14,
              right: suffixIcon != null ? 44 : 14,
              top: 11,
              bottom: 11,
            ),
            prefixIcon: prefixIcon != null
                ? Icon(
                    prefixIcon,
                    size: 18,
                    color: StudyColors.onSurfaceVariant,
                  )
                : null,
            prefixIconConstraints: const BoxConstraints(
              minWidth: 40,
              minHeight: 40,
            ),
            suffixIcon: suffixIcon,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(StudyRadius.md),
              borderSide: const BorderSide(color: StudyColors.outlineVariant),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(StudyRadius.md),
              borderSide: const BorderSide(color: StudyColors.outlineVariant),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(StudyRadius.md),
              borderSide: const BorderSide(
                color: StudyColors.primary,
                width: 1.5,
              ),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 6),
          Text(
            helperText!,
            style: StudyTypography.bodySm(color: StudyColors.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

class StudyPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;

  const StudyPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: StudyColors.primary,
        borderRadius: BorderRadius.circular(StudyRadius.md),
        elevation: 0,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(StudyRadius.md),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(StudyRadius.md),
              boxShadow: StudyShadows.sm,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 18, color: StudyColors.onPrimary),
                  const SizedBox(width: StudySpacing.gutterSm),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: StudyTypography.labelLg(color: StudyColors.onPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudySecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final IconData? icon;
  final Color? iconColor;
  final Color? textColor;

  const StudySecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.iconColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: StudyColors.surface,
        borderRadius: BorderRadius.circular(StudyRadius.md),
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(StudyRadius.md),
          hoverColor: StudyColors.surfaceVariant,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(StudyRadius.md),
              border: Border.all(color: StudyColors.outlineVariant),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(
                    icon,
                    size: 18,
                    color: iconColor ?? StudyColors.primary,
                  ),
                  const SizedBox(width: StudySpacing.gutterSm),
                ],
                Flexible(
                  child: Text(
                    label,
                    overflow: TextOverflow.ellipsis,
                    style: StudyTypography.labelLg(
                      color: textColor ?? StudyColors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class StudyFloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const StudyFloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const items = [
      (icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
      (
        icon: Icons.menu_book_outlined,
        activeIcon: Icons.menu_book,
        label: 'Subjects',
      ),
      (
        icon: Icons.calendar_month_outlined,
        activeIcon: Icons.calendar_month,
        label: 'Calendar',
      ),
      (
        icon: Icons.person_outline,
        activeIcon: Icons.person,
        label: 'Profile',
      ),
    ];

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: StudyColors.surface,
        borderRadius: BorderRadius.circular(StudyRadius.full),
        border: Border.all(color: StudyColors.outlineVariant),
        boxShadow: StudyShadows.md,
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = index == currentIndex;
          final color = isSelected
              ? StudyColors.primary
              : StudyColors.onSurfaceVariant;
          return Expanded(
            child: InkWell(
              onTap: () => onTap(index),
              borderRadius: BorderRadius.circular(StudyRadius.full),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? item.activeIcon : item.icon,
                    size: 22,
                    color: color,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.label,
                    style: StudyTypography.labelSm(color: color),
                  ),
                ],
              ),
            ),
          );
        }),
      ),
    );
  }
}
