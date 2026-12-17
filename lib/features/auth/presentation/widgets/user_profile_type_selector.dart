import 'package:exp_money/core/settings/user_profile_type.dart';
import 'package:exp_money/core/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Shared selectable cards for choosing between Student and Working Professional.
class UserProfileTypeSelector extends StatelessWidget {
  const UserProfileTypeSelector({
    required this.selected,
    required this.onSelected,
    this.enabled = true,
    super.key,
  });

  final UserProfileType selected;
  final ValueChanged<UserProfileType> onSelected;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final brand = context.brandColors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        for (var i = 0; i < UserProfileType.values.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(width: 10),
          Expanded(
            child: _ProfileTypeCard(
              type: UserProfileType.values[i],
              isSelected: selected == UserProfileType.values[i],
              enabled: enabled,
              brand: brand,
              theme: theme,
              onTap: () => onSelected(UserProfileType.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _ProfileTypeCard extends StatelessWidget {
  const _ProfileTypeCard({
    required this.type,
    required this.isSelected,
    required this.enabled,
    required this.brand,
    required this.theme,
    required this.onTap,
  });

  final UserProfileType type;
  final bool isSelected;
  final bool enabled;
  final AppBrandColors brand;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isStudent = type == UserProfileType.student;
    final icon = isStudent ? Icons.school_rounded : Icons.work_rounded;
    final accent = isStudent ? brand.incomeAccent : theme.colorScheme.primary;
    final bg = isSelected
        ? (isStudent ? brand.incomeContainer : brand.fixedContainer)
        : theme.colorScheme.surfaceContainerLowest;

    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? accent : brand.cardBorder,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(icon, size: 20, color: accent),
                const Spacer(),
                if (isSelected)
                  Icon(Icons.check_circle_rounded, size: 17, color: accent),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              type.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
                color: isSelected ? accent : theme.colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              type.tagline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
