import 'package:material_ui/material_ui.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key, required this.state});

  final ShopState state;

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String _payment = 'Cash on Delivery';
  bool _busy = false;

  Future<void> _placeOrder() async {
    if (_busy || widget.state.cartProducts.isEmpty) return;
    setState(() => _busy = true);
    try {
      final order = await widget.state.checkout(_payment);
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => OrderSuccessScreen(
            state: widget.state,
            order: order,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not place order: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: AnimatedBuilder(
        animation: widget.state,
        builder: (context, _) {
          final products = widget.state.cartProducts;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
            children: [
              const Text(
                'Delivery Address',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.softPink,
                    child: Icon(
                      Icons.location_on_outlined,
                      color: AppColors.primaryDark,
                    ),
                  ),
                  title: Text(
                    widget.state.profile.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${widget.state.profile.activeAddress}\n${widget.state.profile.phone}',
                  ),
                  isThreeLine: true,
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Order Summary',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      ...products.map((p) {
                        final qty = widget.state.cart[p.id] ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '₹${p.price.toStringAsFixed(0)} × $qty',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${(p.price * qty).toStringAsFixed(2)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Divider(height: 20, color: AppColors.border),
                      _PriceRow(
                        label: 'Subtotal',
                        value: '₹${widget.state.subtotal.toStringAsFixed(2)}',
                      ),
                      const SizedBox(height: 6),
                      _PriceRow(
                        label: 'Delivery Charges',
                        value: widget.state.deliveryCharge == 0
                            ? 'FREE'
                            : '₹${widget.state.deliveryCharge.toStringAsFixed(2)}',
                        valueColor: widget.state.deliveryCharge == 0
                            ? AppColors.success
                            : null,
                      ),
                      const Divider(height: 20, color: AppColors.border),
                      _PriceRow(
                        label: 'Total Payable',
                        value: '₹${widget.state.total.toStringAsFixed(2)}',
                        bold: true,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              const Text(
                'Payment Method',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: RadioGroup<String>(
                  groupValue: _payment,
                  onChanged: (value) {
                    if (value != null) setState(() => _payment = value);
                  },
                  child: const Column(
                    children: [
                      RadioListTile<String>(
                        value: 'Cash on Delivery',
                        title: Text(
                          'Cash on Delivery',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('Pay conveniently at your doorstep'),
                        secondary: Icon(
                          Icons.payments_outlined,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Divider(height: 1, color: AppColors.border),
                      RadioListTile<String>(
                        value: 'UPI Payment (Demo)',
                        title: Text(
                          'UPI Payment (Demo)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        subtitle: Text('Demo only – no real payment processing'),
                        secondary: Icon(
                          Icons.qr_code_2_outlined,
                          color: AppColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _busy || products.isEmpty ? null : _placeOrder,
                  child: Text(
                    _busy
                        ? 'Confirming Order...'
                        : 'Confirm Order • ₹${widget.state.total.toStringAsFixed(2)}',
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.bold = false,
    this.valueColor,
  });

  final String label;
  final String value;
  final bool bold;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: bold ? 16 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
            color: bold ? AppColors.textPrimary : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: bold ? 18 : 14,
            fontWeight: bold ? FontWeight.w800 : FontWeight.w700,
            color: valueColor ??
                (bold ? AppColors.primaryDark : AppColors.textPrimary),
          ),
        ),
      ],
    );
  }
}
