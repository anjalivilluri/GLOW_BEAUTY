import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/cosmetics_data.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../models/user_profile.dart';

class ShopState extends ChangeNotifier {
  ShopState(this.prefs);

  static const String _cartKey = 'glow_beauty_cart';
  static const String _ordersKey = 'glow_beauty_orders';
  static const String _wishlistKey = 'glow_beauty_wishlist';
  static const String _profileKey = 'glow_beauty_user_profile';

  final SharedPreferences prefs;
  final Map<String, int> cart = {};
  final List<OrderModel> orders = [];
  final Set<String> wishlist = {};
  UserProfile profile = UserProfile.demo();
  int _orderSequence = 0;

  Future<void> load() async {
    final c = prefs.getString(_cartKey);
    if (c != null && c.isNotEmpty) {
      try {
        final map = jsonDecode(c) as Map<String, dynamic>;
        cart.clear();
        cart.addAll(map.map((k, v) => MapEntry(k, (v as num).toInt())));
      } catch (_) {}
    }

    final o = prefs.getString(_ordersKey);
    if (o != null && o.isNotEmpty) {
      try {
        orders.clear();
        final decoded = jsonDecode(o) as List;
        orders.addAll(
          decoded.map(
            (e) => OrderModel.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        );
      } catch (_) {}
    }

    final w = prefs.getStringList(_wishlistKey);
    if (w != null) {
      wishlist.clear();
      wishlist.addAll(w);
    }

    final p = prefs.getString(_profileKey);
    if (p != null && p.isNotEmpty) {
      try {
        profile = UserProfile.fromJson(
          Map<String, dynamic>.from(jsonDecode(p) as Map),
        );
      } catch (_) {}
    }
  }

  List<Product> get allProducts => cosmeticProducts;

  int get count => cart.values.fold(0, (a, b) => a + b);

  List<Product> get cartProducts =>
      cosmeticProducts.where((p) => (cart[p.id] ?? 0) > 0).toList();

  List<Product> get wishlistProducts =>
      cosmeticProducts.where((p) => wishlist.contains(p.id)).toList();

  double get subtotal =>
      cartProducts.fold(0.0, (sum, p) => sum + p.price * (cart[p.id] ?? 0));

  double get deliveryCharge {
    if (cartProducts.isEmpty) return 0.0;
    return subtotal >= 999 ? 0.0 : 49.0;
  }

  double get total => subtotal + deliveryCharge;

  bool isWishlisted(String productId) => wishlist.contains(productId);

  Future<void> save() async {
    await prefs.setString(_cartKey, jsonEncode(cart));
    await prefs.setString(
      _ordersKey,
      jsonEncode(orders.map((e) => e.toJson()).toList()),
    );
    await prefs.setStringList(_wishlistKey, wishlist.toList());
    await prefs.setString(_profileKey, jsonEncode(profile.toJson()));
  }

  Future<void> add(Product product, {int quantity = 1}) async {
    if (quantity <= 0) return;
    cart[product.id] = (cart[product.id] ?? 0) + quantity;
    await save();
    notifyListeners();
  }

  Future<void> minus(Product product) async {
    final q = cart[product.id] ?? 0;
    if (q <= 1) {
      cart.remove(product.id);
    } else {
      cart[product.id] = q - 1;
    }
    await save();
    notifyListeners();
  }

  Future<void> remove(Product product) async {
    cart.remove(product.id);
    await save();
    notifyListeners();
  }

  Future<void> toggleWishlist(String productId) async {
    if (wishlist.contains(productId)) {
      wishlist.remove(productId);
    } else {
      wishlist.add(productId);
    }
    await save();
    notifyListeners();
  }

  Future<void> updateProfile(UserProfile updated) async {
    profile = updated;
    await save();
    notifyListeners();
  }

  Future<void> addAddress(String address) async {
    final trimmed = address.trim();
    if (trimmed.isEmpty) return;
    final list = [...profile.savedAddresses, trimmed];
    profile = profile.copyWith(
      savedAddresses: list,
      defaultAddressIndex: list.length - 1,
    );
    await save();
    notifyListeners();
  }

  Future<void> setDefaultAddress(int index) async {
    if (index < 0 || index >= profile.savedAddresses.length) return;
    profile = profile.copyWith(defaultAddressIndex: index);
    await save();
    notifyListeners();
  }

  Future<void> removeAddress(int index) async {
    if (profile.savedAddresses.length <= 1) return;
    if (index < 0 || index >= profile.savedAddresses.length) return;
    final list = [...profile.savedAddresses]..removeAt(index);
    final nextDefault = profile.defaultAddressIndex >= list.length
        ? list.length - 1
        : profile.defaultAddressIndex;
    profile = profile.copyWith(
      savedAddresses: list,
      defaultAddressIndex: nextDefault,
    );
    await save();
    notifyListeners();
  }

  Future<void> resetDemoSession() async {
    cart.clear();
    wishlist.clear();
    profile = UserProfile.demo();
    await save();
    notifyListeners();
  }

  String _generateUniqueOrderId() {
    _orderSequence++;
    final ts = DateTime.now().millisecondsSinceEpoch;
    final seq = _orderSequence.toString().padLeft(2, '0');
    return 'GB$ts$seq';
  }

  Future<OrderModel> checkout(String paymentMethod, {String? address}) async {
    final items = cartProducts
        .map(
          (p) => OrderItem(
            productId: p.id,
            name: p.name,
            brand: p.brand,
            imageAsset: p.imageAsset,
            price: p.price,
            quantity: cart[p.id] ?? 0,
          ),
        )
        .toList();

    final order = OrderModel(
      id: _generateUniqueOrderId(),
      items: items,
      subtotal: subtotal,
      deliveryCharge: deliveryCharge,
      total: total,
      paymentMethod: paymentMethod,
      status: 'Placed',
      date: DateTime.now(),
      shippingAddress: address ?? profile.activeAddress,
    );

    orders.insert(0, order);
    cart.clear();
    await save();
    notifyListeners();
    return order;
  }

  List<Product> searchProducts(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return cosmeticProducts;
    return cosmeticProducts.where((p) {
      return p.name.toLowerCase().contains(q) ||
          p.brand.toLowerCase().contains(q) ||
          p.category.toLowerCase().contains(q) ||
          p.tags.any((t) => t.toLowerCase().contains(q));
    }).toList();
  }

  List<Product> productsByCategory(String category) {
    if (category == 'All') return cosmeticProducts;
    return cosmeticProducts.where((p) => p.matchesCategory(category)).toList();
  }

  List<Product> relatedProducts(Product product) {
    return cosmeticProducts
        .where(
          (p) =>
              p.id != product.id &&
              (p.category == product.category ||
                  p.tags.any((t) => product.tags.contains(t))),
        )
        .take(4)
        .toList();
  }
}
