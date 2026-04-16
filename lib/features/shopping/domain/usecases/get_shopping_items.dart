import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/shopping_item.dart';
import '../repositories/shopping_repository.dart';

/// Use case for getting all shopping items
class GetShoppingItems {
  const GetShoppingItems(this.repository);

  final ShoppingRepository repository;

  Future<Either<Failure, List<ShoppingItem>>> call() async {
    return await repository.getShoppingItems();
  }
}

