import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/cart_controller.dart';
import '../services/session.dart';
import '../utils/format.dart';
import '../utils/transitions.dart';
import '../widgets/auth_button.dart';
import '../widgets/custom_text_field.dart';
import '../widgets/fade_slide.dart';
import 'order_success_page.dart';

const Color _primary = AppColors.primary;

class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneController =
      TextEditingController(text: Session.phone);
  final _addressController = TextEditingController();
  final _notesController = TextEditingController();
  int _payment = 0;
  bool _loading = false;

  static const _paymentMethods = [
    ('Cash on delivery', Icons.payments_outlined),
    ('Card on delivery', Icons.credit_card),
  ];

  @override
  void dispose() {
    _phoneController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    final cart = CartController.instance;
    final total = cart.total;

    // TODO: send the order (cart.lines, address, phone, payment) to your backend here.
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final orderNumber = 1000 + Random().nextInt(9000);
    cart.clear();
    Navigator.of(context).pushAndRemoveUntil(
      slideRoute(OrderSuccessPage(orderNumber: orderNumber, total: total)),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartController.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const FadeSlide(
                child: Text(
                  'Delivery details',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(
                delay: const Duration(milliseconds: 100),
                child: CustomTextField(
                  controller: _addressController,
                  label: 'Delivery address',
                  icon: Icons.location_on_outlined,
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter your full address'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(
                delay: const Duration(milliseconds: 180),
                child: CustomTextField(
                  controller: _phoneController,
                  label: 'Phone number',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'Enter a valid phone number'
                      : null,
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(
                delay: const Duration(milliseconds: 260),
                child: CustomTextField(
                  controller: _notesController,
                  label: 'Notes (optional)',
                  icon: Icons.edit_note,
                ),
              ),
              const SizedBox(height: 24),
              const FadeSlide(
                delay: Duration(milliseconds: 340),
                child: Text(
                  'Payment method',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 12),
              FadeSlide(
                delay: const Duration(milliseconds: 420),
                child: Column(
                  children: List.generate(_paymentMethods.length, (i) {
                    final selected = i == _payment;
                    final method = _paymentMethods[i];
                    return GestureDetector(
                      onTap: () => setState(() => _payment = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: selected ? _primary : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(method.$2, color: selected ? _primary : Colors.grey),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                method.$1,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                              ),
                            ),
                            AnimatedOpacity(
                              duration: const Duration(milliseconds: 200),
                              opacity: selected ? 1 : 0,
                              child: const Icon(Icons.check_circle, color: _primary),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlide(
                delay: const Duration(milliseconds: 500),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Order summary',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      for (final l in cart.lines)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text('${l.qty}x ${l.item.name} (${l.size.label})'),
                              ),
                              Text(egp(l.total)),
                            ],
                          ),
                        ),
                      const Divider(height: 22),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Delivery fee'),
                          Text(egp(CartController.deliveryFee)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Total',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            egp(cart.total),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: _primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              FadeSlide(
                delay: const Duration(milliseconds: 580),
                child: AuthButton(
                  text: 'Place Order',
                  isLoading: _loading,
                  onPressed: _placeOrder,
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
