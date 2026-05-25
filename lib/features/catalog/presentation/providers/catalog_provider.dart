import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../../../domain/entities/catalog_entity.dart';
import '../../../../domain/entities/product_entity.dart';
import '../../../../data/repositories/product_repository_impl.dart';
import '../../../../core/utils/app_logger.dart';

final productRepositoryProvider = Provider((ref) {
  return ProductRepositoryImpl();
});

final catalogsProvider = FutureProvider<List<CatalogEntity>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getAllCatalogs();
});

final activeCatalogProvider = StateProvider<String?>((ref) {
  return null; // Will be set by the app when a catalog is selected
});

final catalogProductsProvider =
    FutureProvider<List<ProductEntity>>((ref) async {
  final activeCatalogId = ref.watch(activeCatalogProvider);
  final repo = ref.watch(productRepositoryProvider);

  if (activeCatalogId == null) {
    return [];
  }

  return repo.getProductsByCatalog(activeCatalogId);
});

class CatalogsNotifier extends AsyncNotifier<List<CatalogEntity>> {
  late ProductRepositoryImpl _repo;

  @override
  Future<List<CatalogEntity>> build() async {
    _repo = ref.watch(productRepositoryProvider);
    return _repo.getAllCatalogs();
  }

  Future<void> createCatalog(String name, {String? description}) async {
    final catalog = CatalogEntity(
      id: const Uuid().v4(),
      name: name,
      description: description,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    try {
      await _repo.createCatalog(catalog);
      // Refresh the list
      ref.invalidateSelf();
      AppLogger.d(
          '=======createCatalog===========[v0] Catalog created successfully: $name');
    } catch (e) {
      AppLogger.e(
          '======================createCatalog===========[v0] Failed to create catalog',
          e,
          StackTrace.current);
      rethrow;
    }
  }

  Future<void> updateCatalog(CatalogEntity catalog) async {
    try {
      await _repo.updateCatalog(catalog);
      ref.invalidateSelf();
      AppLogger.d('[v0] Catalog updated successfully');
    } catch (e) {
      AppLogger.e('[v0] Failed to update catalog', e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> deleteCatalog(String catalogId) async {
    try {
      await _repo.deleteCatalog(catalogId);
      ref.invalidateSelf();
      AppLogger.d('[v0] Catalog deleted successfully');
    } catch (e) {
      AppLogger.e('[v0] Failed to delete catalog', e, StackTrace.current);
      rethrow;
    }
  }
}

final catalogsNotifierProvider =
    AsyncNotifierProvider<CatalogsNotifier, List<CatalogEntity>>(
  () => CatalogsNotifier(),
);

class CatalogProductsNotifier
    extends FamilyAsyncNotifier<List<ProductEntity>, String> {
  late ProductRepositoryImpl _repo;
  late String _catalogId; // Store the catalog ID

  @override
  Future<List<ProductEntity>> build(String catalogId) async {
    _repo = ref.watch(productRepositoryProvider);
    _catalogId = catalogId; // Store it here
    return _repo.getProductsByCatalog(catalogId);
  }

  // @override
  // Future<List<ProductEntity>> build(String catalogId) async {
  //   _repo = ref.watch(productRepositoryProvider);
  //   return _repo.getProductsByCatalog(catalogId);
  // }

  Future<void> addProduct({
    required String nameAr,
    required String nameEn,
    required double basePrice,
    double baseQuantity = 1.0,
    String baseUnit = 'جم',
    List<String> aliases = const [],
    String category = 'أخرى',
  }) async {
    try {
      final product = ProductEntity(
        id: const Uuid().v4(),
        nameAr: nameAr,
        nameEn: nameEn,
        basePrice: basePrice,
        baseQuantity: baseQuantity,
        baseUnit: baseUnit,
        aliases: aliases,
        category: category,
      );

      // FIX: Use the catalogId from the provider's argument
      // final catalogId = this.arg; // Access the family parameter
      await _repo.addProductToCatalog(product, _catalogId); // Use stored value
      ref.invalidateSelf();
      AppLogger.d('[v0] Product added to catalog: $nameAr');
    } catch (e) {
      AppLogger.e('[v0] Failed to add product', e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> deleteProduct(String productId) async {
    try {
      await _repo.deleteProductFromCatalog(productId);
      ref.invalidateSelf();
      AppLogger.d('[v0] Product deleted from catalog');
    } catch (e) {
      AppLogger.e('[v0] Failed to delete product', e, StackTrace.current);
      rethrow;
    }
  }
}

// ✅ CORRECT FIX - Replace the last line with this:
final catalogProductsNotifierProvider = AsyncNotifierProvider.family<
    CatalogProductsNotifier, List<ProductEntity>, String>(
  () => CatalogProductsNotifier(),
);
