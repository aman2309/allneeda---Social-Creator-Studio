import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/cart_item.dart';
import '../../domain/repositories/cart_repository.dart';
import '../datasources/cart_remote_data_source.dart';
import '../models/cart_item_model.dart';

/// Cart repository implementation
class CartRepositoryImpl implements CartRepository {
  CartRepositoryImpl(
    this._remoteDataSource,
    this._networkInfo,
  );

  final CartRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<Either<Failure, List<Cart>>> getCartItems({
    int page = 1,
    int limit = 10,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final cartResponse = await _remoteDataSource.getCartItems(
          page: page,
          limit: limit,
        );
        return Right(cartResponse.data);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Cart>> addToCart({
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final cartItems = products
            .map((item) => CartItemModel(
                  itemId: item.itemId,
                  size: item.size,
                  quantity: item.quantity,
                  price: item.price,
                  discountPrice: item.discountPrice,
                  isGroceryItem: item.isGroceryItem,
                ))
            .toList();

        final cart = await _remoteDataSource.addToCart(
          products: cartItems,
          serviceId: serviceId,
          status: status,
          orderType: orderType,
          cartType: cartType,
        );
        return Right(cart);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, Cart>> updateCart({
    required int cartId,
    required List<CartItem> products,
    required String serviceId,
    bool status = true,
    String? orderType,
    String? cartType,
    int? applyDiscountId,
  }) async {
    if (await _networkInfo.isConnected) {
      try {
        final cartItems = products
            .map((item) => CartItemModel(
                  itemId: item.itemId,
                  size: item.size,
                  quantity: item.quantity,
                  price: item.price,
                  discountPrice: item.discountPrice,
                  isGroceryItem: item.isGroceryItem,
                ))
            .toList();

        final cart = await _remoteDataSource.updateCart(
          cartId: cartId,
          products: cartItems,
          serviceId: serviceId,
          status: status,
          orderType: orderType,
          cartType: cartType,
          applyDiscountId: applyDiscountId,
        );
        return Right(cart);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCart(int cartId) async {
    if (await _networkInfo.isConnected) {
      try {
        await _remoteDataSource.deleteCart(cartId);
        return const Right(null);
      } on NotFoundException catch (e) {
        return Left(ServerFailure(message: e.message, statusCode: 404));
      } on ServerException catch (e) {
        return Left(ServerFailure(
          message: e.message,
          statusCode: e.statusCode,
        ));
      } on NetworkException catch (e) {
        return Left(NetworkFailure(message: e.message));
      } catch (e) {
        return Left(UnknownFailure(message: e.toString()));
      }
    } else {
      return Left(NetworkFailure(message: 'No internet connection'));
    }
  }
}

