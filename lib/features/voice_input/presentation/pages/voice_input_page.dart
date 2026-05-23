import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart'; // ✅ Required for context.pop()
import 'package:uuid/uuid.dart';
import 'package:voicespend/core/di/injection.dart';
import 'package:voicespend/core/utils/app_logger.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/services/parser/expense_parser.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/currency_utils.dart';
import '../../../../core/utils/date_utils.dart';
import '../../../../domain/entities/expense_entity.dart';
import '../../../../domain/repositories/expense_repository.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../../../shared/providers/locale_provider.dart';
import '../providers/voice_provider.dart';
import '../widgets/animated_mic_button.dart';
import '../widgets/voice_waveform.dart';

class VoiceInputPage extends ConsumerStatefulWidget {
  const VoiceInputPage({super.key});

  @override
  ConsumerState<VoiceInputPage> createState() => _VoiceInputPageState();
}

class _VoiceInputPageState extends ConsumerState<VoiceInputPage> {
  String _currentTranscript = '';

  @override
  Widget build(BuildContext context) {
    final voiceState = ref.watch(voiceStateProvider);
    final transcriptAsync = ref.watch(transcriptProvider);
    final parsedExpense = ref.watch(parsedExpenseProvider);
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);

    // ✅ Handle final transcript updates with deferred parsing
    ref.listen(finalTranscriptProvider, (previous, next) {
      next.whenData((transcript) {
        if (transcript.isNotEmpty) {
          setState(() => _currentTranscript = transcript);
          AppLogger.d('[v0] Parsing final transcript: $transcript');
          // ✅ Defer parsing to next frame to avoid build-cycle conflicts
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final productParser = ref.read(productParserProvider);
            ref
                .read(parsedExpenseProvider.notifier)
                .parse(transcript, productParser);
          });
        }
      });
    });

    // ✅ When parsing completes, defer voice state update
    ref.listen(parsedExpenseProvider, (previous, next) {
      next.whenData((expense) {
        if (expense != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            final service = ref.read(voiceServiceProvider);
            service.updateState(VoiceProcessingState.parsed);
          });
        }
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Voice Input'),
        leading: IconButton(
            icon: const Icon(Icons.close),
            // ✅ Use go_router's context.pop()
            onPressed: () {
              if (context.canPop()) {
                context.pop(); // ✅ Safe: has previous route
              } else {
                context.go('/dashboard'); // ✅ Fallback: navigate to home/root
              }
            }),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () async {
              final service = ref.read(voiceServiceProvider);
              final locales = await service.getAvailableLocales();
              if (!mounted) return;
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Available Speech Locales'),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: locales
                          .map((locale) => Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child:
                                    Text('${locale.name} (${locale.localeId})'),
                              ))
                          .toList(),
                    ),
                  ),
                  actions: [
                    TextButton(
                      // ✅ Use go_router's context.pop()
                      onPressed: () => context.pop(),
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              ref.read(localeProvider.notifier).setLocale(value);
            },
            itemBuilder: (context) {
              final currentLang = locale.languageCode;
              return [
                PopupMenuItem(
                  value: 'en',
                  child: Row(
                    children: [
                      if (currentLang == 'en')
                        Icon(Icons.check, color: theme.colorScheme.primary)
                      else
                        const SizedBox(width: 24),
                      const SizedBox(width: 8),
                      const Text('English'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'ar',
                  child: Row(
                    children: [
                      if (currentLang == 'ar')
                        Icon(Icons.check, color: theme.colorScheme.primary)
                      else
                        const SizedBox(width: 24),
                      const SizedBox(width: 8),
                      const Text('العربية'),
                    ],
                  ),
                ),
              ];
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.screenPadding),
          child: Column(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    voiceState.when(
                      data: (state) {
                        if (state == VoiceProcessingState.listening) {
                          return const VoiceWaveform(isActive: true);
                        }
                        return const SizedBox.shrink();
                      },
                      loading: () => const SizedBox.shrink(),
                      error: (_, __) => const SizedBox.shrink(),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      _getStatusText(voiceState),
                      style: AppTypography.headingMedium.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    if (_currentTranscript.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '"$_currentTranscript"',
                          style: AppTypography.bodyLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                  ],
                ),
              ),
              if (parsedExpense.valueOrNull != null)
                _buildParsedPreview(parsedExpense.value!, theme),
              const SizedBox(height: 24),
              AnimatedMicButton(
                onTap: () => _handleMicTap(ref),
                isListening:
                    voiceState.valueOrNull == VoiceProcessingState.listening,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParsedPreview(ParsedExpense parsed, ThemeData theme) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Parsed Expense', style: AppTypography.titleLarge),
              IconButton(
                icon: const Icon(Icons.edit),
                onPressed: () => _showEditDialog(parsed),
              ),
            ],
          ),
          const Divider(),
          _buildParsedRow(
              'Amount',
              parsed.amount != null
                  ? CurrencyUtils.formatAmount(
                      parsed.amount!, parsed.currency ?? 'YER')
                  : 'Not detected'),
          _buildParsedRow('Category', parsed.category ?? 'Not detected'),
          _buildParsedRow(
              'Date',
              parsed.date != null
                  ? AppDateUtils.formatRelative(parsed.date!)
                  : 'Today'),
          if (parsed.merchant != null)
            _buildParsedRow('Merchant', parsed.merchant!),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () => _saveExpense(parsed),
              icon: const Icon(Icons.check),
              label: const Text('Save Expense'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParsedRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Text('$label: ',
              style: AppTypography.bodyMedium
                  .copyWith(fontWeight: FontWeight.w600)),
          Text(value, style: AppTypography.bodyMedium),
        ],
      ),
    );
  }

  String _getStatusText(AsyncValue<VoiceProcessingState> state) {
    return state.when(
      data: (s) {
        switch (s) {
          case VoiceProcessingState.idle:
            return 'Tap the microphone to start';
          case VoiceProcessingState.requestingPermission:
            return 'Requesting microphone permission...';
          case VoiceProcessingState.ready:
            return 'Ready to listen';
          case VoiceProcessingState.listening:
            return 'Listening...';
          case VoiceProcessingState.processing:
            return 'Processing...';
          case VoiceProcessingState.parsed:
            return 'Expense parsed!';
          case VoiceProcessingState.saving:
            return 'Saving...';
          case VoiceProcessingState.success:
            return 'Expense saved!';
          case VoiceProcessingState.failed:
            return 'Something went wrong';
        }
      },
      loading: () => 'Loading...',
      error: (_, __) => 'Error occurred',
    );
  }

  Future<void> _handleMicTap(WidgetRef ref) async {
    final service = ref.read(voiceServiceProvider);
    final locale = ref.read(localeProvider);
    final currentState = service.currentState;

    if (currentState == VoiceProcessingState.listening) {
      await service.stopListening();
    } else {
      setState(() => _currentTranscript = '');
      ref.read(parsedExpenseProvider.notifier).clear();

      // Map Flutter locale to speech_to_text locale ID
      var localeId = locale.languageCode == 'ar' ? 'ar_SA' : 'en_US';

      // Check if Arabic is supported, fallback to English if not
      if (locale.languageCode == 'ar') {
        final isArabicSupported = await service.isArabicSupported();
        if (!isArabicSupported) {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content:
                  Text('Arabic not supported on this device. Using English.'),
              duration: Duration(seconds: 2),
            ),
          );
          localeId = 'en_US';
        }
      }

      await service.startListening(
        localeId: localeId,
        onResult: (text) {
          // onResult is handled via the transcriptProvider stream
        },
      );
    }
  }

  void _showEditDialog(ParsedExpense parsed) {
    double? editAmount = parsed.amount;
    String? editCategory = parsed.category;
    String? editCurrency = parsed.currency ?? 'USD';
    String? editDescription = parsed.description;

    final amountController =
        TextEditingController(text: editAmount?.toString());
    final currencyController = TextEditingController(text: editCurrency);
    final categoryController = TextEditingController(text: editCategory);
    final descriptionController = TextEditingController(text: editDescription);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Expense'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                onChanged: (value) =>
                    editAmount = double.tryParse(value) ?? editAmount,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: currencyController,
                decoration: const InputDecoration(labelText: 'Currency'),
                onChanged: (value) => editCurrency = value,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                onChanged: (value) => editCategory = value,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                maxLines: 2,
                onChanged: (value) => editDescription = value,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              amountController.dispose();
              currencyController.dispose();
              categoryController.dispose();
              descriptionController.dispose();
              // ✅ Use go_router's context.pop()
              context.pop();
            },
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final edited = parsed.copyWith(
                amount: editAmount,
                category: editCategory,
                currency: editCurrency,
                description: editDescription,
              );
              ref.read(parsedExpenseProvider.notifier).state =
                  AsyncValue.data(edited);
              amountController.dispose();
              currencyController.dispose();
              categoryController.dispose();
              descriptionController.dispose();
              // ✅ Use go_router's context.pop() with deferred execution
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) context.pop();
              });
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _saveExpense(ParsedExpense parsed) async {
    try {
      ref.read(parsedExpenseProvider.notifier).state =
          const AsyncValue.loading();

      final expense = ExpenseEntity(
        id: const Uuid().v4(),
        amount: parsed.amount ?? 0,
        currency: parsed.currency ?? 'YER',
        categoryId: _getCategoryId(parsed.category),
        description: parsed.description ?? '',
        expenseDate: parsed.date ?? DateTime.now(),
        createdAt: DateTime.now(),
        merchantName: parsed.merchant,
        voiceTranscript: parsed.rawTranscript,
        isSynced: false,
      );

      AppLogger.i('Saving expense: ${expense.id}');
      final repository = getIt<ExpenseRepository>();
      await repository.addExpense(expense);

      ref.read(parsedExpenseProvider.notifier).clear();

      // ✅ Defer UI updates to next frame to avoid _debugLocked
      if (!mounted) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Expense saved successfully!')),
        );
        // ✅ Use go_router's context.pop() - safe & synchronized
        // context.pop();
        // if (context.canPop()) {
        //   context.pop();
        // } else {
        //   context.go('/dashboard'); // Fallback to home if no history
        // }
        // OR: Navigate to specific route after save:
        // context.go('/'); // or '/dashboard', '/expenses', etc.
      });
    } catch (e, stack) {
      AppLogger.e('Error saving expense');

      if (!mounted) return;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error saving expense: $e')),
          );
        }
      });
    }
  }

  String _getCategoryId(String? categoryName) {
    const categoryMap = {
      'Food': 'food',
      'Groceries': 'groceries',
      'Transportation': 'transportation',
      'Fuel': 'fuel',
      'Medical': 'medical',
      'Utilities': 'utilities',
      'Shopping': 'shopping',
      'Entertainment': 'entertainment',
      'Education': 'education',
      'Family': 'family',
    };
    return categoryMap[categoryName ?? ''] ?? 'other';
  }

  @override
  void dispose() {
    // Clean up any controllers if needed
    super.dispose();
  }
}
