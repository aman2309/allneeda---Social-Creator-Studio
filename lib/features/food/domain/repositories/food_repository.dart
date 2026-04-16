import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/food_item.dart';

/// Repository interface for food
abstract class FoodRepository {
  Future<Either<Failure, List<FoodItem>>> getFoodItems();
  Future<Either<Failure, FoodItem>> getFoodItemById(String id);
  Future<Either<Failure, List<FoodItem>>> getFoodItemsByCategory(String category);
}

