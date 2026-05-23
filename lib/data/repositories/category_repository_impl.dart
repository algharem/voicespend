import 'package:hive/hive.dart';
import 'package:injectable/injectable.dart';
import '../../core/constants/category_constants.dart';
import '../../core/errors/failures.dart';
import '../../core/utils/app_logger.dart';
import '../../domain/entities/category_entity.dart';
import '../../domain/repositories/category_repository.dart';
import '../local/hive_boxes.dart';
import '../models/category_model.dart';

@Injectable(as: CategoryRepository)
class CategoryRepositoryImpl implements CategoryRepository {
  final Box<CategoryModel> _categoryBox;

  CategoryRepositoryImpl()
      : _categoryBox = Hive.box<CategoryModel>(HiveBoxes.categories);

  @override
  Future<List<CategoryEntity>> getAllCategories() async {
    try {
      return _categoryBox.values.map((m) => _toEntity(m)).toList();
    } catch (e, stack) {
      AppLogger.e('Failed to get categories', e, stack);
      throw DatabaseFailure('Failed to load categories', stackTrace: stack);
    }
  }

  @override
  Future<CategoryEntity?> getCategoryById(String id) async {
    try {
      final model = _categoryBox.get(id);
      return model != null ? _toEntity(model) : null;
    } catch (e, stack) {
      AppLogger.e('Failed to get category', e, stack);
      throw DatabaseFailure('Failed to load category', stackTrace: stack);
    }
  }

  @override
  Future<void> addCategory(CategoryEntity category) async {
    try {
      final model = _fromEntity(category);
      await _categoryBox.put(category.id, model);
    } catch (e, stack) {
      AppLogger.e('Failed to add category', e, stack);
      throw DatabaseFailure('Failed to save category', stackTrace: stack);
    }
  }

  @override
  Future<void> updateCategory(CategoryEntity category) async {
    try {
      final model = _fromEntity(category);
      await _categoryBox.put(category.id, model);
    } catch (e, stack) {
      AppLogger.e('Failed to update category', e, stack);
      throw DatabaseFailure('Failed to update category', stackTrace: stack);
    }
  }

  @override
  Future<void> deleteCategory(String id) async {
    try {
      await _categoryBox.delete(id);
    } catch (e, stack) {
      AppLogger.e('Failed to delete category', e, stack);
      throw DatabaseFailure('Failed to delete category', stackTrace: stack);
    }
  }

  @override
  Future<void> initializeDefaultCategories() async {
    try {
      if (_categoryBox.isNotEmpty) return;

      final defaults = CategoryConstants.getDefaultCategoriesList();
      for (final data in defaults) {
        final model = CategoryModel.fromDefault(data);
        await _categoryBox.put(model.id, model);
      }
      AppLogger.i('Default categories initialized');
    } catch (e, stack) {
      AppLogger.e('Failed to initialize categories', e, stack);
      throw DatabaseFailure('Failed to initialize categories',
          stackTrace: stack);
    }
  }

  CategoryEntity _toEntity(CategoryModel model) => CategoryEntity(
        id: model.id,
        name: model.name,
        nameAr: model.nameAr,
        icon: model.icon,
        color: model.colorValue,
        isDefault: model.isDefault,
        keywords: model.keywords,
      );

  CategoryModel _fromEntity(CategoryEntity entity) => CategoryModel(
        id: entity.id,
        name: entity.name,
        nameAr: entity.nameAr,
        icon: entity.icon,
        colorValue: entity.color,
        isDefault: entity.isDefault,
        keywords: entity.keywords,
        createdAt: DateTime.now(),
      );
}
