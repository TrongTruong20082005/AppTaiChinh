import 'package:flutter/material.dart';

import '../../widgets/custom_button.dart';
import 'login_screen.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
          children: [
            const SizedBox(height: 8),
            Container(
              height: 250,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  colors: [Color(0xFF172A36), Color(0xFF395B68)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.12),
                    blurRadius: 22,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: CustomPaint(painter: _FinanceHeroPainter()),
                    ),
                  ),
                  Positioned(
                    left: 28,
                    top: 42,
                    child: _MiniMetric(icon: Icons.show_chart, label: 'BUDGET'),
                  ),
                  Positioned(
                    right: 26,
                    top: 60,
                    child: _MiniMetric(icon: Icons.pie_chart, label: 'FINANCE\nMANAGEMENT'),
                  ),
                  Positioned(
                    right: 22,
                    bottom: 22,
                    child: Container(
                      width: 140,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.12),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Row(
                            children: [
                              Icon(Icons.circle, color: Color(0xFF00A878), size: 8),
                              SizedBox(width: 6),
                              Text('THỊNH VƯỢNG', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280), fontWeight: FontWeight.w800)),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text('+24.5%', style: TextStyle(color: Color(0xFF008C67), fontSize: 20, fontWeight: FontWeight.w900)),
                          Text('Tăng trưởng tháng này', style: TextStyle(fontSize: 9, color: Color(0xFF6B7280))),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 36),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF172026),
                  height: 1.2,
                ),
                children: [
                  const TextSpan(text: 'Chào mừng đến với\n'),
                  TextSpan(text: 'Nhóm 11', style: TextStyle(color: primary)),
                ],
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Quản lý tài chính cá nhân thông minh và dễ dàng. Khám phá cách mới để làm chủ tương lai tiền tệ của bạn.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF4B5563), height: 1.6, fontSize: 15),
            ),
            const SizedBox(height: 30),
            Row(
              children: const [
                Expanded(
                  child: _BenefitCard(
                    icon: Icons.auto_graph_rounded,
                    title: 'Phân tích',
                    subtitle: 'Theo dõi chi tiêu',
                  ),
                ),
                SizedBox(width: 14),
                Expanded(
                  child: _BenefitCard(
                    icon: Icons.savings_outlined,
                    title: 'Tiết kiệm',
                    subtitle: 'Tối ưu nguồn vốn',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 38),
            CustomButton(
              text: 'Bắt đầu ngay',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                );
              },
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text('Đã có tài khoản? ', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                    );
                  },
                  child: Text('Đăng nhập', style: TextStyle(color: primary, fontSize: 12, fontWeight: FontWeight.w900)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _BenefitCard({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF9),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(icon, color: primary, size: 26),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
          const SizedBox(height: 3),
          Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final IconData icon;
  final String label;

  const _MiniMetric({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.16)),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white70, size: 17),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 9, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class _FinanceHeroPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.08)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (var i = 0; i < 6; i++) {
      final y = 42.0 + i * 28;
      canvas.drawLine(Offset(22, y), Offset(size.width - 22, y), paint);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF00D39A).withOpacity(0.65)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path()
      ..moveTo(36, size.height - 62)
      ..quadraticBezierTo(84, size.height - 92, 128, size.height - 74)
      ..quadraticBezierTo(178, size.height - 54, size.width - 46, 78);
    canvas.drawPath(path, linePaint);

    final circlePaint = Paint()..color = Colors.white.withOpacity(0.18);
    canvas.drawCircle(Offset(size.width * 0.54, size.height * 0.48), 32, circlePaint);
    canvas.drawCircle(Offset(size.width * 0.54, size.height * 0.48), 12, Paint()..color = Colors.white.withOpacity(0.9));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
