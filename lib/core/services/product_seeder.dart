import '../../domain/entities/product_entity.dart';
import '../../data/repositories/product_repository_impl.dart';
import '../utils/app_logger.dart';

class ProductSeeder {
  static ProductRepositoryImpl? _productRepo;

  static ProductRepositoryImpl _getRepo() {
    try {
      AppLogger.d('[v0] ProductSeeder._getRepo - creating repository instance');
      return ProductRepositoryImpl();
    } catch (e) {
      AppLogger.e('[v0] Failed to initialize product repository', e, StackTrace.current);
      rethrow;
    }
  }

  static Future<ProductRepositoryImpl> _ensureRepo() async {
    if (_productRepo == null) {
      AppLogger.d('[v0] ProductSeeder._ensureRepo - initializing repository');
      _productRepo = _getRepo();
    }
    return _productRepo!;
  }

  /// Yemeni product catalog with realistic prices
  static final List<ProductEntity> _yemeniProducts = [
    ProductEntity(
      id: 'bn_khawlani',
      nameAr: 'بن خولاني',
      nameEn: 'Yemeni Coffee',
      basePrice: 8000,  // 8000 YER per kilogram
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['قهوة', 'خولاني', 'بن'],
      category: 'مشروبات',
    ),
    ProductEntity(
      id: 'sugar',
      nameAr: 'سكر',
      nameEn: 'Sugar',
      basePrice: 600,
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['سكر ابيض', 'ركاز', 'السكري'],
      category: 'غذاء',
    ),
    ProductEntity(
      id: 'rice',
      nameAr: 'أرز',
      nameEn: 'Rice',
      basePrice: 1200,
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['رز', 'أرز ياسمين', 'الرز'],
      category: 'غذاء',
    ),
    ProductEntity(
      id: 'flour',
      nameAr: 'دقيق',
      nameEn: 'Flour',
      basePrice: 450,
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['طحين', 'دقيق قمح'],
      category: 'غذاء',
    ),
    ProductEntity(
      id: 'oil',
      nameAr: 'زيت',
      nameEn: 'Oil',
      basePrice: 1800,
      baseQuantity: 1,
      baseUnit: 'لتر',
      aliases: ['زيت نباتي', 'الزيت'],
      category: 'غذاء',
    ),
    ProductEntity(
      id: 'milk',
      nameAr: 'حليب',
      nameEn: 'Milk',
      basePrice: 1200,
      baseQuantity: 1,
      baseUnit: 'لتر',
      aliases: ['لبن', 'حليب طازج'],
      category: 'ألبان',
    ),
    ProductEntity(
      id: 'bread',
      nameAr: 'خبز',
      nameEn: 'Bread',
      basePrice: 150,
      baseQuantity: 1,
      baseUnit: 'جم',
      aliases: ['عيش', 'خبز سوداني', 'الخبز'],
      category: 'غذاء',
    ),
    ProductEntity(
      id: 'eggs',
      nameAr: 'بيض',
      nameEn: 'Eggs',
      basePrice: 400,
      baseQuantity: 12,
      baseUnit: 'حبة',
      aliases: ['بيضات', 'البيض'],
      category: 'ألبان',
    ),
    ProductEntity(
      id: 'tomato',
      nameAr: 'طماطم',
      nameEn: 'Tomato',
      basePrice: 800,
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['الطماطم', 'تماتم'],
      category: 'خضار',
    ),
    ProductEntity(
      id: 'onion',
      nameAr: 'بصل',
      nameEn: 'Onion',
      basePrice: 600,
      baseQuantity: 1,
      baseUnit: 'كيلو',
      aliases: ['البصل'],
      category: 'خضار',
    ),
  ];

  /// Seeds product catalog if not already seeded
  static Future<void> seedProductsIfNeeded() async {
    try {
      AppLogger.d('[v0] ProductSeeder.seedProductsIfNeeded starting...');
      final repo = await _ensureRepo();
      final existing = await repo.getAllProducts();
      AppLogger.d('[v0] Found ${existing.length} existing products in catalog');
      
      if (existing.isEmpty) {
        AppLogger.d('[v0] Seeding Yemeni product catalog with ${_yemeniProducts.length} products...');
        await repo.addProducts(_yemeniProducts);
        final seeded = await repo.getAllProducts();
        AppLogger.d('[v0] Product catalog seeded successfully. Catalog now has ${seeded.length} products');
        AppLogger.d('[v0] Products: ${seeded.map((p) => '${p.nameAr}(${p.basePrice} YER/${p.baseUnit})').join(", ")}');
      } else {
        AppLogger.d('[v0] Catalog already seeded');
      }
    } catch (e, stack) {
      AppLogger.e('[v0] Failed to seed products', e, stack);
    }
  }

  /// Clears all products (for testing)
  static Future<void> clearProducts() async {
    try {
      final repo = await _ensureRepo();
      await repo.clearProducts();
      AppLogger.d('[v0] Products cleared');
    } catch (e, stack) {
      AppLogger.e('[v0] Failed to clear products', e, stack);
    }
  }
}
