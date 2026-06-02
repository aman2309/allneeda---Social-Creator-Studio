import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/item_category.dart';

/// Repository interface for item categories
abstract class ItemCategoryRepository {
  Future<Either<Failure, List<ItemCategory>>> getAllItemCategories({
    int page = 1,
    int limit = 10,
    bool? status,
    String? sortBy,
    String? sortOrder,
  });
}

