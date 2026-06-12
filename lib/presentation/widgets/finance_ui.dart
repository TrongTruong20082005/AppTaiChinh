import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/data.dart';
import '../providers/app_provider.dart';
import '../utils/app_formatters.dart';
import '../utils/app_text.dart';

const kPrimary = Color(0xFF009966);
const kPrimaryDark = Color(0xFF006B4A);
const kMint = Color(0xFFE9FFF6);
const kBg = Color(0xFFF6F8FA);
const kText = Color(0xFF1F2933);
const kMuted = Color(0xFF6B7280);
const kDanger = Color(0xFFE53935);
const kCardShadow = BoxShadow(
  color: Color(0x12000000),
  blurRadius: 22,
  offset: Offset(0, 10),
);

class FinanceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final VoidCallback? onTap;

  const FinanceCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
    this.radius = 24,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [kCardShadow],
      ),
      child: child,
    );
    if (onTap == null) return box;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: box,
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  final String? action;
  final VoidCallback? onTap;

  const SectionHeader({super.key, required this.title, this.action, this.onTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            AppText.tr(context, title),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: kText),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            style: TextButton.styleFrom(foregroundColor: kPrimary, padding: EdgeInsets.zero),
            child: Text(AppText.tr(context, action!), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
          ),
      ],
    );
  }
}

class HeaderTitle extends StatelessWidget {
  final String title;
  final bool showBell;
  final VoidCallback? onBell;
  final VoidCallback? onProfileTap;

  const HeaderTitle({
    super.key,
    required this.title,
    this.showBell = true,
    this.onBell,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    final avatarPath = context.watch<AppProvider>().currentUser?.avatarUrl ?? '';
    final profile = Row(
      children: [
        _HeaderAvatar(pathOrUrl: avatarPath),
        const SizedBox(width: 9),
        Flexible(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimary),
          ),
        ),
      ],
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 6),
      child: Row(
        children: [
          Expanded(
            child: onProfileTap == null
                ? profile
                : InkWell(
                    onTap: onProfileTap,
                    borderRadius: BorderRadius.circular(22),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: profile,
                    ),
                  ),
          ),
          if (showBell)
            IconButton(
              onPressed: onBell,
              icon: const Icon(Icons.notifications_none_rounded, size: 22),
            ),
        ],
      ),
    );
  }
}


class _HeaderAvatar extends StatelessWidget {
  final String pathOrUrl;

  const _HeaderAvatar({required this.pathOrUrl});

  @override
  Widget build(BuildContext context) {
    Widget child = const Icon(Icons.person, color: kPrimary, size: 18);
    if (pathOrUrl.isNotEmpty) {
      final file = File(pathOrUrl);
      if (file.existsSync()) {
        child = Image.file(file, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person, color: kPrimary, size: 18));
      } else if (pathOrUrl.startsWith('http://') || pathOrUrl.startsWith('https://')) {
        child = Image.network(pathOrUrl, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const Icon(Icons.person, color: kPrimary, size: 18));
      }
    }

    return Container(
      width: 34,
      height: 34,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFE7F8F1)),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

class BalanceHeroCard extends StatelessWidget {
  final String label;
  final double amount;
  final String? footer;
  final Widget? trailing;
  final bool showGraph;

  const BalanceHeroCard({
    super.key,
    required this.label,
    required this.amount,
    this.footer,
    this.trailing,
    this.showGraph = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF006B4A), Color(0xFF16C993)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [BoxShadow(color: Color(0x26009666), blurRadius: 24, offset: Offset(0, 13))],
      ),
      child: Stack(
        children: [
          if (showGraph)
            Positioned.fill(
              child: Opacity(
                opacity: 0.72,
                child: CustomPaint(painter: _MiniGraphPainter()),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(AppText.tr(context, label), style: const TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600))),
                  if (trailing != null) trailing!,
                ],
              ),
              const SizedBox(height: 8),
              Text(
                AppFormatters.money(amount),
                style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.7),
              ),
              if (footer != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(color: Colors.white.withOpacity(0.13), borderRadius: BorderRadius.circular(30)),
                  child: Text(AppText.tr(context, footer!), style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class MoneyPill extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final IconData icon;

  const MoneyPill({super.key, required this.title, required this.amount, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.all(15),
      child: Row(
        children: [
          Icon(icon, color: color, size: 17),
          const SizedBox(width: 6),
          Expanded(child: Text(AppText.tr(context, title).toUpperCase(), style: const TextStyle(color: kMuted, fontSize: 10, fontWeight: FontWeight.w900))),
          const SizedBox(width: 4),
          Text(AppFormatters.money(amount), style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13)),
        ],
      ),
    );
  }
}

class CategoryIconBubble extends StatelessWidget {
  final CategoryModel? category;
  final IconData? icon;
  final Color? color;
  final double size;

  const CategoryIconBubble({super.key, this.category, this.icon, this.color, this.size = 44});

  @override
  Widget build(BuildContext context) {
    final c = color ?? AppFormatters.colorFromHex(category?.color ?? '#009966');
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: c.withOpacity(0.12), borderRadius: BorderRadius.circular(size * 0.36)),
      child: Icon(icon ?? AppFormatters.categoryIcon(category?.icon), color: c, size: size * 0.46),
    );
  }
}

class EmptyState extends StatelessWidget {
  final IconData icon;
  final String message;

  const EmptyState({super.key, required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      child: Row(
        children: [
          const CategoryIconBubble(icon: Icons.info_outline_rounded),
          const SizedBox(width: 12),
          Expanded(child: Text(AppText.tr(context, message), style: const TextStyle(color: kMuted))),
        ],
      ),
    );
  }
}

class _MiniGraphPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withOpacity(0.12)
      ..strokeWidth = 1;
    for (var i = 1; i < 4; i++) {
      final y = size.height * i / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final paint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(6, size.height * 0.78)
      ..cubicTo(size.width * 0.20, size.height * 0.35, size.width * 0.34, size.height * 0.82, size.width * 0.48, size.height * 0.45)
      ..cubicTo(size.width * 0.62, size.height * 0.07, size.width * 0.72, size.height * 0.9, size.width - 8, size.height * 0.28);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
