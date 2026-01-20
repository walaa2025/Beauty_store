import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/providers.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../../../core/usecase/usecase.dart';

part 'cart_providers.g.dart';

@riverpod
class CartController extends _$CartController {
  @override
  Stream<List<CartItemEntity>> build() {
    final getCart = ref.watch(getCartProvider);
    return getCart.callStream();
  }

  Future<void> addItem(CartItemEntity item) async {
    final addToCart = ref.read(addToCartProvider);
    await addToCart(item);
  }

  Future<void> removeItem(String id) async {
    final removeFromCart = ref.read(removeFromCartProvider);
    await removeFromCart(id);
  }

  Future<void> clear() async {
    final clearCart = ref.read(clearCartProvider);
    await clearCart(NoParams());
  }

  double get totalAmount {
    final cartItems = state.valueOrNull ?? [];
    return cartItems.fold(0, (sum, item) => sum + item.totalPrice);
  }
}
