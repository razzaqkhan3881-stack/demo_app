import 'dart:ui';

class BillItem {
  String name;
  double price;
  int quantity;
  Color color;

  BillItem({
    required this.name,
    required this.price,
    required this.quantity,
    required this.color,
  });

  double get total => price * quantity;
}
  