import 'menu_model.dart';

class CartItemModel {
  final MenuModel menu;
  final int quantity;
  final String? note;

  CartItemModel({
    required this.menu,
    required this.quantity,
    this.note,
  });

  double get totalPrice => menu.price * quantity;

  CartItemModel copyWith({
    MenuModel? menu,
    int? quantity,
    String? note,
  }) {
    return CartItemModel(
      menu: menu ?? this.menu,
      quantity: quantity ?? this.quantity,
      note: note ?? this.note,
    );
  }
}