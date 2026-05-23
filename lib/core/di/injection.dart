import 'package:get_it/get_it.dart';
import '../../data/repositories/category_repository_impl.dart';
import '../../data/repositories/expense_repository_impl.dart';
import '../../data/repositories/family_repository_impl.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../../data/repositories/settings_repository_impl.dart';
import '../../domain/repositories/category_repository.dart';
import '../../domain/repositories/expense_repository.dart';
import '../../domain/repositories/family_repository.dart';
import '../../domain/repositories/product_repository.dart';
import '../../features/settings/domain/repositories/settings_repository.dart';
import '../services/biometric_service.dart';
import '../services/encryption_service.dart';
import '../services/logger_service.dart';
import '../services/notification_service.dart';
import '../services/product_parser.dart';
import '../services/voice_service.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // Logger
  getIt.registerLazySingleton<AppLogger>(() => AppLogger());

  // Services
  getIt.registerLazySingleton<NotificationService>(() => NotificationService());
  getIt.registerLazySingleton<BiometricService>(() => BiometricService());
  getIt.registerLazySingleton<EncryptionService>(() => EncryptionService());
  getIt.registerFactory<VoiceService>(() => VoiceService());

  // Repositories
  getIt.registerLazySingleton<ExpenseRepository>(
      () => ExpenseRepositoryImpl());
  getIt.registerLazySingleton<CategoryRepository>(
      () => CategoryRepositoryImpl());
  getIt.registerLazySingleton<FamilyRepository>(
      () => FamilyRepositoryImpl());
  getIt.registerLazySingleton<ProductRepository>(
      () => ProductRepositoryImpl());
  getIt.registerLazySingleton<SettingsRepository>(
      () => SettingsRepositoryImpl(getIt<AppLogger>()));

  // Parsers
  getIt.registerFactory<ProductParser>(
      () => ProductParser(productRepo: getIt<ProductRepository>()));
}
