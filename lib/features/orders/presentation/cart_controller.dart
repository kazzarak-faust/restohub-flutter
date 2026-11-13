import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../domain/menu_model.dart';

class CartItem {
  final MenuModel menu;
  int quantity;
  String? notes;

  CartItem({
    required this.menu,
    this.quantity = 1,
    this.notes,
  });

  double get totalPrice => menu.price * quantity;
}

final cartProvider = StateNotifierProvider<CartNotifier, List<CartItem>>((ref) {
  return CartNotifier();
});

class CartNotifier extends StateNotifier<List<CartItem>> {
  CartNotifier() : super([]);

  void addItem(MenuModel menu, {String? notes}) {
    final index = state.indexWhere((item) => item.menu.id == menu.id);
    if (index >= 0) {
      final updatedList = List<CartItem>.from(state);
      updatedList[index].quantity += 1;
      if (notes != null) updatedList[index].notes = notes;
      state = updatedList;
    } else {
      state = [...state, CartItem(menu: menu, notes: notes)];
    }
  }

  void removeItem(String menuId) {
    final index = state.indexWhere((item) => item.menu.id == menuId);
    if (index >= 0) {
      final updatedList = List<CartItem>.from(state);
      if (updatedList[index].quantity > 1) {
        updatedList[index].quantity -= 1;
        state = updatedList;
      } else {
        state = state.where((item) => item.menu.id != menuId).toList();
      }
    }
  }

  void clearCart() {
    state = [];
  }

  double get grandTotal => state.fold(0, (sum, item) => sum + item.totalPrice);
  int get totalItems => state.fold(0, (sum, item) => sum + item.quantity);
}