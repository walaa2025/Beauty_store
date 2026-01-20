import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:beauty_app/core/error/failures.dart';
import 'package:beauty_app/features/cart/domain/entities/cart_item_entity.dart';
import 'package:beauty_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:beauty_app/features/cart/data/datasources/cart_remote_data_source.dart';

class CartRepositoryImpl implements CartRepository {
  final CartRemoteDataSource remoteDataSource;
  final FirebaseAuth _firebaseAuth;

  CartRepositoryImpl(this.remoteDataSource, this._firebaseAuth);

  String? get _currentUserId => _firebaseAuth.currentUser?.uid;

  @override
  Stream<List<CartItemEntity>> watchCart() {
    final userId = _currentUserId;
    if (userId == null) return Stream.value([]);
    return remoteDataSource.watchCart(userId);
  }

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems() async {
    final userId = _currentUserId;
    if (userId == null) return Left(ServerFailure('User not authenticated'));
    return await remoteDataSource.getCartItems(userId);
  }

  @override
  Future<Either<Failure, void>> addToCart(CartItemEntity item) async {
    final userId = _currentUserId;
    if (userId == null) return Left(ServerFailure('User not authenticated'));
    return await remoteDataSource.addToCart(userId, item);
  }

  @override
  Future<Either<Failure, void>> removeFromCart(String id) async {
    final userId = _currentUserId;
    if (userId == null) return Left(ServerFailure('User not authenticated'));
    return await remoteDataSource.removeFromCart(userId, id);
  }

  @override
  Future<Either<Failure, void>> clearCart() async {
    final userId = _currentUserId;
    if (userId == null) return Left(ServerFailure('User not authenticated'));
    return await remoteDataSource.clearCart(userId);
  }
}
