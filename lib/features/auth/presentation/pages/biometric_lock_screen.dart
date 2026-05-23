import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/providers/biometric_provider.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../features/settings/presentation/providers/settings_provider.dart';

class BiometricLockScreen extends ConsumerWidget {
  const BiometricLockScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch settings to check if biometric is enabled
    final settingsAsync = ref.watch(settingsProvider);

    return settingsAsync.when(
      data: (settings) {
        // If biometric is disabled, navigate directly to dashboard
        if (!(settings.biometricEnabled ?? false)) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) {
              context.go('/dashboard');
            }
          });
          return const SizedBox.shrink();
        }

        // Biometric is enabled, show lock screen
        return _BiometricLockContent();
      },
      loading: () => const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (error, stack) {
        // On error, go to dashboard
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            context.go('/dashboard');
          }
        });
        return const SizedBox.shrink();
      },
    );
  }
}

class _BiometricLockContent extends ConsumerStatefulWidget {
  const _BiometricLockContent();

  @override
  ConsumerState<_BiometricLockContent> createState() =>
      _BiometricLockContentState();
}

class _BiometricLockContentState extends ConsumerState<_BiometricLockContent> {
  bool _isAuthenticating = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _triggerBiometricAuth();
    });
  }

  Future<void> _triggerBiometricAuth() async {
    if (_isAuthenticating) return;

    setState(() {
      _isAuthenticating = true;
      _errorMessage = null;
    });

    try {
      final result =
          await ref.read(biometricAuthenticationProvider(null).future);

      if (result && mounted) {
        // Authentication successful, navigate to dashboard
        context.go('/dashboard');
      } else if (mounted) {
        setState(() {
          _errorMessage = 'Authentication failed. Please try again.';
          _isAuthenticating = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Authentication error: $e';
          _isAuthenticating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.fingerprint,
              size: 80,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            Text(
              'VoiceSpend',
              style: AppTypography.headingLarge,
            ),
            const SizedBox(height: AppSpacing.itemGap),
            Text(
              'Authenticate to access your finances',
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            if (_isAuthenticating) ...[
              const CircularProgressIndicator(),
              const SizedBox(height: AppSpacing.itemGap),
              Text(
                'Waiting for fingerprint...',
                style: AppTypography.bodySmall,
              ),
            ] else ...[
              ElevatedButton.icon(
                onPressed: _triggerBiometricAuth,
                icon: const Icon(Icons.fingerprint),
                label: const Text('Authenticate'),
              ),
            ],
            if (_errorMessage != null) ...[
              const SizedBox(height: AppSpacing.itemGap),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: Colors.red[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red[900]),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
