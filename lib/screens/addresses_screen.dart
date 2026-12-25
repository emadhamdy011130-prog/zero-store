import 'package:flutter/material.dart';
import '../data/products.dart';
import '../l10n.dart';
import '../models.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets/common.dart';

class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key});

  void _openForm(BuildContext context, {Address? address}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _AddressForm(address: address),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppTopBar(
              title: L.t(context, 'addresses'),
              actions: [
                CircleIconButton(icon: Icons.add_rounded, size: 44, onTap: () => _openForm(context)),
                const SizedBox(width: 6),
              ],
            ),
            Expanded(
              child: state.addresses.isEmpty
                  ? EmptyState(
                      icon: Icons.location_on_outlined,
                      title: L.t(context, 'noAddresses'),
                      subtitle: L.t(context, 'addressHint'),
                      action: GradientButton(
                        label: L.t(context, 'addAddress'),
                        icon: Icons.add_location_alt_outlined,
                        onPressed: () => _openForm(context),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
                      physics: const BouncingScrollPhysics(),
                      children: [
                        ...state.addresses.map((a) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: GlassCard(
                                radius: 24,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 42,
                                          height: 42,
                                          decoration: BoxDecoration(gradient: a.isDefault ? AppColors.gradViolet : null, color: a.isDefault ? null : context.softViolet, borderRadius: BorderRadius.circular(14)),
                                          child: Icon(a.label == 'work' ? Icons.business_rounded : Icons.home_rounded, color: a.isDefault ? Colors.white : AppColors.violet, size: 20),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Text(a.name, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 14, color: context.textColor)),
                                                  if (a.isDefault) ...[
                                                    const SizedBox(width: 8),
                                                    Container(
                                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                                      decoration: BoxDecoration(color: AppColors.mint.withOpacity(0.18), borderRadius: BorderRadius.circular(8)),
                                                      child: Text(L.t(context, 'defaultAddress'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 9.5, fontWeight: FontWeight.w800, color: AppColors.mintDeep)),
                                                    ),
                                                  ],
                                                ],
                                              ),
                                              Text('${a.phone} • ${a.city}', style: TextStyle(fontFamily: 'Cairo', fontSize: 11.5, color: context.subText)),
                                            ],
                                          ),
                                        ),
                                        InkWell(
                                          onTap: () => _openForm(context, address: a),
                                          borderRadius: BorderRadius.circular(12),
                                          child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.edit_outlined, size: 19, color: AppColors.violet)),
                                        ),
                                        InkWell(
                                          onTap: () => _delete(context, a),
                                          borderRadius: BorderRadius.circular(12),
                                          child: const Padding(padding: EdgeInsets.all(6), child: Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.danger)),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 10),
                                    Text(a.details, style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, color: context.subText, height: 1.7)),
                                    if (!a.isDefault) ...[
                                      const SizedBox(height: 8),
                                      Align(
                                        alignment: AlignmentDirectional.centerStart,
                                        child: TextButton.icon(
                                          onPressed: () => state.setDefaultAddress(a.id),
                                          icon: const Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.violet),
                                          label: Text(L.t(context, 'setDefault'), style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.violet)),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            )),
                        SizedBox(
                          width: double.infinity,
                          child: GradientButton(
                            label: L.t(context, 'addAddress'),
                            icon: Icons.add_location_alt_outlined,
                            onPressed: () => _openForm(context),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  void _delete(BuildContext context, Address a) {
    final state = AppScope.of(context);
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(L.t(context, 'deleteAddress'), style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 17, color: context.textColor)),
        content: Text(a.details, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.subText, height: 1.6)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(L.t(context, 'cancel'), style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, color: context.subText))),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              state.deleteAddress(a.id);
            },
            child: Text(L.t(context, 'remove'), style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, color: AppColors.danger)),
          ),
        ],
      ),
    );
  }
}

class _AddressForm extends StatefulWidget {
  final Address? address;
  const _AddressForm({this.address});

  @override
  State<_AddressForm> createState() => _AddressFormState();
}

