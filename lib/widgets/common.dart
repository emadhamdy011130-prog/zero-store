import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import '../l10n.dart';
import '../theme.dart';

/// ZerO brand mark: a gradient ring (zero) fused with a geometric Z.
class ZeroMarkPainter extends CustomPainter {
  final bool onGradient;
  ZeroMarkPainter({this.onGradient = false});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final c = Offset(w / 2, w / 2);
    final ringRect = Rect.fromCircle(center: c, radius: w * 0.40);
    final ringStroke = w * 0.11;
    final shader = const LinearGradient(
      colors: [Color(0xFF7C5CFF), Color(0xFF4F7CFF), Color(0xFF2EE6A6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromLTWH(0, 0, w, w));

    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = ringStroke
      ..strokeCap = StrokeCap.round
      ..shader = onGradient ? null : shader
      ..color = onGradient ? Colors.white : Colors.transparent;
    canvas.drawArc(ringRect, -math.pi * 0.32, math.pi * 1.72, false, ringPaint);

    // Small mint accent dot on the ring gap.
    final dotPaint = Paint()..color = onGradient ? AppColors.mint : AppColors.mint;
    canvas.drawCircle(Offset(c.dx + w * 0.33, c.dy - w * 0.22), w * 0.055, dotPaint);

    // Z shape inside the ring.
    final zPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.095
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = onGradient ? null : shader
      ..color = onGradient ? Colors.white : Colors.transparent;
    final path = Path()
      ..moveTo(c.dx - w * 0.16, c.dy - w * 0.16)
      ..lineTo(c.dx + w * 0.16, c.dy - w * 0.16)
      ..lineTo(c.dx - w * 0.16, c.dy + w * 0.16)
      ..lineTo(c.dx + w * 0.16, c.dy + w * 0.16);
    canvas.drawPath(path, zPaint);
  }

  @override
  bool shouldRepaint(covariant ZeroMarkPainter oldDelegate) => oldDelegate.onGradient != onGradient;
}

class ZeroMark extends StatelessWidget {
  final double size;
  final bool onGradient;
  const ZeroMark({super.key, this.size = 40, this.onGradient = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(width: size, height: size, child: CustomPaint(painter: ZeroMarkPainter(onGradient: onGradient)));
  }
}

class ZeroWordmark extends StatelessWidget {
  final double size;
  final bool onGradient;
  final Color? color;
  const ZeroWordmark({super.key, this.size = 34, this.onGradient = false, this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ZeroMark(size: size * 1.25, onGradient: onGradient),
        const SizedBox(width: 8),
        Text(
          'ZerO',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: size,
            fontWeight: FontWeight.w900,
            height: 1.1,
            letterSpacing: -0.5,
            color: color ?? (onGradient ? Colors.white : context.textColor),
          ),
        ),
      ],
    );
  }
}

String money(BuildContext context, num value) => '${formatNum(value)} ${L.t(context, 'currency')}';

