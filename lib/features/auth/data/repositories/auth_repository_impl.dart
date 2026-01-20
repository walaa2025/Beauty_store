import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import '../../../../core/error/failures.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;

  AuthRepositoryImpl(this.remoteDataSource);

  @override
  Future<Either<Failure, UserEntity>> signUp(String email, String password, String fullName, String phone) async {
    final result = await remoteDataSource.signUp(email, password, fullName, phone);
    return result.fold(
      (failure) => Left(failure),
      (user) => Right(_toUserEntity(user)),
    );
  }

  @override
  Future<Either<Failure, UserEntity>> signIn(String email, String password) async {
    final result = await remoteDataSource.signIn(email, password);
    return result.fold(
      (failure) => Left(failure),
      (user) => Right(_toUserEntity(user)),
    );
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    return await remoteDataSource.signOut();
  }

  @override
  Stream<UserEntity?> get authStateChanges {
    return remoteDataSource.authStateChanges.map((user) => user != null ? _toUserEntity(user) : null);
  }

  @override
  UserEntity? get currentUser {
    final user = remoteDataSource.currentUser;
    return user != null ? _toUserEntity(user) : null;
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    return await remoteDataSource.resetPassword(email);
  }

  UserEntity _toUserEntity(firebase_auth.User user) {
    return UserEntity(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
    );
  }
}

