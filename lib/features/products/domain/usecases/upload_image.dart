import 'package:dartz/dartz.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/product_repository.dart';

class UploadImage implements UseCase<String, XFile> {
  final ProductRepository repository;

  UploadImage(this.repository);

  @override
  Future<Either<Failure, String>> call(XFile file) async {
    return await repository.uploadImage(file);
  }
}
