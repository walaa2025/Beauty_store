import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../entities/user_entity.dart';

abstract class AuthRepository {
  Future<Either<Failure, UserEntity>> signUp(String email, String password, String fullName, String phone);
  Future<Either<Failure, UserEntity>> signIn(String email, String password);
  Future<Either<Failure, void>> signOut();
  Stream<UserEntity?> get authStateChanges;
  UserEntity? get currentUser;
  Future<Either<Failure, void>> resetPassword(String email);
}

