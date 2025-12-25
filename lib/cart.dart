import 'models/cart_item.dart';

class Cart {
  static final List<CartItem> items = [];

  static void add(CartItem item) {
    items.add(item);
  }

  static void remove(CartItem item) {
    items.remove(item);
  }

  static void clear() {
    items.clear();
  }

  static double getTotalPrice() {
    return items.fold(0, (sum, item) => sum + item.price);
  }
}
