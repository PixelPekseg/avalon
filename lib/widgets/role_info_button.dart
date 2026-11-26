import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/role.dart';

/// An "i" button that opens a short description of [role].
class RoleInfoButton extends StatelessWidget {
  const RoleInfoButton({super.key, required this.role});

  final Role role;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return IconButton(
      tooltip: s.roleInfoTooltip,
      icon: const Icon(Icons.info_outline),
      onPressed: () => showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(s.roleName(role)),
          content: Text(s.roleDescription(role)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.close),
            ),
          ],
        ),
      ),
    );
  }
}

/// Colors used for the two teams across the app.
Color teamColor(BuildContext context, Team team) {
  final scheme = Theme.of(context).colorScheme;
  return team == Team.good ? scheme.primary : scheme.error;
}
