// lib/models/cart_item.dart

class CartItem {
  final String pkg_id;
  final String package; // e.g., "Quran Package A", "Hadith Course"
  double qty;
  final double value; // Value per unit
  final String currency; // e.g., "USD", "AED"

  CartItem({
    required this.pkg_id,
    required this.package,
    required this.qty,
    required this.value,
    required this.currency,
  });

  // Helper to calculate total value for this item
  double get totalValue => qty * value;
}
