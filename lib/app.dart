import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/meadow_background.dart';
import 'data/providers.dart';
import 'features/startup/cloud_permission_screen.dart';

class HabbitApp extends ConsumerWidget {
  const HabbitApp({super.key, required this.router});

  final GoRouter router;

  bool _isPermissionError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('permission') ||
        text.contains('insufficient') ||
        text.contains('permission-denied') ||
        text.contains('missing or insufficient');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repoAsync = ref.watch(habbitRepositoryProvider);

    return repoAsync.when(
      loading: () => MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const MeadowBackground(
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Starting Habbit…'),
                ],
              ),
            ),
          ),
        ),
      ),
      error: (e, _) {
        if (_isPermissionError(e)) {
          return MaterialApp(
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            home: CloudPermissionScreen(
              error: e,
              onRetry: () {
                forceLocalFallbackProvider.value = false;
                ref.invalidate(habbitRepositoryProvider);
              },
              onUseLocal: () {
                forceLocalFallbackProvider.value = true;
                ref.invalidate(habbitRepositoryProvider);
              },
            ),
          );
        }

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: MeadowBackground(
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Builder(
                builder: (context) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Couldn’t start Habbit',
                            style: Theme.of(context).textTheme.headlineMedium,
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '$e',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  color: HabbitColors.carrotDeep,
                                ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton(
                            onPressed: () {
                              forceLocalFallbackProvider.value = false;
                              ref.invalidate(habbitRepositoryProvider);
                            },
                            child: const Text('Retry'),
                          ),
                          TextButton(
                            onPressed: () {
                              forceLocalFallbackProvider.value = true;
                              ref.invalidate(habbitRepositoryProvider);
                            },
                            child: const Text('Continue offline'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
      data: (_) => MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: router,
      ),
    );
  }
}