class _AddressFormState extends State<_AddressForm> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late final TextEditingController _details;
  late String _city;
  late String _label;
  late bool _default;
  String? _error;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _name = TextEditingController(text: a?.name ?? '');
    _phone = TextEditingController(text: a?.phone ?? '');
    _details = TextEditingController(text: a?.details ?? '');
    _city = kCities.contains(a?.city) ? a!.city : kCities.first;
    _label = a?.label ?? 'home';
    _default = a?.isDefault ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _details.dispose();
    super.dispose();
  }

  void _save() {
    final state = AppScope.of(context);
    String t(String k) => L.t(context, k);
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty || _details.text.trim().isEmpty) {
      setState(() => _error = t('errAddress'));
      return;
    }
    if (!RegExp(r'^[0-9+\s-]{8,15}$').hasMatch(_phone.text.trim())) {
      setState(() => _error = t('errPhone'));
      return;
    }
    final address = Address(
      id: widget.address?.id ?? 'AD${DateTime.now().millisecondsSinceEpoch}',
      label: _label,
      name: _name.text.trim(),
      phone: _phone.text.trim(),
      city: _city,
      details: _details.text.trim(),
      isDefault: _default,
    );
    state.saveAddress(address);
    Navigator.pop(context);
    showSnack(context, t('saved'), icon: Icons.check_circle_rounded);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.address == null ? L.t(context, 'addAddress') : L.t(context, 'editAddress'),
                style: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w900, color: context.textColor),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: _labelChip('home', Icons.home_rounded, L.t(context, 'homeLabel'))),
                  const SizedBox(width: 10),
                  Expanded(child: _labelChip('work', Icons.business_rounded, L.t(context, 'workLabel'))),
                ],
              ),
              const SizedBox(height: 12),
              _field(_name, L.t(context, 'fullName'), Icons.person_outline_rounded),
              const SizedBox(height: 10),
              _field(_phone, L.t(context, 'phone'), Icons.phone_iphone_rounded, keyboardType: TextInputType.phone),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                value: _city,
                isExpanded: true,
                dropdownColor: context.card,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: AppColors.violet),
                style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
                decoration: InputDecoration(hintText: L.t(context, 'cityHint'), prefixIcon: const Icon(Icons.location_city_rounded, size: 20, color: AppColors.violet)),
                items: kCities.map((c) => DropdownMenuItem(value: c, child: Text(c, style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor)))).toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _city = v);
                },
              ),
              const SizedBox(height: 10),
              _field(_details, L.t(context, 'addressHint'), Icons.home_work_outlined, maxLines: 2),
              CheckboxListTile(
                value: _default,
                onChanged: (v) => setState(() => _default = v ?? false),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                activeColor: AppColors.violet,
                title: Text(L.t(context, 'defaultAddress'), style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5, fontWeight: FontWeight.w600, color: context.textColor)),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(_error!, style: const TextStyle(fontFamily: 'Cairo', fontSize: 12, color: AppColors.danger, fontWeight: FontWeight.w600)),
                ),
              GradientButton(label: L.t(context, 'saveAddress'), icon: Icons.check_rounded, onPressed: _save),
            ],
          ),
        ),
      ),
    );
  }

  Widget _labelChip(String value, IconData icon, String label) {
    final active = _label == value;
    return GestureDetector(
      onTap: () => setState(() => _label = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 48,
        decoration: BoxDecoration(
          gradient: active ? AppColors.gradViolet : null,
          color: active ? null : context.softViolet,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: active ? Colors.white : AppColors.violet),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, fontWeight: FontWeight.w700, color: active ? Colors.white : AppColors.violet)),
          ],
        ),
      ),
    );
  }

  Widget _field(TextEditingController controller, String hint, IconData icon, {TextInputType? keyboardType, int maxLines = 1}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(fontFamily: 'Cairo', fontSize: 13.5, color: context.textColor),
      decoration: InputDecoration(hintText: hint, prefixIcon: Icon(icon, size: 20, color: AppColors.violet)),
    );
  }
}
