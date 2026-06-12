import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/app_provider.dart';
import '../../widgets/custom_button.dart';
import '../dashboard/dashboard_screen.dart';

class SetupCompleteScreen extends StatelessWidget {
  const SetupCompleteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        title: Text('Hoàn tất thiết lập', style: TextStyle(color: primary, fontWeight: FontWeight.w900)),
        actions: const [Padding(padding: EdgeInsets.only(right: 18), child: CircleAvatar(radius: 16, child: Icon(Icons.person, size: 16)))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(26, 24, 26, 24),
          children: [
            const SizedBox(height: 12),
            Center(
              child: SizedBox(
                height: 188,
                width: 220,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 4,
                      bottom: 12,
                      child: Transform.rotate(
                        angle: -0.07,
                        child: Container(
                          width: 160,
                          height: 132,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 24, offset: const Offset(0, 12))]),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: Container(decoration: BoxDecoration(color: const Color(0xFF102A36), borderRadius: BorderRadius.circular(14)), child: const Center(child: Icon(Icons.show_chart_rounded, color: Color(0xFF00C896), size: 34)))),
                              const SizedBox(height: 12),
                              Container(width: 78, height: 8, decoration: BoxDecoration(color: const Color(0xFFE4EFEA), borderRadius: BorderRadius.circular(99))),
                              const SizedBox(height: 8),
                              Container(width: 118, height: 8, decoration: BoxDecoration(color: const Color(0xFFE4EFEA), borderRadius: BorderRadius.circular(99))),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Transform.rotate(
                        angle: 0.10,
                        child: Container(
                          width: 122,
                          height: 112,
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 18, offset: const Offset(0, 9))]),
                          child: Container(
                            margin: const EdgeInsets.all(10),
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: const LinearGradient(colors: [Color(0xFF1F3A2E), Color(0xFFD7A22E)])),
                            child: const Icon(Icons.savings_rounded, color: Colors.white, size: 42),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 78,
                      top: 88,
                      child: Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(color: primary, shape: BoxShape.circle, boxShadow: [BoxShadow(color: primary.withOpacity(0.32), blurRadius: 22, offset: const Offset(0, 12))]),
                        child: const Icon(Icons.check_circle, color: Color(0xFF005E44), size: 30),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 44),
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: const TextStyle(color: Color(0xFF172026), fontSize: 28, fontWeight: FontWeight.w900, height: 1.22, letterSpacing: -0.4),
                children: [
                  const TextSpan(text: 'Tuyệt vời!\n'),
                  TextSpan(text: 'Bạn đã sẵn sàng', style: TextStyle(color: primary)),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text('Tất cả cài đặt đã hoàn tất. Cùng khám phá cách quản lý tài chính thông minh nhất.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF4B5563), height: 1.55, fontSize: 15)),
            const SizedBox(height: 42),
            Row(
              children: const [
                Expanded(child: _FeaturePill(icon: Icons.shield_outlined, title: 'Bảo mật cao')),
                SizedBox(width: 14),
                Expanded(child: _FeaturePill(icon: Icons.speed_rounded, title: 'Xử lý nhanh')),
              ],
            ),
            const SizedBox(height: 46),
            CustomButton(
              text: 'Bắt đầu quản lý ngay',
              icon: Icons.arrow_forward_rounded,
              onPressed: () async {
                await context.read<AppProvider>().loadHomeData();
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const DashboardScreen()),
                  (_) => false,
                );
              },
            ),
            const SizedBox(height: 26),
            const Text('Nhóm 11 • Phiên bản 2.0.4', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}

class _FeaturePill extends StatelessWidget {
  final IconData icon;
  final String title;

  const _FeaturePill({required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      height: 68,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Icon(icon, color: primary, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 12))),
        ],
      ),
    );
  }
}