void showSnack(BuildContext context, String message, {IconData? icon}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      duration: const Duration(milliseconds: 1800),
      content: Row(
        children: [
          if (icon != null) ...[Icon(icon, color: AppColors.mint, size: 18), const SizedBox(width: 8)],
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final Gradient? gradient;
  final Color? color;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 24,
    this.onTap,
    this.gradient,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    final content = Container(
      decoration: BoxDecoration(
        gradient: gradient,
        color: gradient == null ? (color ?? context.glass) : null,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: gradient != null ? Colors.white.withOpacity(0.18) : (isDark ? Colors.white.withOpacity(0.08) : Colors.white.withOpacity(0.9)),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: gradient != null ? AppColors.violet.withOpacity(0.25) : const Color(0xFF2B1B75).withOpacity(isDark ? 0.25 : 0.07),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(radius),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(radius),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
    if (gradient != null || color != null) return content;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: content,
      ),
    );
  }
}

class GradientButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Gradient? gradient;
  final IconData? icon;
  final double height;
  final double radius;
  final bool loading;

  const GradientButton({
    super.key,
    required this.label,
    this.onPressed,
    this.gradient,
    this.icon,
    this.height = 56,
    this.radius = 20,
    this.loading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: gradient ?? AppColors.gradViolet,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: enabled
              ? [BoxShadow(color: (gradient == null ? AppColors.violet : AppColors.mintDeep).withOpacity(0.32), blurRadius: 18, offset: const Offset(0, 8))]
              : null,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(radius),
          child: InkWell(
            onTap: enabled ? onPressed : null,
            borderRadius: BorderRadius.circular(radius),
            child: Center(
              child: loading
                  ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (icon != null) ...[Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 8)],
                        Flexible(
                          child: Text(
                            label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15, fontFamily: 'Cairo'),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class SoftButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color? color;
  final double height;

  const SoftButton({super.key, required this.label, this.onPressed, this.icon, this.color, this.height = 52});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppColors.violet;
    return SizedBox(
      height: height,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 19, color: c),
        label: Text(label, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 14, color: c)),
        style: OutlinedButton.styleFrom(
          backgroundColor: c.withOpacity(context.isDark ? 0.16 : 0.08),
          side: BorderSide(color: c.withOpacity(0.25)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          padding: const EdgeInsets.symmetric(horizontal: 16),
        ),
      ),
    );
  }
}

class AppTopBar extends StatelessWidget {
  final String title;
  final List<Widget> actions;
  final bool showBack;
  const AppTopBar({super.key, required this.title, this.actions = const [], this.showBack = true});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Row(
          children: [
            if (showBack)
              _RoundIconButton(icon: Icons.arrow_back_ios_new_rounded, size: 44, onTap: () => Navigator.of(context).maybePop())
            else
              const SizedBox(width: 4),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800, color: context.textColor),
              ),
            ),
            ...actions,
          ],
        ),
      ),
    );
  }
}

class _RoundIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  const _RoundIconButton({required this.icon, this.onTap, this.size = 44});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.card,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: 19, color: context.textColor),
        ),
      ),
    );
  }
}

class CircleIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final Color? background;
  final Color? iconColor;
  const CircleIconButton({super.key, required this.icon, this.onTap, this.size = 44, this.background, this.iconColor});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: background ?? context.card,
      shape: const CircleBorder(),
      elevation: background == null ? 0 : 2,
      shadowColor: Colors.black26,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.44, color: iconColor ?? context.textColor),
        ),
      ),
    );
  }
}

class RatingStars extends StatelessWidget {
  final double rating;
  final double size;
  final int? count;
  const RatingStars({super.key, required this.rating, this.size = 14, this.count});

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      final filled = rating >= i - 0.25;
      children.add(Icon(filled ? Icons.star_rounded : Icons.star_outline_rounded, size: size, color: filled ? AppColors.amber : context.subText.withOpacity(0.5)));
    }
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ...children,
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: TextStyle(fontSize: size * 0.85, fontWeight: FontWeight.w700, color: context.textColor, fontFamily: 'Cairo')),
        if (count != null) ...[
          const SizedBox(width: 3),
          Text('($count)', style: TextStyle(fontSize: size * 0.8, color: context.subText, fontFamily: 'Cairo')),
        ],
      ],
    );
  }
}

class PriceRow extends StatelessWidget {
  final double price;
  final double? oldPrice;
  final double priceSize;

  const PriceRow({super.key, required this.price, this.oldPrice, this.priceSize = 16});

