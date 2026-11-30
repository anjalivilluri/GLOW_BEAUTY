import 'package:material_ui/material_ui.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_image.dart';
import '../widgets/total_panel.dart';
import 'checkout_screen.dart';
import 'product_details_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({
    super.key,
    required this.state,
    this.onContinueShopping,
  });

  final ShopState state;
  final VoidCallback? onContinueShopping;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shopping Bag')),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          if (state.cartProducts.isEmpty) {
            return EmptyView(
              icon: Icons.shopping_bag_outlined,
              text: 'Your beauty bag is empty',
              subtitle:
                  'Explore our curated skincare, makeup & fragrances to fill your bag.',
              actionLabel: 'Continue Shopping',
              onAction: onContinueShopping ??
                  () {
                    if (Navigator.canPop(context)) Navigator.pop(context);
                  },
            );
          }

          return Column(
            children: [
              if (state.subtotal < 999)
                Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.softPink,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Add ₹${(999 - state.subtotal).toStringAsFixed(0)} more for FREE delivery ✨',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryDark,
                    ),
                  ),
                ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                  itemCount: state.cartProducts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final p = state.cartProducts[i];
                    final qty = state.cart[p.id] ?? 0;
                    return Card(
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            InkWell(
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ProductDetailsScreen(
                                    product: p,
                                    state: state,
                                  ),
                                ),
                              ),
                              child: SizedBox(
                                width: 76,
                                height: 76,
                                child: ProductImage(
                                  imageAsset: p.imageAsset,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    p.brand.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    p.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Row(
                                    children: [
                                      Text(
                                        '₹${p.price.toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.primaryDark,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        '•  Subtotal ₹${(p.price * qty).toStringAsFixed(0)}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                IconButton(
                                  tooltip: 'Remove item',
                                  onPressed: () => state.remove(p),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: AppColors.danger,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      onPressed: () => state.minus(p),
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 22,
                                      ),
                                      color: AppColors.primaryDark,
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                      ),
                                      child: Text(
                                        '$qty',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () => state.add(p),
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 22,
                                      ),
                                      color: AppColors.primaryDark,
                                      visualDensity: VisualDensity.compact,
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                        minWidth: 32,
                                        minHeight: 32,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              TotalPanel(
                subtotal: state.subtotal,
                deliveryCharge: state.deliveryCharge,
                total: state.total,
                secondaryLabel: 'Shop More',
                onSecondaryTap: onContinueShopping ??
                    () {
                      if (Navigator.canPop(context)) Navigator.pop(context);
                    },
                label: 'Proceed to Checkout',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => CheckoutScreen(state: state),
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
