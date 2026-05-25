import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:voicespend/core/services/product_parser.dart';
import 'package:voicespend/core/utils/app_logger.dart';
import 'package:voicespend/data/repositories/product_repository_impl.dart';

final productRepositoryProvider = Provider<ProductRepositoryImpl>((ref) {
  return ProductRepositoryImpl();
});

final productParserProvider = Provider<ProductParser>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return ProductParser(productRepo: repo);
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
