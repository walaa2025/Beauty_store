import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:beauty_app/features/products/data/datasources/product_remote_data_source.dart';
import 'package:beauty_app/features/products/data/repositories/product_repository_impl.dart';
import 'package:beauty_app/features/products/domain/repositories/product_repository.dart';
import 'package:beauty_app/features/products/domain/usecases/get_products.dart';
import 'package:beauty_app/features/products/domain/usecases/toggle_favorite.dart';
import 'package:beauty_app/features/products/domain/usecases/add_product.dart';
import 'package:beauty_app/features/products/domain/usecases/update_product.dart';
import 'package:beauty_app/features/products/domain/usecases/delete_product.dart';
import 'package:beauty_app/features/products/domain/usecases/upload_image.dart';
import 'package:beauty_app/features/products/data/datasources/storage_remote_data_source.dart';

import 'package:beauty_app/features/cart/data/datasources/cart_remote_data_source.dart';
import 'package:beauty_app/features/cart/data/repositories/cart_repository_impl.dart';
import 'package:beauty_app/features/cart/domain/repositories/cart_repository.dart';
import 'package:beauty_app/features/cart/domain/usecases/add_to_cart.dart';
import 'package:beauty_app/features/cart/domain/usecases/get_cart.dart';
import 'package:beauty_app/features/cart/domain/usecases/remove_from_cart.dart';
import 'package:beauty_app/features/cart/domain/usecases/clear_cart.dart';

import 'package:beauty_app/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:beauty_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:beauty_app/features/auth/domain/repositories/auth_repository.dart';

part 'providers.g.dart';

// Firebase Providers
@Riverpod(keepAlive: true)
FirebaseAuth firebaseAuth(FirebaseAuthRef ref) {
  return FirebaseAuth.instance;
}

@Riverpod(keepAlive: true)
FirebaseFirestore firebaseFirestore(FirebaseFirestoreRef ref) {
  return FirebaseFirestore.instance;
}

@Riverpod(keepAlive: true)
FirebaseStorage firebaseStorage(FirebaseStorageRef ref) {
  return FirebaseStorage.instance;
}

// Data Sources
@riverpod
ProductRemoteDataSource productRemoteDataSource(ProductRemoteDataSourceRef ref) {
  return ProductRemoteDataSourceImpl(ref.watch(firebaseFirestoreProvider));
}

@riverpod
StorageRemoteDataSource storageRemoteDataSource(StorageRemoteDataSourceRef ref) {
  return StorageRemoteDataSourceImpl();
}

@riverpod
CartRemoteDataSource cartRemoteDataSource(CartRemoteDataSourceRef ref) {
  return CartRemoteDataSourceImpl(
    ref.watch(firebaseFirestoreProvider),
  );
}

@riverpod
AuthRemoteDataSource authRemoteDataSource(AuthRemoteDataSourceRef ref) {
  return AuthRemoteDataSourceImpl(
    ref.watch(firebaseAuthProvider),
    ref.watch(firebaseFirestoreProvider),
  );
}

// Repositories
@riverpod
ProductRepository productRepository(ProductRepositoryRef ref) {
  return ProductRepositoryImpl(
    remoteDataSource: ref.watch(productRemoteDataSourceProvider),
    storageDataSource: ref.watch(storageRemoteDataSourceProvider),
  );
}

@riverpod
CartRepository cartRepository(CartRepositoryRef ref) {
  return CartRepositoryImpl(
    ref.watch(cartRemoteDataSourceProvider),
    ref.watch(firebaseAuthProvider),
  );
}

@riverpod
AuthRepository authRepository(AuthRepositoryRef ref) {
  return AuthRepositoryImpl(ref.watch(authRemoteDataSourceProvider));
}

// UseCases - Products
@riverpod
GetProducts getProducts(GetProductsRef ref) {
  return GetProducts(ref.watch(productRepositoryProvider));
}

@riverpod
ToggleFavorite toggleFavorite(ToggleFavoriteRef ref) {
  return ToggleFavorite(ref.watch(productRepositoryProvider));
}

@riverpod
AddProduct addProduct(AddProductRef ref) {
  return AddProduct(ref.watch(productRepositoryProvider));
}

@riverpod
UpdateProduct updateProduct(UpdateProductRef ref) {
  return UpdateProduct(ref.watch(productRepositoryProvider));
}

@riverpod
DeleteProduct deleteProduct(DeleteProductRef ref) {
  return DeleteProduct(ref.watch(productRepositoryProvider));
}

@riverpod
UploadImage uploadImage(UploadImageRef ref) {
  return UploadImage(ref.watch(productRepositoryProvider));
}

// UseCases - Cart
@riverpod
GetCart getCart(GetCartRef ref) {
  return GetCart(ref.watch(cartRepositoryProvider));
}

@riverpod
AddToCart addToCart(AddToCartRef ref) {
  return AddToCart(ref.watch(cartRepositoryProvider));
}

@riverpod
RemoveFromCart removeFromCart(RemoveFromCartRef ref) {
  return RemoveFromCart(ref.watch(cartRepositoryProvider));
}

@riverpod
ClearCart clearCart(ClearCartRef ref) {
  return ClearCart(ref.watch(cartRepositoryProvider));
}
