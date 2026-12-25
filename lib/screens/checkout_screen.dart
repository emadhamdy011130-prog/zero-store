import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';
import '../widgets/product_card.dart';
import 'order_success_screen.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _details = TextEditingController();
  final _notes = TextEditingController();
  final _cardNumber = TextEditingController();
  final _cardHolder = TextEditingController();
  final _expiry = TextEditingController();
  final _cvv = TextEditingController();
  String _city = kCities.first;
  String _payment = 'cod';
  bool _saveAddress = true;
  String? _selectedAddressId;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    final state = AppScope.of(context);
    final addr = state.defaultAddress;
    if (addr != null) {
      _applyAddress(addr);
    } else if (state.user != null) {
      _name.text = state.user!.name;
      _phone.text = state.user!.phone;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _details.dispose();
    _notes.dispose();
    _cardNumber.dispose();
    _cardHolder.dispose();
    _expiry.dispose();
    _cvv.dispose();
    super.dispose();
  }

  void _applyAddress(Address a) {
    _selectedAddressId = a.id;
    _name.text = a.name;
    _phone.text = a.phone;
    _city = kCities.contains(a.city) ? a.city : kCities.first;
    _details.text = a.details;
  }

  String? _validate() {
    String t(String k) => L.t(context, k);
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty || _details.text.trim().isEmpty) return t('errAddress');
    if (!RegExp(r'^[0-9+\s-]{8,15}$').hasMatch(_phone.text.trim())) return t('errPhone');
    if (_payment == 'card') {
      final digits = _cardNumber.text.replaceAll(RegExp(r'\D'), '');
      final exp = _expiry.text.trim();
      if (digits.length != 16 || !RegExp(r'^\d{2}/\d{2}$').hasMatch(exp) || _cvv.text.trim().length != 3 || _cardHolder.text.trim().isEmpty) {
        return t('errCard');
      }
    }
    return null;
  }

  void _placeOrder() {
    final state = AppScope.of(context);
    final error = _validate();
    if (error != null) {
      showSnack(context, error, icon: Icons.error_outline_rounded);
      return;
    }
    if (state.cart.isEmpty) {
      showSnack(context, L.t(context, 'cartEmpty'), icon: Icons.info_outline_rounded);
      return;
    }
    if (_saveAddress) {
      final existing = _selectedAddressId == null ? null : state.addresses.where((a) => a.id == _selectedAddressId).toList();
      if (existing == null || existing.isEmpty) {
        state.saveAddress(Address(
          id: 'AD${DateTime.now().millisecondsSinceEpoch}',
          label: state.addresses.isEmpty ? 'home' : 'work',
          name: _name.text.trim(),
          phone: _phone.text.trim(),
          city: _city,
          details: _details.text.trim(),
          isDefault: state.addresses.isEmpty,
        ));
      }
    }
    final order = state.placeOrder(
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      city: _city,
      details: _details.text.trim(),
      paymentMethod: _payment,
    );
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => OrderSuccessScreen(orderId: order.id)));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lang = state.lang;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(title: L.t(context, 'checkoutTitle')),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 6, 20, 130),
                physics: const BouncingScrollPhysics(),
                children: [
                  _sectionTitle(Icons.location_on_outlined, L.t(context, 'deliveryAddress')),
                  const SizedBox(height: 10),
                  if (state.addresses.isNotEmpty) ...[
                    SizedBox(
                      height: 76,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        clipBehavior: Clip.none,
                        itemCount: state.addresses.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 10),
                        itemBuilder: (_, i) {
                          final a = state.addresses[i];
                          final active = _selectedAddressId == a.id;
                          return GestureDetector(
                            onTap: () => setState(() => _applyAddress(a)),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              width: 170,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: active ? AppColors.violet.withOpacity(0.1) : context.card,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(color: active ? AppColors.violet : context.line, width: active ? 1.5 : 1),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Row(
                                    children: [
                                      Icon(a.isDefault ? Icons.home_rounded : Icons.location_on_outlined, size: 15, color: AppColors.violet),
                                      const SizedBox(width: 5),
                                      Expanded(
                                        child: Text(
                                          a.isDefault ? L.t(context, 'defaultAddress') : a.city,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.violet),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(a.details, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: context.subText)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        _input(_name, L.t(context, 'fullName'), Icons.person_outline_rounded),
                        const SizedBox(height: 10),
                        _input(_phone, L.t(context, 'phone'), Icons.phone_iphone_rounded, keyboardType: TextInputType.phone),
                        const SizedBox(height: 10),
                        DropdownButtonFormField<String>(
                          value: _city,
                          isExpanded: true,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.violet),
                          dropdownColor: context.card,
                          style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
                          decoration: InputDecoration(
                            hintText: L.t(context, 'cityHint'),
                            prefixIcon: const Icon(Icons.location_city_rounded, size: 20, color: AppColors.violet),
                          ),
                          items: kCities.map((c) => DropdownMenuItem(value: c, child: Text(c, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor)))).toList(),
                          onChanged: (v) {
                            if (v != null) setState(() => _city = v);
                          },
                        ),
                        const SizedBox(height: 10),
                        _input(_details, L.t(context, 'addressHint'), Icons.home_work_outlined, maxLines: 2),
                        const SizedBox(height: 10),
                        _input(_notes, L.t(context, 'notes'), Icons.edit_note_rounded),
                        const SizedBox(height: 4),
                        CheckboxListTile(
                          value: _saveAddress,
                          onChanged: (v) => setState(() => _saveAddress = v ?? true),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          activeColor: AppColors.violet,
                          dense: true,
                          title: Text(L.t(context, 'saveThisAddress'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w600, color: context.textColor)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  _sectionTitle(Icons.account_balance_wallet_outlined, L.t(context, 'paymentMethod')),
                  const SizedBox(height: 10),
                  _paymentTile(
                    id: 'cod',
                    icon: Icons.local_shipping_rounded,
                    title: L.t(context, 'cod'),
                    subtitle: L.t(context, 'codSub'),
                  ),
                  const SizedBox(height: 10),
                  _paymentTile(
                    id: 'card',
                    icon: Icons.credit_card_rounded,
                    title: L.t(context, 'card'),
                    subtitle: L.t(context, 'cardSub'),
                  ),
                  if (_payment == 'card') ...[
                    const SizedBox(height: 12),
                    GlassCard(
                      radius: 24,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const ZeroMark(size: 30),
                              const SizedBox(width: 8),
                              const Text('ZerO Pay', style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 14, color: AppColors.violet)),
                              const Spacer(),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(color: AppColors.amber.withOpacity(0.16), borderRadius: BorderRadius.circular(10)),
                                child: const Text('DEMO', style: TextStyle(fontFamily: 'Cairo', fontSize: 9.5, fontWeight: FontWeight.w900, color: Color(0xFF9A6400))),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _input(
                            _cardNumber,
                            L.t(context, 'cardNumber'),
                            Icons.credit_card_rounded,
                            keyboardType: TextInputType.number,
                            hintText: L.t(context, 'demoCardHint'),
                            formatters: [FilteringTextInputFormatter.digitsOnly, _CardNumberFormatter()],
                          ),
                          const SizedBox(height: 10),
                          _input(_cardHolder, L.t(context, 'cardHolder'), Icons.person_outline_rounded, textCapitalization: TextCapitalization.characters),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Expanded(
                                child: _input(
                                  _expiry,
                                  L.t(context, 'expiry'),
                                  Icons.event_outlined,
                                  keyboardType: TextInputType.number,
                                  formatters: [FilteringTextInputFormatter.digitsOnly, _ExpiryFormatter()],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _input(
                                  _cvv,
                                  L.t(context, 'cvv'),
                                  Icons.lock_outline_rounded,
                                  keyboardType: TextInputType.number,
                                  obscure: true,
                                  formatters: [FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(3)],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  _sectionTitle(Icons.receipt_long_outlined, L.t(context, 'orderSummary')),
                  const SizedBox(height: 10),
                  GlassCard(
                    radius: 24,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        ...state.cart.map((item) {
                          final p = productById(item.productId);
                          if (p == null) return const SizedBox.shrink();
                          return Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: Row(
                              children: [
                                Container(
                                  width: 40,
                                  height: 40,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(gradient: productImageGradient(p.category), borderRadius: BorderRadius.circular(12)),
                                  child: Image.asset(p.image, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text('${p.name(lang)} × ${item.qty}', maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textColor)),
                                ),
                                const SizedBox(width: 8),
                                Text(money(context, p.price * item.qty), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w800, color: context.textColor)),
                              ],
                            ),
                          );
                        }),
                        Divider(color: context.line, height: 8),
                        const SizedBox(height: 6),
                        TotalsSummary(
                          subtotal: state.subtotal,
                          discount: state.discount,
                          shipping: state.shipping,
                          tax: state.tax,
                          total: state.total,
                          coupon: state.couponCode,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [BoxShadow(color: const Color(0xFF2B1B75).withOpacity(context.isDark ? 0.4 : 0.12), blurRadius: 24, offset: const Offset(0, -6))],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(L.t(context, 'total'), style: TextStyle(fontFamily: 'Cairo', fontSize: 10.5, color: context.subText, fontWeight: FontWeight.w600)),
                    Text(money(context, state.total), style: const TextStyle(fontFamily: 'Cairo', fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.violet)),
                  ],
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: GradientButton(
                    label: L.t(context, 'placeOrder'),
                    icon: Icons.check_circle_outline_rounded,
                    height: 54,
                    onPressed: _placeOrder,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(gradient: AppColors.gradViolet, borderRadius: BorderRadius.circular(11)),
          child: Icon(icon, size: 17, color: Colors.white),
        ),
        const SizedBox(width: 9),
        Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 16, fontWeight: FontWeight.w800, color: context.textColor)),
      ],
    );
  }

  Widget _input(
    TextEditingController controller,
    String hint,
    IconData icon, {
    TextInputType? keyboardType,
    int maxLines = 1,
    bool obscure = false,
    String? hintText,
    List<TextInputFormatter>? formatters,
    TextCapitalization textCapitalization = TextCapitalization.none,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      obscureText: obscure,
      inputFormatters: formatters,
      textCapitalization: textCapitalization,
      style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
      decoration: InputDecoration(
        hintText: hintText ?? hint,
        prefixIcon: Icon(icon, size: 20, color: AppColors.violet),
      ),
    );
  }

  Widget _paymentTile({required String id, required IconData icon, required String title, required String subtitle}) {
    final active = _payment == id;
    return GestureDetector(
      onTap: () => setState(() => _payment = id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: active ? AppColors.violet.withOpacity(context.isDark ? 0.18 : 0.07) : context.card,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: active ? AppColors.violet : context.line, width: active ? 1.6 : 1),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(gradient: active ? AppColors.gradViolet : null, color: active ? null : context.softViolet, borderRadius: BorderRadius.circular(16)),
              child: Icon(icon, color: active ? Colors.white : AppColors.violet, size: 23),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 14, fontWeight: FontWeight.w800, color: context.textColor)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: TextStyle(fontFamily: 'Cairo', fontSize: 11, color: context.subText, height: 1.5)),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(active ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: active ? AppColors.violet : context.subText, size: 22),
          ],
        ),
      ),
    );
  }
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 16 ? digits.substring(0, 16) : digits;
    final buffer = StringBuffer();
    for (int i = 0; i < limited.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(limited[i]);
    }
    final text = buffer.toString();
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    final limited = digits.length > 4 ? digits.substring(0, 4) : digits;
    final text = limited.length > 2 ? '${limited.substring(0, 2)}/${limited.substring(2)}' : limited;
    return TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
  }
}
