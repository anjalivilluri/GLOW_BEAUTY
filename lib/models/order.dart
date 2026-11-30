class OrderItem {
  final String productId;
  final String name;
  final String brand;
  final String imageAsset;
  final double price;
  final int quantity;

  const OrderItem({
    required this.productId,
    required this.name,
    required this.brand,
    required this.imageAsset,
    required this.price,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'name': name,
        'brand': brand,
        'imageAsset': imageAsset,
        'price': price,
        'quantity': quantity,
      };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productId: (json['productId'] ?? '').toString(),
        name: (json['name'] ?? 'Beauty Product').toString(),
        brand: (json['brand'] ?? 'Glow Beauty').toString(),
        imageAsset: (json['imageAsset'] ?? '').toString(),
        price: ((json['price'] ?? 0) as num).toDouble(),
        quantity: ((json['quantity'] ?? 1) as num).toInt(),
      );
}

class OrderModel {
  final String id;
  final List<OrderItem> items;
  final double subtotal;
  final double deliveryCharge;
  final double total;
  final String paymentMethod;
  final String status;
  final DateTime date;
  final String shippingAddress;

  const OrderModel({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.deliveryCharge,
    required this.total,
    required this.paymentMethod,
    required this.status,
    required this.date,
    required this.shippingAddress,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'deliveryCharge': deliveryCharge,
        'total': total,
        'payment': paymentMethod,
        'status': status,
        'date': date.toIso8601String(),
        'shippingAddress': shippingAddress,
      };

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    final rawItems = (json['items'] as List? ?? [])
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final totalVal = ((json['total'] ?? 0) as num).toDouble();
    final subtotalVal = json['subtotal'] != null
        ? (json['subtotal'] as num).toDouble()
        : totalVal;
    final deliveryVal = json['deliveryCharge'] != null
        ? (json['deliveryCharge'] as num).toDouble()
        : 0.0;

    return OrderModel(
      id: (json['id'] ?? '').toString(),
      items: rawItems,
      subtotal: subtotalVal,
      deliveryCharge: deliveryVal,
      total: totalVal,
      paymentMethod:
          (json['payment'] ?? json['paymentMethod'] ?? 'Cash on Delivery')
              .toString(),
      status: (json['status'] ?? 'Placed').toString(),
      date: DateTime.tryParse((json['date'] ?? '').toString()) ?? DateTime.now(),
      shippingAddress: (json['shippingAddress'] ?? 'Default Address').toString(),
    );
  }
}
