import 'package:material_ui/material_ui.dart';
import '../services/shop_state.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key, required this.state});

  final ShopState state;

  @override
  Widget build(BuildContext context) {
    final crossAxisCount = MediaQuery.of(context).size.width >= 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(title: const Text('My Wishlist')),
      body: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final items = state.wishlistProducts;
          if (items.isEmpty) {
            return EmptyView(
              icon: Icons.favorite_border_rounded,
              text: 'Your wishlist is empty',
              subtitle:
                  'Tap the heart icon on any beauty product to save it here.',
              actionLabel: 'Browse Products',
              onAction: () => Navigator.pop(context),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 288,
            ),
            itemBuilder: (_, i) {
              final product = items[i];
              return ProductCard(
                product: product,
                state: state,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ProductDetailsScreen(
                      product: product,
                      state: state,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
