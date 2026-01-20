// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cart_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$cartControllerHash() => r'81e55ea81402bb89eab0dc024cf7e4e9dffe9734';

/// See also [CartController].
@ProviderFor(CartController)
final cartControllerProvider =
    AutoDisposeStreamNotifierProvider<
      CartController,
      List<CartItemEntity>
    >.internal(
      CartController.new,
      name: r'cartControllerProvider',
      debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
          ? null
          : _$cartControllerHash,
      dependencies: null,
      allTransitiveDependencies: null,
    );

typedef _$CartController = AutoDisposeStreamNotifier<List<CartItemEntity>>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
