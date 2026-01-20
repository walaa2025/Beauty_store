import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../repositories/product_repository.dart';

class ToggleFavorite {
  final ProductRepository repository;

  ToggleFavorite(this.repository);

  Future<Either<Failure, void>> call(String id) async {
    return await repository.toggleFavorite(id);
  }
}
