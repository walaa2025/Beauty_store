import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/cart_item_entity.dart';

abstract class CartRemoteDataSource {
  Stream<List<CartItemEntity>> watchCart(String userId);
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(String userId);
  Future<Either<Failure, void>> addToCart(String userId, CartItemEntity item);
  Future<Either<Failure, void>> removeFromCart(String userId, String itemId);
  Future<Either<Failure, void>> clearCart(String userId);
  Future<Either<Failure, void>> updateQuantity(String userId, String itemId, int quantity);
}

class CartRemoteDataSourceImpl implements CartRemoteDataSource {
  final FirebaseFirestore _firestore;

  CartRemoteDataSourceImpl(this._firestore);

  CollectionReference _cartCollection(String userId) {
    // Stick to a common structure: users/{userId}/cart
    return _firestore.collection('users').doc(userId).collection('cart');
  }

  @override
  Stream<List<CartItemEntity>> watchCart(String userId) {
    return _cartCollection(userId).snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return CartItemEntity(
          id: doc.id,
          productId: data['productId'] ?? '',
          name: data['name'] ?? '',
          price: (data['price'] ?? 0.0).toDouble(),
          imageUrl: data['imageUrl'] ?? '',
          quantity: data['quantity'] ?? 1,
        );
      }).toList();
    });
  }

  @override
  Future<Either<Failure, List<CartItemEntity>>> getCartItems(String userId) async {
    try {
      final snapshot = await _cartCollection(userId).get();
      final items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return CartItemEntity(
          id: doc.id,
          productId: data['productId'] ?? '',
          name: data['name'] ?? '',
          price: (data['price'] ?? 0.0).toDouble(),
          imageUrl: data['imageUrl'] ?? '',
          quantity: data['quantity'] ?? 1,
        );
      }).toList();
      return Right(items);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addToCart(String userId, CartItemEntity item) async {
    try {
      // Check if product already exists in cart for this user
      final existingQuery = await _cartCollection(userId)
          .where('productId', isEqualTo: item.productId)
          .limit(1)
          .get();

      if (existingQuery.docs.isNotEmpty) {
        final docId = existingQuery.docs.first.id;
        final data = existingQuery.docs.first.data() as Map<String, dynamic>;
        final currentQuantity = data['quantity'] ?? 1;
        await _cartCollection(userId).doc(docId).update({
          'quantity': currentQuantity + item.quantity,
        });
      } else {
        await _cartCollection(userId).add({
          'productId': item.productId,
          'name': item.name,
          'price': item.price,
          'imageUrl': item.imageUrl,
          'quantity': item.quantity,
        });
      }
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> removeFromCart(String userId, String itemId) async {
    try {
      await _cartCollection(userId).doc(itemId).delete();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> clearCart(String userId) async {
    try {
      final snapshot = await _cartCollection(userId).get();
      final batch = _firestore.batch();
      for (var doc in snapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateQuantity(String userId, String itemId, int quantity) async {
    try {
      await _cartCollection(userId).doc(itemId).update({'quantity': quantity});
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}

