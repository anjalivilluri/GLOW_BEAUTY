import 'package:material_ui/material_ui.dart';
import '../data/cosmetics_data.dart';
import '../models/product.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'product_details_screen.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.state,
    required this.onOpenCart,
    required this.onSelectCategory,
  });

  final ShopState state;
  final VoidCallback onOpenCart;
  final ValueChanged<String> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    final bestSellers =
        cosmeticProducts.where((p) => p.isBestSeller).toList();
    final newArrivals =
        cosmeticProducts.where((p) => p.isNewArrival).toList();
    final featured = cosmeticProducts.where((p) => p.isFeatured).toList();
    final specialOffers =
        cosmeticProducts.where((p) => p.isSpecialOffer).toList();
    final recommended =
        cosmeticProducts.where((p) => p.isRecommended).toList();

    final crossAxisCount = MediaQuery.of(context).size.width >= 600 ? 3 : 2;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.softPink,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.auto_awesome,
                size: 20,
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 10),
            const Text(
              'Glow Beauty',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 21,
                letterSpacing: -0.3,
              ),
            ),
          ],
        ),
        actions: [
          AnimatedBuilder(
            animation: state,
            builder: (_, _) => IconButton(
              tooltip: 'Shopping Cart',
              onPressed: onOpenCart,
              icon: Badge(
                isLabelVisible: state.count > 0,
                backgroundColor: AppColors.primaryDark,
                label: Text('${state.count}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: IconButton(
              tooltip: 'Profile',
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => ProfileScreen(state: state)),
              ),
              icon: const CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.softPink,
                child: Icon(
                  Icons.person_outline,
                  size: 20,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // 1. Welcome message
          AnimatedBuilder(
            animation: state,
            builder: (_, _) {
              final firstName = state.profile.name.split(' ').first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $firstName ✨',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    'Curated skincare, makeup & fragrances for your daily glow.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 14),

          // 2. Search bar
          InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SearchScreen(state: state)),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.border),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: AppColors.primaryDark, size: 22),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Search Vitamin C serum, lipstick, SPF...',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(Icons.tune_rounded, color: AppColors.primary, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // 3. Premium promotional banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFC97B86),
                  Color(0xFF9F5360),
                ],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'RADIANCE EDIT • UP TO 25% OFF',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Elevate Your\nDaily Glow Ritual',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          height: 1.18,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Free delivery on orders above ₹999',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => onSelectCategory('Serums'),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primaryDark,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        child: const Text(
                          'Shop Serums',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.spa_outlined,
                    size: 42,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),

          // 4. Shop by Categories
          SectionHeader(
            title: 'Shop by Categories',
            subtitle: 'Explore skincare, makeup, hair & fragrance',
            actionLabel: 'View All',
            onAction: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 98,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: cosmeticCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (_, i) {
                final cat = cosmeticCategories[i];
                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onSelectCategory(cat.name),
                  child: Container(
                    width: 88,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: cat.tint,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            cat.icon,
                            size: 20,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          cat.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 24),

          // 5. Best Selling Products
          _HorizontalProductSection(
            title: 'Best Selling Products',
            subtitle: 'Most loved by our beauty community',
            products: bestSellers,
            state: state,
            onSeeAll: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 24),

          // 6. New Arrivals
          _HorizontalProductSection(
            title: 'New Arrivals',
            subtitle: 'Fresh launches just landed',
            products: newArrivals,
            state: state,
            onSeeAll: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 24),

          // 7. Featured Products
          SectionHeader(
            title: 'Featured Products',
            subtitle: 'Editor-picked beauty essentials',
            actionLabel: 'See All',
            onAction: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: featured.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 288,
            ),
            itemBuilder: (_, i) => ProductCard(
              product: featured[i],
              state: state,
              onTap: () => _openDetails(context, featured[i]),
            ),
          ),
          const SizedBox(height: 24),

          // 8. Special Offers
          _HorizontalProductSection(
            title: 'Special Offers',
            subtitle: 'Limited-time glow deals',
            products: specialOffers,
            state: state,
            onSeeAll: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 24),

          // 9. Recommended Beauty Products
          SectionHeader(
            title: 'Recommended Beauty Products',
            subtitle: 'Tailored picks for radiant skin & hair',
            actionLabel: 'Explore',
            onAction: () => onSelectCategory('All'),
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recommended.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              mainAxisExtent: 288,
            ),
            itemBuilder: (_, i) => ProductCard(
              product: recommended[i],
              state: state,
              onTap: () => _openDetails(context, recommended[i]),
            ),
          ),
        ],
      ),
    );
  }

  void _openDetails(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(product: product, state: state),
      ),
    );
  }
}

class _HorizontalProductSection extends StatelessWidget {
  const _HorizontalProductSection({
    required this.title,
    required this.subtitle,
    required this.products,
    required this.state,
    required this.onSeeAll,
  });

  final String title;
  final String subtitle;
  final List<Product> products;
  final ShopState state;
  final VoidCallback onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          title: title,
          subtitle: subtitle,
          actionLabel: 'See All',
          onAction: onSeeAll,
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 288,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, i) {
              final product = products[i];
              return SizedBox(
                width: 172,
                child: ProductCard(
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
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
