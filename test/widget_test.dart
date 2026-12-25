import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zero_store/main.dart';
import 'package:zero_store/state.dart';
import 'package:zero_store/widgets/common.dart';

Future<AppState> makeState(Map<String, Object> values) async {
  SharedPreferences.setMockInitialValues(values);
  final prefs = await SharedPreferences.getInstance();
  final state = AppState();
  await state.init(prefs);
  return state;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Splash opens onboarding for a new user', (tester) async {
    final state = await makeState({});
    await tester.pumpWidget(ZeroApp(state: state));
    expect(find.text('ZerO'), findsWidgets);
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('تخطي'), findsOneWidget);
    expect(find.text('التالي'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Guest can browse home, open product, add to cart and visit tabs', (tester) async {
    final state = await makeState({'zero_store_state_v1': '{"onboarded":true,"guest":true}'});
    await tester.pumpWidget(ZeroApp(state: state));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.text('Top Picks'), findsOneWidget);

    // Scroll down to the first product card and open it.
    await tester.drag(find.byType(ListView).first, const Offset(0, -420));
    await tester.pump();
    expect(find.textContaining('AirPods'), findsWidgets);
    await tester.tap(find.textContaining('AirPods').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.textContaining('أضف للسلة'), findsOneWidget);

    // Add to cart from the product details bottom bar.
    await tester.tap(find.textContaining('أضف للسلة'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.cartCount, 1);

    // Go back to home.
    await tester.tap(find.byIcon(Icons.arrow_back_ios_new_rounded).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    // Account tab.
    await tester.tap(find.text('حسابي'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('إنفاق هذا الشهر'), findsOneWidget);

    // Orders tab.
    await tester.tap(find.text('طلباتي'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('لا توجد طلبات بعد'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Cart, coupon, checkout and order tracking work end to end', (tester) async {
    final state = await makeState({'zero_store_state_v1': '{"onboarded":true,"guest":true}'});
    state.addToCart(productId: 'p1', size: '', version: 'AirPods Pro 2', qty: 2);
    state.applyCoupon('ZERO10');
    expect(state.discount, greaterThan(0));

    await tester.pumpWidget(ZeroApp(state: state));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 600));

    // Open cart from the floating navigation center button.
    await tester.tap(find.byIcon(Icons.shopping_bag_outlined).first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.textContaining('إتمام الطلب'), findsOneWidget);

    await tester.ensureVisible(find.textContaining('إتمام الطلب').first);
    await tester.pump();
    await tester.tap(find.textContaining('إتمام الطلب').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('عنوان التوصيل'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.enterText(find.widgetWithText(TextField, 'الاسم الكامل'), 'عماد حمدي');
    await tester.enterText(find.widgetWithText(TextField, 'رقم الهاتف'), '01012345678');
    await tester.enterText(find.widgetWithText(TextField, 'الشارع، رقم العمارة، الدور، الشقة...'), 'شارع النيل، عمارة 5، الدور 2');
    await tester.pump();

    await tester.tap(find.text('تأكيد الطلب'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('تم تأكيد طلبك!'), findsOneWidget);
    expect(state.orders.length, 1);
    expect(state.cart, isEmpty);
    expect(state.addresses.length, 1);

    await tester.tap(find.text('تتبع الطلب'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(find.text('تتبع الطلب'), findsOneWidget);
    expect(find.text('تم التأكيد'), findsWidgets);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Local account register, login and language switch work', (tester) async {
    final state = await makeState({'zero_store_state_v1': '{"onboarded":true}'});
    await tester.pumpWidget(ZeroApp(state: state));
    await tester.pump(const Duration(seconds: 3));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('إنشاء حساب'), findsWidgets);

    await tester.enterText(find.widgetWithText(TextField, 'الاسم الكامل'), 'Emad Hamdy');
    await tester.enterText(find.widgetWithText(TextField, 'البريد الإلكتروني'), 'emad@zero.store');
    await tester.enterText(find.widgetWithText(TextField, 'رقم الهاتف'), '01012345678');
    await tester.enterText(find.widgetWithText(TextField, 'كلمة المرور'), '123456');
    await tester.enterText(find.widgetWithText(TextField, 'تأكيد كلمة المرور'), '123456');
    await tester.pump();

    final submit = find.widgetWithText(GradientButton, 'إنشاء حساب');
    await tester.ensureVisible(submit);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(submit);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    expect(state.user, isNotNull);
    expect(state.user!.email, 'emad@zero.store');

    state.setLanguage('en');
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Top Picks'), findsOneWidget);

    state.setDark(true);
    await tester.pump(const Duration(milliseconds: 300));
    expect(state.dark, isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
