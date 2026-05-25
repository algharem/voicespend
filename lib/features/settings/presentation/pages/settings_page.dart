import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/providers/biometric_provider.dart';
import '../../../../shared/providers/locale_provider.dart';
import '../../../../shared/providers/theme_provider.dart';
import '../providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  // ProviderListenable get settingsProvider => null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsAsync = ref.watch(settingsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: settingsAsync.when(
        data: (settings) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          children: [
            _buildSectionHeader('Appearance'),
            _buildThemeSelector(ref, theme),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('Language & Region'),
            _buildLanguageSelector(context, ref, settings.language ?? 'ar'),
            const SizedBox(height: AppSpacing.itemGap),
            _buildCurrencySelector(context, ref, settings.currency ?? 'YER'),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('Notifications'),
            _buildNotificationToggles(ref, settings),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('Voice Parsing'),
            _buildVoiceParsingOptions(ref, settings, context),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('Security'),
            _buildSecurityOptions(ref, settings),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('Data'),
            _buildDataOptions(context, ref),
            const SizedBox(height: AppSpacing.sectionGap),
            _buildSectionHeader('About'),
            _buildAboutCard(theme),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.itemGap),
      child: Text(
        title,
        style: AppTypography.titleLarge.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildThemeSelector(WidgetRef ref, ThemeData theme) {
    return Card(
      child: Column(
        children: [
          RadioListTile<ThemeMode>(
            title: const Text('System'),
            value: ThemeMode.system,
            groupValue: ref.watch(themeProvider),
            onChanged: (_) => ref
                .read(themeProvider.notifier)
                .setThemeMode(AppThemeMode.system),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Light'),
            value: ThemeMode.light,
            groupValue: ref.watch(themeProvider),
            onChanged: (_) => ref
                .read(themeProvider.notifier)
                .setThemeMode(AppThemeMode.light),
          ),
          RadioListTile<ThemeMode>(
            title: const Text('Dark'),
            value: ThemeMode.dark,
            groupValue: ref.watch(themeProvider),
            onChanged: (_) => ref
                .read(themeProvider.notifier)
                .setThemeMode(AppThemeMode.dark),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageSelector(
      BuildContext context, WidgetRef ref, String currentLanguage) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.language),
        title: const Text('Language'),
        subtitle: Text(currentLanguage == 'ar' ? 'العربية' : 'English'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _showLanguageDialog(context, ref, currentLanguage),
      ),
    );
  }

  Widget _buildCurrencySelector(
      BuildContext context, WidgetRef ref, String currentCurrency) {
    return Card(
      child: ListTile(
        leading: const Icon(Icons.currency_exchange),
        title: const Text('Currency'),
        subtitle: Text(
            '${AppConstants.currencyNames[currentCurrency]} ($currentCurrency)'),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _showCurrencyDialog(context, ref, currentCurrency),
      ),
    );
  }

  Widget _buildVoiceParsingOptions(
      WidgetRef ref, dynamic settings, BuildContext context) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('AI-Powered Parsing'),
            subtitle: const Text(
                'Use AI to enhance expense recognition (Groq Llama 3.1)'),
            value: settings.enableAiParsing,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).updateAiParsing(value),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              'When enabled, AI parsing will attempt to extract expense details. If AI fails, it automatically falls back to rule-based parsing. Always requires a valid Groq API key.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationToggles(WidgetRef ref, dynamic settings) {
    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Daily Reminder'),
            subtitle: const Text('Remind me to log expenses'),
            value: settings.dailyReminderEnabled,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).updateDailyReminder(value),
          ),
          SwitchListTile(
            title: const Text('Budget Alerts'),
            subtitle: const Text('Warn when approaching budget limits'),
            value: settings.budgetAlertsEnabled,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).updateBudgetAlerts(value),
          ),
          SwitchListTile(
            title: const Text('Weekly Report'),
            subtitle: const Text('Receive weekly spending summary'),
            value: settings.weeklyReportEnabled,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).updateWeeklyReport(value),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityOptions(WidgetRef ref, dynamic settings) {
    final biometricAvailable = ref.watch(biometricAvailableProvider);
    final availableBiometrics = ref.watch(availableBiometricsProvider);

    return Card(
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('PIN Lock'),
            subtitle: const Text('Require PIN to open app'),
            value: settings.pinEnabled,
            onChanged: (value) =>
                ref.read(settingsProvider.notifier).updatePinEnabled(value),
          ),
          biometricAvailable.when(
            data: (isAvailable) => SwitchListTile(
              title: const Text('Biometric'),
              subtitle: isAvailable
                  ? const Text('Use fingerprint or face ID')
                  : const Text('Not available on this device'),
              value: isAvailable ? settings.biometricEnabled : false,
              onChanged: isAvailable
                  ? (value) async {
                      if (value) {
                        // Test biometric authentication
                        final authenticated = await ref
                            .read(biometricAuthenticationProvider(null).future);
                        if (authenticated) {
                          ref
                              .read(settingsProvider.notifier)
                              .updateBiometricEnabled(true);
                        }
                      } else {
                        ref
                            .read(settingsProvider.notifier)
                            .updateBiometricEnabled(false);
                      }
                    }
                  : null,
            ),
            loading: () => const SwitchListTile(
              title: Text('Biometric'),
              subtitle: Text('Checking...'),
              value: false,
              onChanged: null,
            ),
            error: (error, _) => SwitchListTile(
              title: const Text('Biometric'),
              subtitle: const Text('Error checking availability'),
              value: false,
              onChanged: null,
            ),
          ),
          availableBiometrics.when(
            data: (biometrics) {
              if (biometrics.isNotEmpty) {
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'Available: ${biometrics.map((b) => b.name).join(', ')}',
                    style: AppTypography.bodySmall,
                  ),
                );
              }
              return const SizedBox.shrink();
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildDataOptions(BuildContext context, WidgetRef ref) {
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(Icons.download),
            title: const Text('Export Data'),
            subtitle: const Text('CSV, Excel, or PDF'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => _showExportDialog(context),
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.backup),
            title: const Text('Backup & Restore'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {},
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(Icons.delete_forever, color: Colors.red[300]),
            title: Text('Reset All Data',
                style: TextStyle(color: Colors.red[300])),
            onTap: () => _showResetDialog(context, ref),
          ),
        ],
      ),
    );
  }

  Widget _buildAboutCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            Icon(
              Icons.account_balance_wallet,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              AppConstants.appName,
              style: AppTypography.headingSmall,
            ),
            Text(
              'Version ${AppConstants.appVersion}',
              style: AppTypography.bodySmall.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              AppConstants.appTagline,
              style: AppTypography.bodyMedium.copyWith(color: Colors.grey),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguageDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Language'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RadioListTile<String>(
              title: const Text('English'),
              value: 'en',
              groupValue: current,
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocale(value!);
                ref.read(settingsProvider.notifier).updateLanguage(value);
                Navigator.pop(context);
              },
            ),
            RadioListTile<String>(
              title: const Text('العربية'),
              value: 'ar',
              groupValue: current,
              onChanged: (value) {
                ref.read(localeProvider.notifier).setLocale(value!);
                ref.read(settingsProvider.notifier).updateLanguage(value);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCurrencyDialog(
      BuildContext context, WidgetRef ref, String current) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Select Currency'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: AppConstants.supportedCurrencies.length,
            itemBuilder: (context, index) {
              final currency = AppConstants.supportedCurrencies[index];
              return RadioListTile<String>(
                title:
                    Text('${AppConstants.currencyNames[currency]} ($currency)'),
                value: currency,
                groupValue: current,
                onChanged: (value) {
                  ref.read(settingsProvider.notifier).updateCurrency(value!);
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.table_chart),
              title: const Text('Export as CSV'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('Export as PDF'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _showResetDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset All Data?'),
        content: const Text(
            'This will permanently delete all your expenses. This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              // Implement reset logic
              Navigator.pop(context);
            },
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}
