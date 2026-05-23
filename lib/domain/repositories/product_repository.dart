import '../entities/product_entity.dart';

abstract class ProductRepository {
  Future<List<ProductEntity>> getAllProducts();
  Future<ProductEntity?> getProductById(String id);
  Future<List<ProductEntity>> searchProducts(String query);
  Future<void> addProduct(ProductEntity product);
  Future<void> addProducts(List<ProductEntity> products);
  Future<void> clearProducts();
}
