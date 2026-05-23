import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import 'package:voicespend/core/errors/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../models/product_model.dart';
import '../../core/utils/app_logger.dart';

@Injectable(as: ProductRepository)
class ProductRepositoryImpl implements ProductRepository {
  late final Box<ProductModel> _productBox;
  bool _isInitialized = false;

  ProductRepositoryImpl() {
    _initBox();
  }

  void _initBox() {
    try {
      AppLogger.d(
          '[v0] ProductRepositoryImpl._initBox - checking if box is open');
      if (Hive.isBoxOpen('products')) {
        _productBox = Hive.box<ProductModel>('products');
        _isInitialized = true;
        AppLogger.d(
            '[v0] Products box initialized successfully from existing open box');
      } else {
        AppLogger.w(
            '[v0] Products box not open yet - will open on first access');
      }
    } catch (e) {
      AppLogger.e('[v0] Failed to init products box', e, StackTrace.current);
    }
  }

  Future<void> _ensureBoxOpen() async {
    if (!_isInitialized) {
      try {
        if (Hive.isBoxOpen('products')) {
          _productBox = Hive.box<ProductModel>('products');
          _isInitialized = true;
          AppLogger.d('[v0] Box already open, using existing box');
        } else {
          // Try to open the box if it's not already open
          AppLogger.d('[v0] Box not open, attempting to open...');
          _productBox = await Hive.openBox<ProductModel>('products');
          _isInitialized = true;
          AppLogger.d('[v0] Successfully opened products box');
        }
      } catch (e) {
        AppLogger.e('[v0] Failed to ensure products box is open', e,
            StackTrace.current);
        throw DatabaseFailure('Products box not initialized',
            stackTrace: StackTrace.current);
      }
    }
  }

  @override
  Future<List<ProductEntity>> getAllProducts() async {
    try {
      await _ensureBoxOpen();
      return _productBox.values.map((m) => m.toEntity()).toList();
    } catch (e, stack) {
      AppLogger.e('Failed to get all products', e, stack);
      throw DatabaseFailure('Failed to load products', stackTrace: stack);
    }
  }

  @override
  Future<ProductEntity?> getProductById(String id) async {
    try {
      await _ensureBoxOpen();
      final product = _productBox.values.firstWhere(
        (p) => p.id == id,
        orElse: () => throw Exception('Product not found'),
      );
      return product.toEntity();
    } catch (e) {
      return null;
    }
  }

  @override
  Future<List<ProductEntity>> searchProducts(String query) async {
    try {
      await _ensureBoxOpen();
      final lowerQuery = query.toLowerCase();
      return _productBox.values
          .where((p) =>
              p.nameAr.contains(query) ||
              p.nameEn.toLowerCase().contains(lowerQuery) ||
              p.aliases.any((a) => a.toLowerCase().contains(lowerQuery)))
          .map((m) => m.toEntity())
          .toList();
    } catch (e, stack) {
      AppLogger.e('Failed to search products', e, stack);
      throw DatabaseFailure('Failed to search products', stackTrace: stack);
    }
  }

  @override
  Future<void> addProduct(ProductEntity product) async {
    try {
      await _ensureBoxOpen();
      final model = ProductModel(
        id: product.id,
        nameAr: product.nameAr,
        nameEn: product.nameEn,
        basePrice: product.basePrice,
        baseQuantity: product.baseQuantity,
        baseUnit: product.baseUnit,
        aliases: product.aliases,
        category: product.category,
      );
      await _productBox.put(product.id, model);
    } catch (e, stack) {
      AppLogger.e('Failed to add product', e, stack);
      throw DatabaseFailure('Failed to save product', stackTrace: stack);
    }
  }

  @override
  Future<void> addProducts(List<ProductEntity> products) async {
    try {
      AppLogger.d(
          '[v0] ProductRepositoryImpl.addProducts - adding ${products.length} products');
      await _ensureBoxOpen();
      final models = <String, ProductModel>{};
      for (final product in products) {
        models[product.id] = ProductModel(
          id: product.id,
          nameAr: product.nameAr,
          nameEn: product.nameEn,
          basePrice: product.basePrice,
          baseQuantity: product.baseQuantity,
          baseUnit: product.baseUnit,
          aliases: product.aliases,
          category: product.category,
        );
      }
      AppLogger.d(
          '[v0] ProductRepositoryImpl.addProducts - saving to Hive box');
      await _productBox.putAll(models);
      AppLogger.d(
          '[v0] ProductRepositoryImpl.addProducts - successfully saved ${models.length} products to box');
    } catch (e, stack) {
      AppLogger.e('[v0] Failed to add products', e, stack);
      throw DatabaseFailure('Failed to save products', stackTrace: stack);
    }
  }

  @override
  Future<void> clearProducts() async {
    try {
      await _ensureBoxOpen();
      await _productBox.clear();
    } catch (e, stack) {
      AppLogger.e('Failed to clear products', e, stack);
      throw DatabaseFailure('Failed to clear products', stackTrace: stack);
    }
  }
}

extension ProductModelToEntity on ProductModel {
  ProductEntity toEntity() => ProductEntity(
        id: id,
        nameAr: nameAr,
        nameEn: nameEn,
        basePrice: basePrice,
        baseQuantity: baseQuantity,
        baseUnit: baseUnit,
        aliases: aliases,
        category: category,
      );
}
