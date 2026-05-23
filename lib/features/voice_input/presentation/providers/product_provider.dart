import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/core/di/injection.dart';
import 'package:voicespend/core/services/product_parser.dart';
import 'package:voicespend/core/utils/app_logger.dart';
import 'package:voicespend/domain/repositories/product_repository.dart';

final productRepositoryProvider = Provider<ProductRepository>((ref) {
  return getIt<ProductRepository>();
});

final productParserProvider = Provider<ProductParser>((ref) {
  return getIt<ProductParser>();
});

final allProductsProvider = FutureProvider<List>((ref) async {
  try {
    final repo = ref.watch(productRepositoryProvider);
    return await repo.getAllProducts();
  } catch (e, stack) {
    AppLogger.e('Failed to load all products', e, stack);
    rethrow;
  }
});
