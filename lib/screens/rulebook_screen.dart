import 'package:flutter/material.dart';

import '../l10n/app_strings.dart';

class RulebookScreen extends StatelessWidget {
  const RulebookScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStrings.of(context);
    final theme = Theme.of(context);
    final sections = s.rulebookSections;

    return Scaffold(
      appBar: AppBar(title: Text(s.rulebook)),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          itemCount: sections.length,
          itemBuilder: (context, i) {
            final section = sections[i];
            return Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(section.title, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  for (final paragraph in section.paragraphs)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(paragraph, style: theme.textTheme.bodyLarge),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
