import 'dart:async';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:dartz/dartz.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers.dart';
import '../../domain/entities/user_entity.dart';

part 'auth_providers.g.dart';

@riverpod
class AuthController extends _$AuthController {
  @override
  FutureOr<UserEntity?> build() {
    final authRepo = ref.watch(authRepositoryProvider);
    return authRepo.currentUser;
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncValue.loading();
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.signIn(email, password);
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (user) => state = AsyncValue.data(user),
    );
  }

  Future<void> signUp(String email, String password, String fullName, String phone) async {
    state = const AsyncValue.loading();
    final authRepo = ref.read(authRepositoryProvider);
    final result = await authRepo.signUp(email, password, fullName, phone);
    result.fold(
      (failure) => state = AsyncValue.error(failure.message, StackTrace.current),
      (user) => state = AsyncValue.data(user),
    );
  }

  Future<void> signOut() async {
    final authRepo = ref.read(authRepositoryProvider);
    await authRepo.signOut();
    state = const AsyncValue.data(null);
  }

  Future<Either<Failure, void>> resetPassword(String email) async {
    final authRepo = ref.read(authRepositoryProvider);
    return authRepo.resetPassword(email);
  }
}

@riverpod
Stream<UserEntity?> authStateChanges(AuthStateChangesRef ref) {
  final authRepo = ref.watch(authRepositoryProvider);
  return authRepo.authStateChanges;
}

