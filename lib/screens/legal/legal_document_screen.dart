import 'package:flutter/material.dart';
import '../../core/legal/legal_content.dart';

class LegalDocumentScreen extends StatelessWidget {
  final LegalDocument document;

  const LegalDocumentScreen({super.key, required this.document});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withOpacity(0.5);

    return Scaffold(
      appBar: AppBar(title: Text(document.title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        children: [
          Text(
            'Dernière mise à jour : ${document.lastUpdated}',
            style: theme.textTheme.bodySmall?.copyWith(color: mutedColor),
          ),
          const SizedBox(height: 20),
          Text(
            document.intro,
            style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
          ),
          for (final section in document.sections) ...[
            const SizedBox(height: 24),
            Text(
              section.heading,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              section.body,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
