import 'package:material_ui/material_ui.dart';
import '../services/shop_state.dart';
import '../theme/app_theme.dart';
import 'cart_screen.dart';
import 'categories_screen.dart';
import 'home_screen.dart';
import 'orders_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.state,
    this.startIndex = 0,
    this.initialCategory = 'All',
  });

  final ShopState state;
  final int startIndex;
  final String initialCategory;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index;
  late String _selectedCategory;

  @override
  void initState() {
    super.initState();
    _index = widget.startIndex;
    _selectedCategory = widget.initialCategory;
  }

  void _openCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _index = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        state: widget.state,
        onOpenCart: () => setState(() => _index = 2),
        onSelectCategory: _openCategory,
      ),
      CategoriesScreen(
        state: widget.state,
        selectedCategory: _selectedCategory,
        onCategoryChanged: (c) => setState(() => _selectedCategory = c),
      ),
      CartScreen(
        state: widget.state,
        onContinueShopping: () => setState(() => _index = 0),
      ),
      OrdersScreen(
        state: widget.state,
        onStartShopping: () => setState(() => _index = 0),
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: AnimatedBuilder(
        animation: widget.state,
        builder: (_, _) => NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            const NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            const NavigationDestination(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Categories',
            ),
            NavigationDestination(
              icon: Badge(
                isLabelVisible: widget.state.count > 0,
                backgroundColor: AppColors.primaryDark,
                label: Text('${widget.state.count}'),
                child: const Icon(Icons.shopping_bag_outlined),
              ),
              selectedIcon: Badge(
                isLabelVisible: widget.state.count > 0,
                backgroundColor: AppColors.primaryDark,
                label: Text('${widget.state.count}'),
                child: const Icon(Icons.shopping_bag),
              ),
              label: 'Cart',
            ),
            const NavigationDestination(
              icon: Icon(Icons.receipt_long_outlined),
              selectedIcon: Icon(Icons.receipt_long),
              label: 'My Orders',
            ),
          ],
        ),
      ),
    );
  }
}
