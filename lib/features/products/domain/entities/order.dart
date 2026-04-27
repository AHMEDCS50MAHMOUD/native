import 'package:equatable/equatable.dart';

import 'cart_item.dart';

enum OrderStatus { pending, confirmed, shipped, delivered, cancelled }

class Order extends Equatable {
  final String id;
  final String customerName;
  final String customerPhone;
  final List<CartItem> items;
  final double totalAmount;
  final OrderStatus status;
  final DateTime createdAt;
  final String? notes;

  const Order({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.items,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    this.notes,
  });

  @override
  List<Object?> get props => [id, status];
}
