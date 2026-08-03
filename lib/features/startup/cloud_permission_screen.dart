import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/widgets/meadow_background.dart';

class CloudPermissionScreen extends StatelessWidget {
  const CloudPermissionScreen({
    super.key,
    required this.error,
    required this.onRetry,
    required this.onUseLocal,
  });

  final Object error;
  final VoidCallback onRetry;
  final VoidCallback onUseLocal;

  static const rulesText = '''
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    function isOwner(userId) {
      return request.auth != null && request.auth.uid == userId;
    }
    match /users/{userId} {
      allow read, write: if isOwner(userId);
      match /habits/{habitId} { allow read, write: if isOwner(userId); }
      match /days/{dayId} { allow read, write: if isOwner(userId); }
      match /rabbits/{rabbitId} { allow read, write: if isOwner(userId); }
    }
    match /arena/{fighterId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.uid == fighterId;
    }
  }
}
''';

  @override
  Widget build(BuildContext context) {
    return MeadowBackground(
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
          children: [
            Text(
              'Almost there',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: HabbitColors.meadowDeep,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Firebase connected, but Firestore blocked the app. '
              'New databases start locked — publish these rules once.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: HabbitColors.inkMuted,
                  ),
            ),
            const SizedBox(height: 18),
            Text('1. Open Firebase Console → Firestore Database → Rules',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('2. Replace everything with the rules below and click Publish',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('3. Also confirm Authentication → Anonymous is Enabled',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(16),
              ),
              child: SelectableText(
                rulesText.trim(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      height: 1.35,
                    ),
              ),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                await Clipboard.setData(const ClipboardData(text: rulesText));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Rules copied')),
                  );
                }
              },
              icon: const Icon(Icons.copy_rounded),
              label: const Text('Copy rules'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: onRetry,
              child: const Text('I published the rules — retry'),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: onUseLocal,
              child: const Text('Continue offline for now'),
            ),
            const SizedBox(height: 16),
            Text(
              'Error detail:\n$error',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: HabbitColors.carrotDeep,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
