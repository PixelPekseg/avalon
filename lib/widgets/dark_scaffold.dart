import 'package:flutter/material.dart';

import 'design.dart';
import 'responsive.dart';

/// Page frame used by every screen: background, title bar, scrollable body
/// and an optional bottom area for the main buttons.
class DarkScaffold extends StatelessWidget {
  const DarkScaffold({
    super.key,
    required this.body,
    this.title,
    this.actions = const [],
    this.bottom,
    this.showBack = true,
  });

  final String? title;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          automaticallyImplyLeading: showBack,
          titleSpacing: showBack ? 0 : 20,
          title: title == null ? null : ScreenTitle(title!),
          actions: [...actions, const SizedBox(width: 6)],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: ContentColumn(child: body)),
              if (bottom != null)
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                        maxWidth: Responsive.contentMaxWidth),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: bottom,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Vertical stack of full-width buttons with even spacing.
class ButtonStack extends StatelessWidget {
  const ButtonStack({super.key, required this.children, this.header});

  final List<Widget> children;

  /// Optional text or widget shown above the buttons.
  final Widget? header;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (header != null) ...[header!, const SizedBox(height: 10)],
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          children[i],
        ],
      ],
    );
  }
}
