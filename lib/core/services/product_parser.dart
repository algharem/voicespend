// import '../domain/entities/product_entity.dart';
// import '../data/repositories/product_repository_impl.dart';
import 'package:voicespend/core/utils/app_logger.dart';
import 'package:voicespend/data/repositories/product_repository_impl.dart';
import 'package:voicespend/domain/entities/product_entity.dart';

import 'parser/quantity_parser.dart';
import 'parser/unit_converter.dart';
import 'parser/fuzzy_matcher.dart';
import 'parser/product_parse_result.dart';
// import 'app_logger.dart';

class ProductParser {
  final ProductRepositoryImpl productRepo;

  ProductParser({required this.productRepo});

  /// Parses product information from input text
  /// Returns typed ProductParseResult with all extracted fields
  Future<ProductParseResult> parseProduct(String input) async {
    try {
      final text = input.trim();
      AppLogger.d('[v0] ProductParser.parseProduct input: $text');

      // Extract quantity and unit using QuantityParser (prioritizes Arabic fractions)
      final quantity = QuantityParser.parseQuantity(text);
      AppLogger.d('[v0] QuantityParser extracted quantity: $quantity');

      // Extract unit
      var unit = UnitConverter.extractUnit(text);
      AppLogger.d('[v0] Extracted quantity: $quantity, unit: $unit');

      // Remove quantity patterns first (e.g., "نص كيلو", "500 جم", "نصف كيلو")
      var productName = text
          .replaceAll(RegExp(r'نص\s*(كيلو|جم|جرام|لتر|مل)'), '') // نص + unit
          .replaceAll(RegExp(r'ربع\s*(كيلو|جم|جرام|لتر|مل)'), '') // ربع + unit
          .replaceAll(
              RegExp(r'(\d+(?:\.\d+)?)\s*(جم|جرام|كيلو|لتر|مل|كوب|باكت)'),
              '') // number + unit
          .replaceAll(RegExp(r'[،،،]'), '') // Remove commas
          .trim();

      // Remove action verbs (اشتريت, شريت, اخذت, etc.)
      final actionVerbs = [
        'اشتريت',
        'اشتريتهن',
        'اشتريتها',
        'شريت',
        'شريتها',
        'اخذت',
        'خذت',
        'اشتري',
        'اريد',
        'بدي',
        'ابي'
      ];
      for (final verb in actionVerbs) {
        productName = productName
            .replaceAll(RegExp('${RegExp.escape(verb)}\\s*'), '')
            .trim();
      }

      // Remove currency patterns (ب ريال يمني, ب SR, ب 5,000 ريال, etc.)
      productName = productName
          .replaceAll(RegExp(r'\s+ب\s+\d+.*'), '') // number + currency
          .replaceAll(
              RegExp(r'\s+ب\s*(ريال|دولار|شيكل|SR|YER|SAR|AED|USD|JOD).*$'),
              '') // ب + currency name
          .replaceAll(RegExp(r',ريال.*$'), '') // ,ريال...
          .trim();

      // Remove standalone "ب" (preposition for)
      productName = productName.replaceAll(RegExp(r'\s*ب\s+'), ' ').trim();

      // Remove connecting/filler words (و، او، ال) at start/end
      productName =
          productName.replaceAll(RegExp(r'^\s*(و|او|ال)\s+'), '').trim();
      productName = productName.replaceAll(RegExp(r'\s+(و|او|ال)$'), '').trim();

      // Remove multiple spaces
      productName = productName.replaceAll(RegExp(r'\s+'), ' ').trim();

      AppLogger.d('[v0] Extracted product name: $productName');

      // Search for product in catalog
      final allProducts = await productRepo.getAllProducts();
      AppLogger.d('[v0] Loaded ${allProducts.length} products from catalog');
      if (allProducts.isNotEmpty) {
        AppLogger.d(
            '[v0] First 3 products: ${allProducts.take(3).map((p) => p.nameAr).toList()}');
      }

      final candidates = allProducts.map((p) => p.nameAr).toList();

      ProductEntity? matchedProduct;
      double similarity = 0;

      // Try exact match first
      for (final product in allProducts) {
        if (product.nameAr.contains(productName) ||
            productName.contains(product.nameAr)) {
          matchedProduct = product;
          similarity = 1.0;
          AppLogger.d('[v0] Found exact match: ${product.nameAr}');
          break;
        }

        // Try alias match
        for (final alias in product.aliases) {
          if (alias.contains(productName) || productName.contains(alias)) {
            matchedProduct = product;
            similarity = 0.95;
            AppLogger.d(
                '[v0] Found alias match: ${product.nameAr} (alias: $alias)');
            break;
          }
        }
        if (matchedProduct != null) break;
      }

      // Use fuzzy matching if no exact match
      if (matchedProduct == null && productName.isNotEmpty) {
        AppLogger.d(
            '[v0] No exact match, attempting fuzzy matching for: $productName');
        final bestMatch =
            FuzzyMatcher.findBestMatch(productName, candidates, threshold: 0.6);
        if (bestMatch != null) {
          matchedProduct = allProducts.firstWhere((p) => p.nameAr == bestMatch);
          similarity = FuzzyMatcher.calculateSimilarity(productName, bestMatch);
          AppLogger.d(
              '[v0] Fuzzy match found: $bestMatch (similarity: $similarity)');
        } else {
          AppLogger.d('[v0] No fuzzy match found (threshold: 0.6)');
        }
      }

      if (matchedProduct == null) {
        AppLogger.w('[v0] Product not found in catalog for: $productName');
        return ProductParseResult(
          success: false,
          error: 'Product not found in catalog',
          productName: productName,
          quantity: quantity,
          unit: unit ?? 'جم',
        );
      }

      AppLogger.d(
          '[v0] Using product: ${matchedProduct.nameAr}, basePrice: ${matchedProduct.basePrice} YER/${matchedProduct.baseUnit}, baseQty: ${matchedProduct.baseQuantity}');

      // Normalize quantity to base unit (كيلو for weight, لتر for volume)
      final normalized = UnitConverter.normalizeQuantity(quantity, unit);
      final normalizedQty = normalized['normalizedQuantity'] as double;
      final baseUnit = normalized['baseUnit'] as String;

      // Calculate price using normalized quantity
      // totalPrice = normalizedQty / baseQuantity * basePrice
      // For 0.5 كيلو of oil at 1800 YER/1كيلو: (0.5 / 1) * 1800 = 900
      // For 1 كيلو of oil at 1800 YER/1كيلو: (1 / 1) * 1800 = 1800
      final totalPrice = (normalizedQty / matchedProduct.baseQuantity) *
          matchedProduct.basePrice;
      final unitPrice = matchedProduct.basePrice / matchedProduct.baseQuantity;

      AppLogger.d(
          '[v0] Quantity: requested=$quantity $unit, normalized=$normalizedQty $baseUnit');
      AppLogger.d(
          '[v0] Price: basePrice=${matchedProduct.basePrice}, baseQty=${matchedProduct.baseQuantity}, unitPrice=$unitPrice, totalPrice=$totalPrice');

      return ProductParseResult(
        success: true,
        productId: matchedProduct.id,
        productName: matchedProduct.nameAr,
        quantity: quantity,
        unit: unit ?? 'جم',
        baseUnit: baseUnit,
        normalizedQuantity: normalizedQty,
        unitPrice: unitPrice,
        totalPrice: totalPrice,
        similarity: similarity,
        category: matchedProduct.category,
      );
    } catch (e, stack) {
      AppLogger.e('[v0] Failed to parse product', e, stack);
      return ProductParseResult(
        success: false,
        error: e.toString(),
      );
    }
  }

  /// Searches for products by name
  Future<List<ProductEntity>> searchProducts(String query) async {
    try {
      return await productRepo.searchProducts(query);
    } catch (e, stack) {
      AppLogger.e('Failed to search products', e, stack);
      return [];
    }
  }
}
