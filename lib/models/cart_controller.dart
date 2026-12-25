import 'package:flutter/foundation.dart';
import 'menu_item.dart';

class CartLine {
  final MenuItem item;
  final SizeOption size;
  int qty;

  CartLine(this.item, this.size, this.qty);

  String get key => '${item.id}|${size.label}';
  double get total => size.price * qty;
}

/// Global cart. Listen to it with ListenableBuilder.
class CartController extends ChangeNotifier {
  CartController._();
  static final CartController instance = CartController._();

  static const double deliveryFee = 20;

  final List<CartLine> _lines = [];

  List<CartLine> get lines => List.unmodifiable(_lines);
  int get count => _lines.fold(0, (sum, l) => sum + l.qty);
  double get subtotal => _lines.fold(0.0, (sum, l) => sum + l.total);
  double get total => _lines.isEmpty ? 0 : subtotal + deliveryFee;

  void add(MenuItem item, SizeOption size, int qty) {
    final key = '${item.id}|${size.label}';
    final index = _lines.indexWhere((l) => l.key == key);
    if (index >= 0) {
      _lines[index].qty += qty;
    } else {
      _lines.add(CartLine(item, size, qty));
    }
    notifyListeners();
  }

  void increment(CartLine line) {
    line.qty++;
    notifyListeners();
  }

  void decrement(CartLine line) {
    line.qty--;
    if (line.qty <= 0) _lines.remove(line);
    notifyListeners();
  }

  void remove(CartLine line) {
    _lines.remove(line);
    notifyListeners();
  }

  void clear() {
    _lines.clear();
    notifyListeners();
  }
}
