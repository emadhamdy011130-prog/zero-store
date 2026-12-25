class ProductColor {
  final String nameAr;
  final String nameEn;
  final int value;
  const ProductColor(this.nameAr, this.nameEn, this.value);
  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
}

class Review {
  final String name;
  final double rating;
  final String textAr;
  final String textEn;
  const Review(this.name, this.rating, this.textAr, this.textEn);
  String text(String lang) => lang == 'ar' ? textAr : textEn;
}

class Product {
  final String id;
  final String category;
  final String brand;
  final String image;
  final String nameAr;
  final String nameEn;
  final String descAr;
  final String descEn;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviewsCount;
  final int sold;
  final int arrival; // higher = newer
  final bool isBestSeller;
  final List<ProductColor> colors;
  final List<String> sizes;
  final List<String> versions;
  final List<Review> reviews;

  const Product({
    required this.id,
    required this.category,
    required this.brand,
    required this.image,
    required this.nameAr,
    required this.nameEn,
    required this.descAr,
    required this.descEn,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviewsCount,
    required this.sold,
    required this.arrival,
    this.isBestSeller = false,
    this.colors = const [],
    this.sizes = const [],
    this.versions = const [],
    this.reviews = const [],
  });

  String name(String lang) => lang == 'ar' ? nameAr : nameEn;
  String desc(String lang) => lang == 'ar' ? descAr : descEn;
  bool get isNew => arrival >= 10;
  int get discountPercent =>
      oldPrice == null || oldPrice! <= price ? 0 : (((oldPrice! - price) / oldPrice!) * 100).round();
}

class CartItem {
  String productId;
  int colorIndex;
  String size;
  String version;
  int qty;

  CartItem({
    required this.productId,
    this.colorIndex = 0,
    this.size = '',
    this.version = '',
    this.qty = 1,
  });

  String get key => '$productId|$colorIndex|$size|$version';

  Map<String, dynamic> toJson() => {
        'productId': productId,
        'colorIndex': colorIndex,
        'size': size,
        'version': version,
        'qty': qty,
      };

  factory CartItem.fromJson(Map<String, dynamic> j) => CartItem(
        productId: j['productId'] as String,
        colorIndex: (j['colorIndex'] as num?)?.toInt() ?? 0,
        size: j['size'] as String? ?? '',
        version: j['version'] as String? ?? '',
        qty: (j['qty'] as num?)?.toInt() ?? 1,
      );
}

class Address {
  String id;
  String label;
  String name;
  String phone;
  String city;
  String details;
  bool isDefault;

  Address({
    required this.id,
    this.label = 'home',
    required this.name,
    required this.phone,
    required this.city,
    required this.details,
    this.isDefault = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'name': name,
        'phone': phone,
        'city': city,
        'details': details,
        'isDefault': isDefault,
      };

  factory Address.fromJson(Map<String, dynamic> j) => Address(
        id: j['id'] as String,
        label: j['label'] as String? ?? 'home',
        name: j['name'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        city: j['city'] as String? ?? '',
        details: j['details'] as String? ?? '',
        isDefault: j['isDefault'] as bool? ?? false,
      );
}

class Order {
  final String id;
  final List<CartItem> items;
  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final double total;
  final String paymentMethod; // cod | card
  final String addressName;
  final String addressPhone;
  final String addressCity;
  final String addressDetails;
  final DateTime createdAt;
  final String? coupon;

  Order({
    required this.id,
    required this.items,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.tax,
    required this.total,
    required this.paymentMethod,
    required this.addressName,
    required this.addressPhone,
    required this.addressCity,
    required this.addressDetails,
    required this.createdAt,
    this.coupon,
  });

  /// 0: confirmed, 1: preparing, 2: shipped, 3: delivered
  int statusIndexAt(DateTime now) {
    final secs = now.difference(createdAt).inSeconds;
    if (secs < 75) return 0;
    if (secs < 150) return 1;
    if (secs < 225) return 2;
    return 3;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'items': items.map((e) => e.toJson()).toList(),
        'subtotal': subtotal,
        'discount': discount,
        'shipping': shipping,
        'tax': tax,
        'total': total,
        'paymentMethod': paymentMethod,
        'addressName': addressName,
        'addressPhone': addressPhone,
        'addressCity': addressCity,
        'addressDetails': addressDetails,
        'createdAt': createdAt.toIso8601String(),
        'coupon': coupon,
      };

  factory Order.fromJson(Map<String, dynamic> j) => Order(
        id: j['id'] as String,
        items: (j['items'] as List? ?? [])
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        subtotal: (j['subtotal'] as num?)?.toDouble() ?? 0,
        discount: (j['discount'] as num?)?.toDouble() ?? 0,
        shipping: (j['shipping'] as num?)?.toDouble() ?? 0,
        tax: (j['tax'] as num?)?.toDouble() ?? 0,
        total: (j['total'] as num?)?.toDouble() ?? 0,
        paymentMethod: j['paymentMethod'] as String? ?? 'cod',
        addressName: j['addressName'] as String? ?? '',
        addressPhone: j['addressPhone'] as String? ?? '',
        addressCity: j['addressCity'] as String? ?? '',
        addressDetails: j['addressDetails'] as String? ?? '',
        createdAt: DateTime.tryParse(j['createdAt'] as String? ?? '') ?? DateTime.now(),
        coupon: j['coupon'] as String?,
      );
}

class UserAccount {
  String name;
  String email;
  String phone;
  String password;

  UserAccount({required this.name, required this.email, required this.phone, required this.password});

  Map<String, dynamic> toJson() => {'name': name, 'email': email, 'phone': phone, 'password': password};

  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        password: j['password'] as String? ?? '',
      );
}
