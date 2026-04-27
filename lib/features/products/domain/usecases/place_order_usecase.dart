// ============================================================
// lib/features/orders/domain/usecases/place_order_usecase.dart
// ============================================================
import 'package:nativ/features/products/domain/entities/cart_item.dart';

import '../../../../core/constants/whatsapp_config.dart';
import '../../../../core/services/whatsapp_service.dart';


class PlaceOrderUseCase {
  final IWhatsAppService _whatsAppService;
  const PlaceOrderUseCase(this._whatsAppService);

  Future<bool> call({
    required String customerName,
    required List<CartItem> cartItems,
    required double total,
    String? notes,
  }) {
    final message = WhatsAppConfig.buildOrderMessage(
      customerName: customerName,
      items: cartItems
          .map((e) => {
        'name': e.product.name,
        'qty': e.quantity,
        'price': e.totalPrice.toStringAsFixed(2),
      })
          .toList(),
      total: total,
      notes: notes,
    );
    return _whatsAppService.sendOrderMessage(message);
  }
}