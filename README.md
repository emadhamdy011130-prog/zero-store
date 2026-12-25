<p align="center">
  <img src="assets/logo/logo_wordmark.svg" alt="ZerO Store" width="720" />
</p>

<p align="center">
  <b>ZerO Store</b> — متجر إلكتروني عربي احترافي يعمل بالكامل بدون إنترنت • A complete offline-first Arabic e-commerce app built with Flutter.
</p>

<p align="center">
  <a href="https://github.com/emadhamdy011130-prog/zero-store/releases/latest"><img alt="Download APK" src="https://img.shields.io/badge/Download-APK%20v1.0.0-6C4CF1?style=for-the-badge&logo=android&logoColor=white" /></a>
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.24-4F7CFF?style=for-the-badge&logo=flutter&logoColor=white" />
  <img alt="License" src="https://img.shields.io/badge/License-MIT-2EE6A6?style=for-the-badge" />
</p>

---

## 📥 تحميل التطبيق / Download

- **أحدث إصدار (APK):** [github.com/emadhamdy011130-prog/zero-store/releases/latest](https://github.com/emadhamdy011130-prog/zero-store/releases/latest)
- **ملف مباشر:** [ZerO-v1.0.0.apk](https://github.com/emadhamdy011130-prog/zero-store/releases/download/v1.0.0/ZerO-v1.0.0.apk)

> اسم التطبيق على الجهاز: **ZerO** — اسم الحزمة: `com.zero.store`
> الإصدار الأول موقّع بمفتاح **Debug** ليعمل على أي موبايل أندرويد مباشرة (فعّل «تثبيت من مصادر غير معروفة»).

---

## 🇪🇬 نظرة عامة (العربية)

**ZerO** متجر إلكتروني متكامل لعماد، مبني بـ **Flutter**، بواجهة عربية RTL أساسية (مع تبديل كامل للإنجليزية)، وتخزين محلي 100% على الجهاز (SharedPreferences) فلا يحتاج إنترنت بعد التثبيت.

### المزايا
| القسم | التفاصيل |
|---|---|
| البداية | شاشة Splash متحركة بالهوية، ثم Onboarding من 3 شرائح |
| الحساب | تسجيل دخول / إنشاء حساب محلي بالكامل، وتصفّح كزائر |
| الرئيسية | بانر متحرك (3 بانرات: رياضي أخضر، وصل حديثاً بنفسجي، بطاقة ZerO أزرق)، تصنيفات، Top Picks، وصل حديثاً، الأكثر مبيعاً، بحث فوري، مفضلة |
| المتجر والبحث | بحث لحظي، فلترة بالتصنيف والسعر، ترتيب (الأحدث/الأكثر مبيعاً/الأعلى تقييماً/السعر) |
| تفاصيل المنتج | معرض صور (3 لقطات لكل منتج)، تقييم نجوم، وصف، اختيار لون ومقاس ونسخة، كمية، إضافة للسلة، منتجات مشابهة |
| السلة | تعديل الكمية، حذف، كوبونات خصم، حساب المجموع الفرعي والخصم والشحن والضريبة (14%) والإجمالي |
| الدفع | عنوان التوصيل (مع عناوين محفوظة)، الدفع عند الاستلام، بطاقة شكلية تجريبية، تأكيد الطلب |
| الطلبات | سجل الطلبات وتتبع مباشر بأربع حالات: تم التأكيد ← جاري التجهيز ← تم الشحن ← تم التوصيل |
| الحساب | كارت بنفسجي متدرج، إنفاق الشهر بشريط تقدم ودائرة نسبة، إحصائيات، آخر المعاملات (قائمة داكنة)، الملف الشخصي، العناوين، المفضلة، الإعدادات (لغة/وضع ليلي/إشعارات)، تسجيل خروج |
| البيانات | 12 منتجاً واقعياً (سماعات، ساعات، أحذية، إكسسوارات، ملابس) بأسعار بالجنيه المصري وصور محلية |

### الهوية البصرية
- كروت كبيرة بحواف دائرية (24–30px) و**glassmorphism** خفيف بظل ناعم.
- تدرجات بنفسجي/أزرق بنفسجي مع لمسات أخضر نعناعي، وخلفيات فاتحة ناعمة.
- شريط سفلي عائم منفصل (floating detached) بـ 5 عناصر، زر سلة دائري بارز في المنتصف مع شارة عدد، وتمييز pill للحالة النشطة، ومساحات لمس ≥ 48×48.
- خط **Cairo** للعربية والإنجليزية، ودعم وضع ليلي كامل.

### اللوجو
حلقة/صفر متدرجة مدمجة مع حرف **Z** ولمسة نعناعية:

<p align="center">
  <img src="assets/logo/logo.svg" alt="ZerO mark" width="120" />
  <img src="assets/logo/logo_mark.svg" alt="ZerO mark transparent" width="120" />
  <img src="assets/logo/logo_wordmark.svg" alt="ZerO wordmark" width="420" />
</p>

- `assets/logo/logo.svg` — أيقونة التطبيق (adaptive icon + splash).
- `assets/logo/logo_mark.svg` — العلامة بخلفية شفافة.
- `assets/logo/logo_wordmark.svg` — الشعار بالاسم `ZerO` + وسم المتجر.

### كوبونات وبطاقة تجريبية
| الكود | التأثير |
|---|---|
| `ZERO10` | خصم 10% |
| `WELCOME15` | خصم 15% |
| `FREESHIP` | شحن مجاني |

- الشحن مجاني تلقائياً للطلبات فوق **1,500 ج.م**، وغير ذلك 60 ج.م.
- البطاقة التجريبية: `4242 4242 4242 4242` — تاريخ مستقبلي مثل `12/28` — CVV `123`.
- ⚠️ **لا توجد أي مفاتيح أو أسرار أو دفع حقيقي داخل التطبيق.** الدفع شكلي للتجربة فقط.

### طريقة التشغيل محلياً
```bash
# 1) تجهيز الصور والخط والأيقونات (مرة واحدة، تحتاج Python + Pillow)
python3 -m pip install pillow
python3 tool/prepare_assets.py

# 2) اعتماديات Flutter
flutter pub get

# 3) تشغيل / فحص / اختبارات / بناء
flutter run
flutter analyze
flutter test
flutter build apk --release --build-name=1.0.0 --build-number=1
```
> ملفات الصور والخط وأيقونات PNG مُولّدة وقت البناء عبر `tool/prepare_assets.py` (ومُستثناة من Git) ليبقى المستودع خفيفاً؛ التطبيق النهائي يعمل بدون إنترنت لأن كل الملفات مضمّنة داخل الـ APK.

### بناء الـ APK تلقائياً
يوجد Workflow جاهز في `.github/workflows/build-apk.yml`:
- يعمل عند كل Push على `main` أو يدوياً (Workflow Dispatch).
- يجهّز الأصول، يشغّل `flutter analyze` و`flutter test`، يبني APK بـ Release (توقيع Debug)، ثم ينشر/يحدّث **GitHub Release v1.0.0** مع الملف `ZerO-v1.0.0.apk`.

### هيكل المشروع
```
lib/
  main.dart                 نقطة البداية + MaterialApp + RTL/الوضع الليلي
  theme.dart                الألوان والتدرجات والثيم
  l10n.dart                 نصوص عربي/إنجليزي + تنسيق الأرقام
  models.dart               Product / CartItem / Order / Address / UserAccount
  state.dart                AppState (ChangeNotifier) + تخزين محلي + منطق السلة والطلبات
  data/products.dart        كتالوج 12 منتجاً + التصنيفات
  widgets/                  ZeroMark، ProductCard، ProductGrid، GlassCard، TotalsSummary...
  screens/                  Splash, Onboarding, Auth, RootShell, Home, Shop, ProductDetails,
                            Cart, Checkout, OrderSuccess, Orders, OrderDetails, Account,
                            Favorites, Addresses, Profile, Settings
assets/logo/                الشعارات SVG
tool/prepare_assets.py      تجهيز الصور/الخط/الأيقونات قبل البناء
test/widget_test.dart       اختبارات واجهة تغطي الرحلة الأساسية
.github/workflows/          بناء APK والنشر التلقائي
```

---

## 🇬🇧 Overview (English)

**ZerO** is a complete, offline-first e-commerce app for Android built with **Flutter**. Arabic RTL is the default UI with a full English switch. Everything (account, cart, favorites, orders, addresses, settings) is stored locally on the device — no backend, no internet needed after installation.

### Highlights
- Animated splash + 3-step onboarding; local login/register or guest browsing.
- Home with auto-playing banner carousel (green sports, violet new-arrivals, blue ZerO card), category shortcuts, Top Picks, New arrivals, Best sellers, and live search.
- Shop/Search with instant filtering by category and price plus sorting.
- Product details: 3-shot gallery, star ratings, description, color/size/version selection, quantity, add to cart, similar products.
- Cart with quantity controls, coupons, shipping, 14% VAT and total. Checkout with saved/new address, cash on delivery and a **demo-only** card form (no real payment, no keys).
- Orders with a live 4-step tracking timeline (Confirmed → Preparing → Shipped → Delivered).
- Account: violet gradient wallet-style card, monthly spending progress ring, analytics, dark-blue transactions list, profile, addresses, favorites, settings (language, dark mode, notifications), logout.
- 12 realistic products (audio, watches, shoes, accessories, clothing) priced in EGP with bundled local photos.
- Floating detached bottom navigation with 5 items, a raised center cart button with badge, pill active highlight and ≥48×48 touch targets.

### Build & run
```bash
python3 -m pip install pillow
python3 tool/prepare_assets.py     # downloads products/font, renders icons (idempotent)
flutter pub get
flutter analyze && flutter test
flutter build apk --release --build-name=1.0.0 --build-number=1
```
The GitHub Actions workflow builds and publishes `ZerO-v1.0.0.apk` to the **v1.0.0** GitHub Release on every push to `main`.

### Tech notes
- Flutter 3.24.5, Dart 3.5, `shared_preferences` for local persistence, Cairo font bundled.
- Only dependency beyond Flutter: `shared_preferences`.
- Release APK is debug-signed for sideloading in this first release.
- Assets are generated at build time (repo stays text-only); the APK itself is fully offline.
- Product photos: [Unsplash](https://unsplash.com) (free to use under the Unsplash License) and custom generated studio shots.

---

## 📄 License
[MIT](LICENSE) © 2026 Emad Hamdy — [emadhamdy011130-prog](https://github.com/emadhamdy011130-prog)

<p align="center">صُنع بحب لعماد 💜 — Crafted with love for Emad</p>
