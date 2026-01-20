import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/product_entity.dart';
import '../../domain/repositories/product_repository.dart';
import '../datasources/product_remote_data_source.dart';
import '../datasources/storage_remote_data_source.dart';
import '../models/product_model.dart';
// ... existing code ...

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource remoteDataSource;
  final StorageRemoteDataSource storageDataSource;

  ProductRepositoryImpl({
    required this.remoteDataSource,
    required this.storageDataSource,
  });

  @override
  Future<Either<Failure, List<ProductEntity>>> getProducts() async {
    try {
      final result = await remoteDataSource.getProducts();
      
      return result.fold(
        (failure) => Left(failure),
        (products) async {
          if (products.isEmpty) {
            await seedProducts();
            return await remoteDataSource.getProducts();
          }
          return Right(products);
        },
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, ProductEntity>> getProductById(String id) async {
    try {
      return await remoteDataSource.getProductById(id);
    } catch (e) {
       return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> toggleFavorite(String id) async {
    try {
      final productResult = await remoteDataSource.getProductById(id);
      return await productResult.fold(
        (failure) => Left(failure),
        (product) async {
          return await remoteDataSource.toggleFavorite(id, product.isFavorite);
        },
      );
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> seedProducts() async {
     try {
      final List<Map<String, dynamic>> mockProducts = [
        {
          'name': 'Radiant Glow Serum',
          'description': 'A hydrating serum for a natural glow.',
          'price': 29.99,
          'imageUrl': 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&q=80&w=300',
          'category': 'Skincare',
          'isFavorite': false,
        },
        {
          'name': 'Velvet Matte Lipstick',
          'description': 'Long-lasting matte lipstick in classic red.',
          'price': 19.50,
          'imageUrl': 'https://images.unsplash.com/photo-1586495777744-4413f21062dc?auto=format&fit=crop&q=80&w=300',
          'category': 'Makeup',
          'isFavorite': true,
        },
        {
          'name': 'Rose Gold Eye Palette',
          'description': 'Shimmering shades for day and night.',
          'price': 45.00,
          'imageUrl': 'https://images.unsplash.com/photo-1512496015851-a90fb38ba796?auto=format&fit=crop&q=80&w=300',
          'category': 'Makeup',
          'isFavorite': false,
        },
        {
          'name': 'Hydrating Face Mist',
          'description': 'Refresh your skin anytime, anywhere.',
          'price': 15.00,
          'imageUrl': 'https://images.unsplash.com/photo-1608248597279-f99d160bfbc8?auto=format&fit=crop&q=80&w=300',
          'category': 'Skincare',
          'isFavorite': false,
        },
        {
          'name': 'Silk Night Cream',
          'description': 'Repair your skin while you sleep.',
          'price': 35.00,
          'imageUrl': 'https://images.unsplash.com/photo-1616683693504-3ea7e9ad6fec?auto=format&fit=crop&q=80&w=300',
          'category': 'Skincare',
          'isFavorite': false,
        },
      ];
      
      await remoteDataSource.saveProducts(mockProducts);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> addProduct(ProductEntity product) async {
    try {
      final productModel = ProductModel(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        category: product.category,
        isFavorite: product.isFavorite,
      );
      return await remoteDataSource.addProduct(productModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateProduct(ProductEntity product) async {
    try {
      final productModel = ProductModel(
        id: product.id,
        name: product.name,
        description: product.description,
        price: product.price,
        imageUrl: product.imageUrl,
        category: product.category,
        isFavorite: product.isFavorite,
      );
      return await remoteDataSource.updateProduct(productModel);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(String id) async {
    try {
      return await remoteDataSource.deleteProduct(id);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, String>> uploadImage(XFile file) async {
    try {
      return await storageDataSource.uploadImage(file, 'products');
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
