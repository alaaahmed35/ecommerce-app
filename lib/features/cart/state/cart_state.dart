class CartState {
  final List<Map<String, dynamic>> items;
  final double totalPrice;

  const CartState({
    required this.items,
    required this.totalPrice,
  });

  factory CartState.initial() => const CartState(items: [], totalPrice: 0);

  CartState copyWith({
    List<Map<String, dynamic>>? items,
    double? totalPrice,
  }) {
    return CartState(
      items: items ?? this.items,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }
}