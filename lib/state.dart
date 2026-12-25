import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'data/products.dart';
import 'models.dart';

class AppState extends ChangeNotifier {
  static const String _storageKey = 'zero_store_state_v1';
  static const double freeShippingThreshold = 1500;
  static const double shippingFee = 60;
  static const double vatRate = 0.14;

  /// Demo coupon codes. No real payment keys or servers.
  static const Map<String, double> coupons = {
    'ZERO10': 0.10,
    'WELCOME15': 0.15,
    'FREESHIP': 0.0,
  };

  SharedPreferences? _prefs;
  bool _loaded = false;

  String lang = 'ar';
  bool dark = false;
  bool notifications = true;
  bool onboarded = false;
  bool guest = false;
  UserAccount? user;
  List<CartItem> cart = [];
  Set<String> favorites = {};
  List<Order> orders = [];
  List<Address> addresses = [];
  String? couponCode;
  int tabIndex = 0;

  bool get isLoggedIn => user != null;
  bool get isDark => dark;

  Future<void> init(SharedPreferences prefs) async {
    _prefs = prefs;
    try {
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        lang = map['lang'] as String? ?? 'ar';
        dark = map['dark'] as bool? ?? false;
        notifications = map['notifications'] as bool? ?? true;
        onboarded = map['onboarded'] as bool? ?? false;
        guest = map['guest'] as bool? ?? false;
        final u = map['user'];
        user = u is Map ? UserAccount.fromJson(Map<String, dynamic>.from(u)) : null;
        cart = (map['cart'] as List? ?? [])
            .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        favorites = ((map['favorites'] as List?) ?? []).map((e) => e.toString()).toSet();
        orders = (map['orders'] as List? ?? [])
            .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        addresses = (map['addresses'] as List? ?? [])
            .map((e) => Address.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        couponCode = map['coupon'] as String?;
      }
    } catch (_) {
      // Corrupt local data: start clean.
    }
    _loaded = true;
    notifyListeners();
  }

  bool get loaded => _loaded;

