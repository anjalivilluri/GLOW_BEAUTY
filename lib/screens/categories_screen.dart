import 'package:material_ui/material_ui.dart';
import '../data/cosmetics_data.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import '../widgets/empty_view.dart';
import '../widgets/product_card.dart';
import 'product_details_screen.dart';
import 'search_screen.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({
    super.key,
    required this.state,
    this.selectedCategory = 'All',
    this.onCategoryChanged,
  });

  final ShopState state;
  final String selectedCategory;
  final ValueChanged<String>? onCategoryChanged;

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  late String _activeCategory;

  @override
  void initState() {
    super.initState();
    _activeCategory = widget.selectedCategory;
  }

  @override
  void didUpdateWidget(covariant CategoriesScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selectedCategory != oldWidget.selectedCategory) {
      _activeCategory = widget.selectedCategory;
    }
  }

  void _selectCategory(String category) {
    setState(() => _activeCategory = category);
    widget.onCategoryChanged?.call(category);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = widget.state.productsByCategory(_activeCategory);
    final crossAxisCount = MediaQuery.of(context).size.width >= 600 ? 3 : 2;
    final categoryNames = [
      'All',
      ...cosmeticCategories.map((c) => c.name),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Beauty Categories'),
        actions: [
          IconButton(
            tooltip: 'Search products',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SearchScreen(state: widget.state),
              ),
            ),
            icon: const Icon(Icons.search),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 52,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              scrollDirection: Axis.horizontal,
              itemCount: categoryNames.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, i) {
                final name = categoryNames[i];
                final selected = name == _activeCategory;
                return ChoiceChip(
                  label: Text(name),
                  selected: selected,
                  selectedColor: AppColors.primary,
                  backgroundColor: Colors.white,
                  side: BorderSide(
                    color: selected ? AppColors.primary : AppColors.border,
                  ),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: selected ? Colors.white : AppColors.textPrimary,
                  ),
                  onSelected: (_) => _selectCategory(name),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _activeCategory == 'All'
                      ? 'All Cosmetics'
                      : _activeCategory,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  '${filtered.length} ${filtered.length == 1 ? 'item' : 'items'}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? EmptyView(
                    icon: Icons.spa_outlined,
                    text: 'No products in $_activeCategory',
                    actionLabel: 'Show All Products',
                    onAction: () => _selectCategory('All'),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                    itemCount: filtered.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: crossAxisCount,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      mainAxisExtent: 288,
                    ),
                    itemBuilder: (_, i) {
                      final product = filtered[i];
                      return ProductCard(
                        product: product,
                        state: widget.state,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ProductDetailsScreen(
                              product: product,
                              state: widget.state,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
