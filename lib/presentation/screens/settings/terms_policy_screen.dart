import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/language_provider.dart';
import '../../widgets/finance_ui.dart';

class TermsPolicyScreen extends StatelessWidget {
  const TermsPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEn = context.watch<LanguageProvider>().isEnglish;
    final title = isEn ? 'Terms & Policies' : 'Điều khoản & Chính sách';

    final sections = [
      _PolicySection(
        icon: Icons.privacy_tip_outlined,
        title: isEn ? 'Privacy commitment' : 'Cam kết bảo mật',
        bullets: isEn
            ? [
                'Your profile, wallets and transactions are only used inside the app experience.',
                'The app does not intentionally share personal finance data with third parties.',
                'You can update or remove visible profile information whenever needed.',
              ]
            : [
                'Thông tin hồ sơ, ví và giao dịch của bạn chỉ được dùng trong phạm vi trải nghiệm ứng dụng.',
                'Ứng dụng không chủ động chia sẻ dữ liệu tài chính cá nhân cho bên thứ ba.',
                'Bạn có thể cập nhật hoặc ẩn bớt thông tin hiển thị bất kỳ lúc nào.',
              ],
      ),
      _PolicySection(
        icon: Icons.rule_rounded,
        title: isEn ? 'Usage terms' : 'Điều khoản sử dụng',
        bullets: isEn
            ? [
                'Users are responsible for the information they enter into wallets, budgets and transactions.',
                'Local data may be available for testing, but each account should display its own wallet balance.',
                'You may sign out at any time and re-enter your information later.',
              ]
            : [
                'Người dùng chịu trách nhiệm với dữ liệu đã nhập vào ví, ngân sách và giao dịch.',
                'Dữ liệu mẫu có thể tồn tại để thử nghiệm, nhưng mỗi tài khoản phải hiển thị đúng thông tin riêng của tài khoản đó.',
                'Bạn có thể đăng xuất bất cứ lúc nào và đăng nhập lại sau.',
              ],
      ),
      _PolicySection(
        icon: Icons.security_outlined,
        title: isEn ? 'Account safety' : 'An toàn tài khoản',
        bullets: isEn
            ? [
                'Choose a strong password and do not share it with others.',
                'Review your profile and linked information regularly.',
                'Contact support immediately if you notice unusual behavior.',
              ]
            : [
                'Hãy đặt mật khẩu đủ mạnh và không chia sẻ cho người khác.',
                'Kiểm tra lại hồ sơ và thông tin liên kết định kỳ.',
                'Liên hệ hỗ trợ ngay khi phát hiện dấu hiệu bất thường.',
              ],
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          _PolicyHero(title: title, isEn: isEn),
          const SizedBox(height: 18),
          ...sections.map((section) => _PolicyTile(section: section)),
          const SizedBox(height: 18),
          FinanceCard(
            color: const Color(0xFFEFFAF5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isEn ? 'Last updated' : 'Cập nhật gần nhất', style: const TextStyle(fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(
                  isEn
                      ? 'This information page is designed for the course project and can be expanded when connecting a real backend.'
                      : 'Trang thông tin này đang được thiết kế cho bài tập dự án và có thể mở rộng thêm khi kết nối hệ thống thực tế.',
                  style: const TextStyle(color: kMuted, height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PolicySection {
  final IconData icon;
  final String title;
  final List<String> bullets;

  const _PolicySection({required this.icon, required this.title, required this.bullets});
}

class _PolicyTile extends StatelessWidget {
  final _PolicySection section;
  const _PolicyTile({required this.section});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [kCardShadow],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          leading: CategoryIconBubble(icon: section.icon, color: kPrimary, size: 48),
          title: Text(section.title, style: const TextStyle(fontWeight: FontWeight.w900)),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 16),
          children: section.bullets
              .map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: Icon(Icons.check_circle_rounded, size: 16, color: kPrimary),
                      ),
                      const SizedBox(width: 10),
                      Expanded(child: Text(item, style: const TextStyle(color: kMuted, height: 1.4))),
                    ],
                  ),
                ),
              )
              .toList(),
        ),
      ),
    );
  }
}

class _PolicyHero extends StatelessWidget {
  final String title;
  final bool isEn;
  const _PolicyHero({required this.title, required this.isEn});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF007A55), Color(0xFF14C791)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [BoxShadow(color: Color(0x22009666), blurRadius: 22, offset: Offset(0, 12))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 74,
            height: 74,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(Icons.gpp_good_outlined, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(
            isEn
                ? 'Clear information about how the app handles your data and how users should use the application responsibly.'
                : 'Thông tin rõ ràng về cách ứng dụng quản lý dữ liệu và những nguyên tắc sử dụng dành cho người dùng.',
            style: const TextStyle(color: Colors.white70, height: 1.45),
          ),
        ],
      ),
    );
  }
}
