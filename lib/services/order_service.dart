
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';

class OrderService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<int> createOrder({
    required String customerName,
    required String phone,
    required String deliveryType,
    required String address,
    required String comment,
    required List<Product> products,
    required int Function(String id) quantityOf,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null) {
      throw Exception('Сначала войдите в аккаунт');
    }

    final selectedProducts = products
        .where((product) => quantityOf(product.id) > 0)
        .toList();

    if (selectedProducts.isEmpty) {
      throw Exception('Корзина пуста');
    }

    final total = selectedProducts.fold<double>(
      0,
      (sum, product) =>
          sum + product.price * quantityOf(product.id),
    );

    final items = selectedProducts.map((product) {
      final quantity = quantityOf(product.id);

      return {
        'product_id': product.id,
        'product_name': product.name,
        'unit_price': product.price,
        'quantity': quantity,
        'line_total': product.price * quantity,
      };
    }).toList();

    final result = await _client.rpc(
      'create_order',
      params: {
        'p_customer_name': customerName,
        'p_phone': phone,
        'p_delivery_type': deliveryType,
        'p_address': address,
        'p_comment': comment,
        'p_total': total,
        'p_items': items,
      },
    );

    if (result == null) {
      throw Exception('Не удалось получить номер заказа');
    }

    return int.parse(result.toString());
  }
}
