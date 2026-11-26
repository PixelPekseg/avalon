import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/role.dart';
import '../theme/app_theme.dart';
import 'design.dart';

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
          title: Row(
            children: [
              Text(Suits.forRole(role),
                  style: TextStyle(fontSize: 22, color: teamColor(role.team))),
              const SizedBox(width: 10),
              Flexible(child: Text(caps(s.roleName(role)))),
            ],
          ),
          content: Text(s.roleDescription(role)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(caps(s.close)),
            ),
          ],
        ),
      ),
    );
  }
}
