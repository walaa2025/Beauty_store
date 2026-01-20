import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers.dart';
import '../../../../core/usecase/usecase.dart';
import '../../domain/entities/product_entity.dart';

part 'product_providers.g.dart';

@riverpod
class ProductList extends _$ProductList {
  @override
  FutureOr<List<ProductEntity>> build() async {
    final getProducts = ref.watch(getProductsProvider);
    final result = await getProducts(const NoParams());
    
    return result.fold(
      (failure) => throw failure, 
      (products) => products,
    );
  }

  Future<void> toggleFavorite(String id) async {
    final toggleFavorite = ref.read(toggleFavoriteProvider);
    final result = await toggleFavorite(id);
    
    result.fold(
      (failure) => null, // Handle error if needed
      (_) => ref.invalidateSelf(),
    );
  }

  Future<void> addProduct(ProductEntity product) async {
    final add = ref.read(addProductProvider);
    final result = await add(product);
    
    result.fold(
      (failure) => throw failure,
      (_) => ref.invalidateSelf(),
    );
  }

  Future<void> updateProduct(ProductEntity product) async {
    final update = ref.read(updateProductProvider);
    final result = await update(product);
    
    result.fold(
      (failure) => throw failure,
      (_) => ref.invalidateSelf(),
    );
  }

  Future<void> deleteProduct(String id) async {
    final delete = ref.read(deleteProductProvider);
    final result = await delete(id);
    
    result.fold(
      (failure) => throw failure,
      (_) => ref.invalidateSelf(),
    );
  }

  Future<String> uploadImage(XFile file) async {
    final upload = ref.read(uploadImageProvider);
    final result = await upload(file);
    
    return result.fold(
      (failure) => throw failure,
      (url) => url,
    );
  }
}
