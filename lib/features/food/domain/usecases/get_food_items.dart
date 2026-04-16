import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/food_item.dart';
import '../repositories/food_repository.dart';

/// Use case for getting all food items
class GetFoodItems {
  const GetFoodItems(this.repository);

  final FoodRepository repository;

  Future<Either<Failure, List<FoodItem>>> call() async {
    return await repository.getFoodItems();
  }
}

