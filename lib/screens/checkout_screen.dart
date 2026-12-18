
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/cart_provider.dart';
import '../services/order_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _commentController = TextEditingController();

  final _orderService = OrderService();

  String _deliveryType = 'delivery';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  void _loadUserData() {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) return;

    final metadata = user.userMetadata ?? {};

    final name = metadata['full_name'] ??
        metadata['name'] ??
        '';

    final savedPhone = metadata['phone']?.toString() ?? '';

    final digits = savedPhone.replaceAll(RegExp(r'\D'), '');

    // Убираем первую 7 из сохранённого номера +7XXXXXXXXXX.
    final localNumber = digits.length == 11 && digits.startsWith('7')
        ? digits.substring(1)
        : digits;

    _nameController.text = name.toString();
    _phoneController.text = localNumber.length <= 10
        ? localNumber
        : localNumber.substring(localNumber.length - 10);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    if (!_formKey.currentState!.validate()) return;

    final cart = context.read<CartProvider>();

    if (cart.products.isEmpty) return;

    setState(() => _isLoading = true);

    try {
      final digits =
          _phoneController.text.replaceAll(RegExp(r'\D'), '');

      await _orderService.createOrder(
        customerName: _nameController.text.trim(),
        phone: '+7$digits',
        deliveryType: _deliveryType,
        address: _deliveryType == 'delivery'
            ? _addressController.text.trim()
            : '',
        comment: _commentController.text.trim(),
        products: cart.products,
        quantityOf: cart.quantityOf,
      );

      cart.clearCart();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Заказ успешно оформлен!'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Не удалось оформить заказ: $error'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Оформление заказа'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Контактные данные',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _nameController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Ваше имя',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) =>
                    value == null || value.trim().isEmpty
                        ? 'Введите имя'
                        : null,
              ),

              const SizedBox(height: 14),

              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
                decoration: const InputDecoration(
                  labelText: 'Номер телефона',
                  prefixText: '+7 ',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone_outlined),
                  counterText: '',
                ),
                validator: (value) {
                  final digits =
                      (value ?? '').replaceAll(RegExp(r'\D'), '');

                  if (digits.length != 10) {
                    return 'Введите 10 цифр номера';
                  }

                  return null;
                },
              ),

              const SizedBox(height: 24),

              const Text(
                'Способ получения',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                initialValue: _deliveryType,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Способ получения',
                ),
                items: const [
                  DropdownMenuItem(
                    value: 'delivery',
                    child: Text('Доставка'),
                  ),
                  DropdownMenuItem(
                    value: 'pickup',
                    child: Text('Самовывоз'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _deliveryType = value);
                  }
                },
              ),

              if (_deliveryType == 'delivery') ...[
                const SizedBox(height: 14),
                TextFormField(
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Адрес доставки',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.location_on_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Введите адрес доставки';
                    }
                    return null;
                  },
                ),
              ],

              const SizedBox(height: 14),

              TextFormField(
                controller: _commentController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Комментарий к заказу',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),

              const SizedBox(height: 28),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Ваш заказ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text('Количество товаров: ${cart.totalItems}'),
                      const SizedBox(height: 8),
                      Text(
                        'Итого: ${cart.totalPrice.toStringAsFixed(0)} ₸',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading || cart.products.isEmpty
                      ? null
                      : _submitOrder,
                  child: _isLoading
                      ? const CircularProgressIndicator()
                      : const Text(
                          'Подтвердить заказ',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
