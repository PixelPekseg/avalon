import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_options.dart';
import '../models/role.dart';
import '../widgets/app_scope.dart';
import '../widgets/role_info_button.dart';
import 'player_names_screen.dart';

/// First setup step: choose the optional roles.
class RoleSelectionScreen extends StatefulWidget {
  const RoleSelectionScreen({super.key});

  @override
  State<RoleSelectionScreen> createState() => _RoleSelectionScreenState();
}

class _RoleSelectionScreenState extends State<RoleSelectionScreen> {
  late GameOptions _options;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _options = AppScope.read(context).lastOptions;
      _initialized = true;
    }
  }

  Future<void> _continue() async {
    await AppScope.read(context).setLastOptions(_options);
    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayerNamesScreen(options: _options),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(s.roleSelectionTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(s.roleSelectionIntro,
                        style: theme.textTheme.bodyLarge),
                  ),
                  _SectionTitle(s.alwaysInGame),
                  for (final role in const [
                    Role.merlin,
                    Role.loyalServant,
                    Role.assassin,
                    Role.minion,
                  ])
                    _RoleTile(role: role),
                  _SectionTitle(s.optionalRoles),
                  Card(
                    margin: const EdgeInsets.symmetric(horizontal: 12),
                    child: Column(
                      children: [
                        const _RoleTile(role: Role.percival),
                        const _RoleTile(role: Role.morgana),
                        SwitchListTile(
                          title: Text(
                            '${s.roleName(Role.percival)} + '
                            '${s.roleName(Role.morgana)}',
                          ),
                          subtitle: Text(s.percivalMorganaNote),
                          value: _options.percivalMorgana,
                          onChanged: (v) => setState(() =>
                              _options = _options.copyWith(percivalMorgana: v)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  _RoleTile(
                    role: Role.mordred,
                    trailing: Switch(
                      value: _options.mordred,
                      onChanged: (v) => setState(
                          () => _options = _options.copyWith(mordred: v)),
                    ),
                  ),
                  _RoleTile(
                    role: Role.oberon,
                    trailing: Switch(
                      value: _options.oberon,
                      onChanged: (v) => setState(
                          () => _options = _options.copyWith(oberon: v)),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                    child: Text(s.optionalEvilLimitNote,
                        style: theme.textTheme.bodySmall),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton.icon(
                onPressed: _continue,
                icon: const Icon(Icons.arrow_forward),
                label: Text(s.continueToPlayers),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({required this.role, this.trailing});

  final Role role;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    return ListTile(
      leading: RoleInfoButton(role: role),
      title: Text(s.roleName(role)),
      subtitle: Text(
        s.teamName(role.team),
        style: TextStyle(color: teamColor(context, role.team)),
      ),
      trailing: trailing,
    );
  }
}
