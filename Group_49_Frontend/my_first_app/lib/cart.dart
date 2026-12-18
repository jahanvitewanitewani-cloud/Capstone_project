import 'products_screen.dart';
import 'api_config.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, required this.quantity});
}

class Cart {
  static List<CartItem> items = [];

  static void add(Product product, int quantity) {
    final index = items.indexWhere((i) => i.product.id == product.id);
    if (index != -1) {
      items[index].quantity += quantity;
    } else {
      items.add(CartItem(product: product, quantity: quantity));
    }
  }

  static void removeAt(int index) => items.removeAt(index);

  static double getTotal() => items.fold(
      0.0, (sum, item) => sum + (item.product.price * item.quantity));

  static void clear() => items.clear();
}