  @override
  Widget build(BuildContext context) {
    final hasOld = oldPrice != null && oldPrice! > price;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 6,
      runSpacing: 2,
      children: [
        Text(
          money(context, price),
          style: TextStyle(fontFamily: 'Cairo', fontSize: priceSize, fontWeight: FontWeight.w800, color: context.textColor),
        ),
        if (hasOld)
          Text(
            money(context, oldPrice!),
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: priceSize * 0.72,
              fontWeight: FontWeight.w600,
              color: context.subText,
              decoration: TextDecoration.lineThrough,
            ),
          ),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  const SectionHeader({super.key, required this.title, this.subtitle, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800, color: context.textColor)),
              if (subtitle != null)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(subtitle!, style: TextStyle(fontFamily: 'Cairo', fontSize: 12, color: context.subText)),
                ),
            ],
          ),
        ),
        if (actionLabel != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.violet,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              minimumSize: const Size(48, 48),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(actionLabel!, style: const TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.violet)),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_forward_ios_rounded, size: 12, color: AppColors.violet),
              ],
            ),
          ),
      ],
    );
  }
}

class QuantityStepper extends StatelessWidget {
  final int qty;
  final ValueChanged<int> onChanged;
  final int min;
  const QuantityStepper({super.key, required this.qty, required this.onChanged, this.min = 1});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: context.softViolet, borderRadius: BorderRadius.circular(16)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepBtn(icon: Icons.remove_rounded, onTap: qty > min ? () => onChanged(qty - 1) : null),
          SizedBox(
            width: 32,
            child: Text('$qty', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontWeight: FontWeight.w800, fontSize: 15, color: context.textColor)),
          ),
          _StepBtn(icon: Icons.add_rounded, onTap: () => onChanged(qty + 1)),
        ],
      ),
    );
  }
}

class _StepBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  const _StepBtn({required this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 42,
        height: 42,
        child: Icon(icon, size: 18, color: onTap == null ? context.subText.withOpacity(0.4) : context.textColor),
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? action;
  const EmptyState({super.key, required this.icon, required this.title, required this.subtitle, this.action});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(gradient: AppColors.gradViolet, shape: BoxShape.circle, boxShadow: [BoxShadow(color: AppColors.violet.withOpacity(0.25), blurRadius: 30, offset: const Offset(0, 12))]),
              child: Icon(icon, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 20),
            Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 19, fontWeight: FontWeight.w800, color: context.textColor)),
            const SizedBox(height: 8),
            Text(subtitle, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: context.subText, height: 1.6)),
            if (action != null) ...[const SizedBox(height: 20), action!],
          ],
        ),
      ),
    );
  }
}

class TotalsSummary extends StatelessWidget {
  final double subtotal;
  final double discount;
  final double shipping;
  final double tax;
  final double total;
  final String? coupon;
  const TotalsSummary({
    super.key,
    required this.subtotal,
    required this.discount,
    required this.shipping,
    required this.tax,
    required this.total,
    this.coupon,
  });

  Widget _row(BuildContext context, String label, String value, {Color? valueColor, bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Expanded(child: Text(label, style: TextStyle(fontFamily: 'Cairo', fontSize: 13, color: bold ? context.textColor : context.subText, fontWeight: bold ? FontWeight.w800 : FontWeight.w500))),
          Text(value, style: TextStyle(fontFamily: 'Cairo', fontSize: bold ? 17 : 13.5, color: valueColor ?? context.textColor, fontWeight: bold ? FontWeight.w900 : FontWeight.w700)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _row(context, L.t(context, 'subtotal'), money(context, subtotal)),
        if (discount > 0) _row(context, '${L.t(context, 'discount')}${coupon != null ? ' ($coupon)' : ''}', '- ${money(context, discount)}', valueColor: AppColors.mintDeep),
        _row(context, L.t(context, 'shipping'), shipping <= 0 ? L.t(context, 'free') : money(context, shipping), valueColor: shipping <= 0 ? AppColors.mintDeep : null),
        _row(context, L.t(context, 'tax'), money(context, tax)),
        Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Divider(color: context.line, height: 1)),
        _row(context, L.t(context, 'total'), money(context, total), bold: true, valueColor: AppColors.violet),
      ],
    );
  }
}
