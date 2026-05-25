import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:voicespend/core/constants/category_constants.dart';
import 'package:voicespend/data/models/catalog_model.dart';
import 'core/di/injection.dart';
import 'core/theme/app_theme.dart';
import 'core/services/notification_service.dart';
import 'core/constants/transaction_type_adapter.dart';
import 'core/navigation/app_router.dart';
import 'core/utils/app_logger.dart';
import 'data/local/hive_boxes.dart';
import 'data/models/expense_model.dart';
import 'data/models/category_model.dart';
import 'data/models/family_member_model.dart';
import 'data/models/settings_model.dart';
import 'data/models/product_model.dart';
import 'shared/providers/theme_provider.dart';
import 'shared/providers/locale_provider.dart';
import 'core/services/mock_data_service.dart';
import 'core/services/product_seeder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  try {
    // Initialize DI
    await configureDependencies();

    // Initialize Hive
    await Hive.initFlutter();
    _registerAdapters();
    await _openBoxes();

    // Initialize services
    await getIt<NotificationService>().initialize();
    await _initializeDefaults();

    // Seed mock data on first launch
    await MockDataService.seedMockDataIfNeeded();

    // Seed product catalog
    AppLogger.d('[v0] Starting product seeder...');
    try {
      await ProductSeeder.seedProductsIfNeeded();
      AppLogger.d('[v0] Product seeder completed successfully');
    } catch (e, stack) {
      AppLogger.e('[v0] Product seeder failed', e, stack);
    }
  } catch (e, stack) {
    AppLogger.e('[v0] Error during app initialization', e, stack);
  }

  runApp(const ProviderScope(child: VoiceSpendApp()));
}

void _registerAdapters() {
  Hive.registerAdapter(TransactionTypeAdapter());
  Hive.registerAdapter(ExpenseModelAdapter());
  Hive.registerAdapter(CategoryModelAdapter());
  Hive.registerAdapter(FamilyMemberModelAdapter());
  Hive.registerAdapter(SettingsModelAdapter());
  Hive.registerAdapter(ProductModelAdapter());
}

Future<void> _openBoxes() async {
  await Hive.openBox<ExpenseModel>(HiveBoxes.expenses);
  await Hive.openBox<CategoryModel>(HiveBoxes.categories);
  await Hive.openBox<FamilyMemberModel>(HiveBoxes.familyMembers);
  await Hive.openBox<SettingsModel>(HiveBoxes.settings);
  // await Hive.openBox<ProductModel>('products');
  await Hive.openBox<ProductModel>(HiveBoxes.products);
  await Hive.openBox<CatalogModel>(HiveBoxes.catalogs);
  await Hive.openBox(HiveBoxes.syncQueue);
}

Future<void> _initializeDefaults() async {
  final categoryBox = Hive.box<CategoryModel>(HiveBoxes.categories);
  if (categoryBox.isEmpty) {
    final defaults = CategoryConstants.defaultCategories.entries
        .map((e) => CategoryModel(
              id: e.key,
              name: e.value['name'] as String,
              createdAt: DateTime.now(),
              nameAr: e.value['nameAr'] as String,
              icon: e.value['icon'] as String,
              colorValue: e.value['color'] as int,
              keywords: List<String>.from(e.value['keywords'] as List),
              isDefault: true,
            ))
        .toList();
    for (final cat in defaults) {
      await categoryBox.put(cat.id, cat);
    }
  }
}

class VoiceSpendApp extends ConsumerWidget {
  const VoiceSpendApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'VoiceSpend',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
      ],
      routerConfig: appRouter,
    );
  }
}
