import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';
import '../models/game_options.dart';
import '../models/role.dart';
import '../theme/app_theme.dart';
import '../widgets/app_scope.dart';
import '../widgets/dark_scaffold.dart';
import '../widgets/design.dart';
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

    return DarkScaffold(
      title: s.roleSelectionTitle,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text(s.roleSelectionIntro,
                style: AppText.body(16, color: AppColors.steelLight)),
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
          FramedPanel(
            padding: const EdgeInsets.symmetric(vertical: 8),
            evil: _options.percivalMorgana,
            child: Column(
              children: [
                const _RoleTile(role: Role.percival),
                const _RoleTile(role: Role.morgana),
                SwitchListTile(
                  title: Text(
                    '${s.roleName(Role.percival)} + ${s.roleName(Role.morgana)}',
                  ),
                  subtitle: Text(s.percivalMorganaNote),
                  value: _options.percivalMorgana,
                  onChanged: (v) => setState(
                      () => _options = _options.copyWith(percivalMorgana: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          _RoleTile(
            role: Role.mordred,
            toggle: Switch(
              value: _options.mordred,
              onChanged: (v) =>
                  setState(() => _options = _options.copyWith(mordred: v)),
            ),
          ),
          _RoleTile(
            role: Role.oberon,
            toggle: Switch(
              value: _options.oberon,
              onChanged: (v) =>
                  setState(() => _options = _options.copyWith(oberon: v)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 12, 4, 0),
            child: Text(s.optionalEvilLimitNote,
                style: AppText.body(14, color: AppColors.muted, italic: true)),
          ),
        ],
      ),
      bottom: SlantButton(
        label: s.continueToPlayers,
        icon: Icons.arrow_forward,
        onPressed: _continue,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 24, 4, 6),
        child: Text(caps(text), style: AppText.kicker(color: AppColors.steel)),
      );
}

class _RoleTile extends StatelessWidget {
  const _RoleTile({required this.role, this.toggle});

  final Role role;
  final Widget? toggle;

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final color = teamColor(role.team);
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 12, right: 4),
      leading: SizedBox(
        width: 28,
        child: Center(
          child: Text(Suits.forRole(role),
              style: TextStyle(fontSize: 22, color: color)),
        ),
      ),
      title: Text(s.roleName(role)),
      subtitle: Text(
        caps(s.teamName(role.team)),
        style: AppText.display(11, color: color, spacing: 3),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RoleInfoButton(role: role),
          if (toggle != null) toggle!,
        ],
      ),
    );
  }
}
