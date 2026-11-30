import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:glow_beauty/data/cosmetics_data.dart';
import 'package:glow_beauty/main.dart';
import 'package:glow_beauty/services/shop_state.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Glow Beauty State & Persistence', () {
    test('cart, wishlist, profile, and orders persist across reloads', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      final serum = cosmeticProducts.first;
      await state.add(serum, quantity: 2);
      await state.toggleWishlist(serum.id);
      await state.updateProfile(
        state.profile.copyWith(name: 'Meera Kapoor'),
      );

      // Reload state from same SharedPreferences
      final reloaded = ShopState(prefs);
      await reloaded.load();
      expect(reloaded.count, 2);
      expect(reloaded.isWishlisted(serum.id), isTrue);
      expect(reloaded.profile.name, 'Meera Kapoor');

      // Checkout creates unique order ID and persists
      final order1 = await reloaded.checkout('Cash on Delivery');
      await reloaded.add(serum);
      final order2 = await reloaded.checkout('UPI Payment (Demo)');

      expect(order1.id, isNot(equals(order2.id)));
      expect(order1.status, 'Placed');

      final reloadedOrders = ShopState(prefs);
      await reloadedOrders.load();
      expect(reloadedOrders.orders.length, 2);
      expect(reloadedOrders.count, 0);
    });
  });

  group('Glow Beauty Widget Tests', () {
    testWidgets('Home screen renders Glow Beauty branding and bottom nav', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      await tester.pumpWidget(GlowBeautyApp(state: state));
      await tester.pumpAndSettle();

      expect(find.text('Glow Beauty'), findsOneWidget);
      expect(find.text('Shop by Categories'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Best Selling Products'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Best Selling Products'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Categories'), findsOneWidget);
      expect(find.text('Cart'), findsOneWidget);
      expect(find.text('My Orders'), findsOneWidget);
    });

    testWidgets('Category filtering, Cart, and Checkout flow work', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final state = ShopState(prefs);
      await state.load();

      await tester.pumpWidget(GlowBeautyApp(state: state));
      await tester.pumpAndSettle();

      // Switch to Categories tab
      await tester.tap(find.text('Categories'));
      await tester.pumpAndSettle();
      expect(find.text('Beauty Categories'), findsOneWidget);

      // Filter by Skincare (visible chip)
      await tester.tap(find.widgetWithText(ChoiceChip, 'Skincare'));
      await tester.pumpAndSettle();
      expect(find.text('15% Vitamin C Radiance Serum'), findsOneWidget);

      // Add to Cart
      await tester.tap(find.text('Add to Cart').first);
      await tester.pumpAndSettle();
      expect(state.count, 1);

      // Open Cart tab
      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();
      expect(find.text('Shopping Bag'), findsOneWidget);
      expect(find.text('Proceed to Checkout'), findsOneWidget);

      // Proceed to Checkout
      await tester.tap(find.text('Proceed to Checkout'));
      await tester.pumpAndSettle();
      expect(find.text('Checkout'), findsOneWidget);
      expect(find.text('Cash on Delivery'), findsOneWidget);
      expect(find.text('UPI Payment (Demo)'), findsOneWidget);

      // Confirm Order (scroll into view in 800x600 test viewport)
      final confirmBtn = find.textContaining('Confirm Order');
      await tester.scrollUntilVisible(
        confirmBtn,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(confirmBtn);
      await tester.pumpAndSettle();
      expect(find.text('Order Placed Successfully!'), findsOneWidget);
      expect(find.text('Placed'), findsOneWidget);
    });
  });
}
