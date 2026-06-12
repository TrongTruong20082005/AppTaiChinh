import 'package:flutter/material.dart';

import '../../widgets/custom_button.dart';
import 'initial_balance_screen.dart';

class DefaultWalletScreen extends StatelessWidget {
  const DefaultWalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFA),
      appBar: AppBar(
        leading: IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)),
        title: const Text('Tạo ví mặc định'),
        actions: [Padding(padding: const EdgeInsets.only(right: 18), child: Center(child: Text('Nhóm 11', style: TextStyle(color: primary, fontWeight: FontWeight.w900))))],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
          children: [
            const Text('Sẵn sàng bắt đầu', textAlign: TextAlign.center, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: -0.4)),
            const SizedBox(height: 10),
            const Text('Chúng tôi đã tạo sẵn một ví chính cho bạn. Bạn có thể chỉnh sửa tên hoặc biểu tượng sau.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF4B5563), height: 1.5)),
            const SizedBox(height: 34),
            Container(
              height: 180,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF00865E), Color(0xFF18C993)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(26),
                boxShadow: [BoxShadow(color: primary.withOpacity(0.24), blurRadius: 28, offset: const Offset(0, 16))],
              ),
              child: Stack(
                children: [
                  Positioned(right: -22, top: -34, child: Container(width: 128, height: 128, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.08)))),
                  Positioned(right: 24, bottom: 20, child: Row(children: [Container(width: 26, height: 26, decoration: BoxDecoration(color: Colors.white.withOpacity(0.18), shape: BoxShape.circle)), Container(width: 26, height: 26, decoration: BoxDecoration(color: Colors.white.withOpacity(0.14), shape: BoxShape.circle))])),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('TÀI KHOẢN MẶC ĐỊNH', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.2)),
                      const SizedBox(height: 8),
                      const Text('Ví chính', style: TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w900)),
                      const Spacer(),
                      const Text('SỐ DƯ BAN ĐẦU', style: TextStyle(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      const Text('0 đ', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                    ],
                  ),
                  Positioned(right: 16, top: 16, child: Container(width: 42, height: 42, decoration: BoxDecoration(color: Colors.white.withOpacity(0.2), shape: BoxShape.circle), child: const Icon(Icons.account_balance_wallet_rounded, color: Colors.white))),
                ],
              ),
            ),
            const SizedBox(height: 34),
            const _SecurityRow(icon: Icons.shield_outlined, title: 'Bảo mật tối đa', subtitle: 'Dữ liệu tài chính của bạn luôn được mã hóa an toàn.'),
            const SizedBox(height: 14),
            const _SecurityRow(icon: Icons.sync_rounded, title: 'Đồng bộ tức thì', subtitle: 'Theo dõi chi tiêu trên mọi thiết bị trong thời gian thực.'),
            const SizedBox(height: 44),
            CustomButton(
              text: 'Tiếp tục',
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InitialBalanceScreen())),
            ),
            const SizedBox(height: 18),
            const Text('Bằng việc nhấn tiếp tục, bạn đồng ý với Điều khoản & Chính sách của Nhóm 11.', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFF6B7280), fontSize: 11, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _SecurityRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _SecurityRow({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          Container(width: 38, height: 38, decoration: BoxDecoration(color: primary.withOpacity(0.1), shape: BoxShape.circle), child: Icon(icon, color: primary, size: 20)),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(subtitle, style: const TextStyle(color: Color(0xFF6B7280), height: 1.35, fontSize: 12))])),
        ],
      ),
    );
  }
}