  Future<void> save() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final map = {
      'lang': lang,
      'dark': dark,
      'notifications': notifications,
      'onboarded': onboarded,
      'guest': guest,
      'user': user?.toJson(),
      'cart': cart.map((e) => e.toJson()).toList(),
      'favorites': favorites.toList(),
      'orders': orders.map((e) => e.toJson()).toList(),
      'addresses': addresses.map((e) => e.toJson()).toList(),
      'coupon': couponCode,
    };
    await prefs.setString(_storageKey, jsonEncode(map));
  }

  // ---------- Settings ----------
  void setLanguage(String value) {
    if (lang == value) return;
    lang = value;
    save();
    notifyListeners();
  }

  void setDark(bool value) {
    dark = value;
    save();
    notifyListeners();
  }

  void setNotifications(bool value) {
    notifications = value;
    save();
    notifyListeners();
  }

  void completeOnboarding() {
    onboarded = true;
    save();
    notifyListeners();
  }

  void continueAsGuest() {
    guest = true;
    save();
    notifyListeners();
  }

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  // ---------- Auth (local only) ----------
  String? register({required String name, required String email, required String phone, required String password}) {
    user = UserAccount(name: name.trim(), email: email.trim().toLowerCase(), phone: phone.trim(), password: password);
    guest = false;
    save();
    notifyListeners();
    return null;
  }

  String? login({required String email, required String password}) {
    final u = user;
    if (u == null) return 'errNoAccount';
    if (u.email.toLowerCase() != email.trim().toLowerCase()) return 'errEmail';
    if (u.password != password) return 'errWrongPassword';
    guest = false;
    save();
    notifyListeners();
    return null;
  }

  void logout() {
    user = null;
    guest = false;
    save();
    notifyListeners();
  }

  void updateProfile({required String name, required String email, required String phone}) {
    final u = user;
    if (u == null) return;
    u.name = name.trim();
    u.email = email.trim();
    u.phone = phone.trim();
    save();
    notifyListeners();
  }

  // ---------- Cart ----------
  int get cartCount => cart.fold(0, (s, i) => s + i.qty);

  bool inCart(String productId) => cart.any((i) => i.productId == productId);

  void addToCart({required String productId, int colorIndex = 0, String size = '', String version = '', int qty = 1}) {
    final existing = cart.where((i) => i.productId == productId && i.colorIndex == colorIndex && i.size == size && i.version == version);
    if (existing.isNotEmpty) {
      existing.first.qty += qty;
    } else {
      cart.add(CartItem(productId: productId, colorIndex: colorIndex, size: size, version: version, qty: qty));
    }
    save();
    notifyListeners();
  }

  void updateCartQty(CartItem item, int qty) {
    if (qty <= 0) {
      cart.remove(item);
    } else {
      item.qty = qty;
    }
    save();
    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    cart.remove(item);
    if (cart.isEmpty) couponCode = null;
    save();
    notifyListeners();
  }

  void clearCart() {
    cart.clear();
    couponCode = null;
    save();
    notifyListeners();
  }

  // ---------- Favorites ----------
  bool isFavorite(String productId) => favorites.contains(productId);

  void toggleFavorite(String productId) {
    if (favorites.contains(productId)) {
      favorites.remove(productId);
    } else {
      favorites.add(productId);
    }
    save();
    notifyListeners();
  }

  // ---------- Coupons & totals ----------
  double get subtotal {
    double s = 0;
    for (final item in cart) {
      final p = productById(item.productId);
      if (p != null) s += p.price * item.qty;
    }
    return s;
  }

  bool get freeShipCoupon => couponCode == 'FREESHIP';

  double get couponPercent => couponCode == null ? 0 : (coupons[couponCode] ?? 0);

  double get discount => subtotal * couponPercent;

  double get shipping {
    if (cart.isEmpty) return 0;
    if (freeShipCoupon) return 0;
    return (subtotal - discount) >= freeShippingThreshold ? 0 : shippingFee;
  }

  double get tax => (subtotal - discount) * vatRate;

  double get total => subtotal - discount + shipping + tax;

  bool applyCoupon(String code) {
    final c = code.trim().toUpperCase();
    if (!coupons.containsKey(c)) return false;
    couponCode = c;
    save();
    notifyListeners();
    return true;
  }

  void removeCoupon() {
    couponCode = null;
    save();
    notifyListeners();
  }

  // ---------- Addresses ----------
  void saveAddress(Address address) {
    final i = addresses.indexWhere((a) => a.id == address.id);
    if (address.isDefault) {
      for (final a in addresses) {
        a.isDefault = false;
      }
    } else if (addresses.isEmpty || !addresses.any((a) => a.isDefault)) {
      address.isDefault = true;
    }
    if (i >= 0) {
      addresses[i] = address;
    } else {
      addresses.add(address);
    }
    save();
    notifyListeners();
  }

  void deleteAddress(String id) {
    addresses.removeWhere((a) => a.id == id);
    if (addresses.isNotEmpty && !addresses.any((a) => a.isDefault)) {
      addresses.first.isDefault = true;
    }
    save();
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    for (final a in addresses) {
      a.isDefault = a.id == id;
    }
    save();
    notifyListeners();
  }

  Address? get defaultAddress {
    if (addresses.isEmpty) return null;
    return addresses.firstWhere((a) => a.isDefault, orElse: () => addresses.first);
  }

  // ---------- Orders ----------
  Order? orderById(String id) {
    for (final o in orders) {
      if (o.id == id) return o;
    }
    return null;
  }

  double get monthlySpend {
    final now = DateTime.now();
    return orders
        .where((o) => o.createdAt.year == now.year && o.createdAt.month == now.month)
        .fold(0.0, (s, o) => s + o.total);
  }

  Order placeOrder({
    required String name,
    required String phone,
    required String city,
    required String details,
    required String paymentMethod,
  }) {
    final now = DateTime.now();
    final id = 'ZR${now.millisecondsSinceEpoch.toRadixString(36).toUpperCase().padLeft(7, '0')}';
    final order = Order(
      id: id,
      items: cart.map((e) => CartItem(productId: e.productId, colorIndex: e.colorIndex, size: e.size, version: e.version, qty: e.qty)).toList(),
      subtotal: subtotal,
      discount: discount,
      shipping: shipping,
      tax: tax,
      total: total,
      paymentMethod: paymentMethod,
      addressName: name,
      addressPhone: phone,
      addressCity: city,
      addressDetails: details,
      createdAt: now,
      coupon: couponCode,
    );
    orders.insert(0, order);
    cart.clear();
    couponCode = null;
    save();
    notifyListeners();
    return order;
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child}) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope is missing above this widget');
    return scope!.notifier!;
  }
}
