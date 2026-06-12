import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/language_provider.dart';
import '../../widgets/finance_ui.dart';

class SupportCenterScreen extends StatelessWidget {
  const SupportCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isEn = context.watch<LanguageProvider>().isEnglish;
    final title = isEn ? 'Support Center' : 'Liên hệ hỗ trợ';

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          _SupportHero(
            title: title,
            description: isEn
                ? 'Reach us for account issues, payment questions, or guidance while using the app.'
                : 'Kênh hỗ trợ dành cho các vấn đề về tài khoản, thanh toán và hướng dẫn sử dụng ứng dụng.',
          ),
          const SizedBox(height: 18),
          SectionHeader(title: isEn ? 'Contact channels' : 'Kênh liên hệ'),
          const SizedBox(height: 10),
          _SupportCard(
            icon: Icons.email_outlined,
            title: 'Email',
            value: 'support@nhom11.app',
            subtitle: isEn ? 'Average response within 24 hours' : 'Phản hồi trung bình trong vòng 24 giờ',
          ),
          _SupportCard(
            icon: Icons.phone_in_talk_rounded,
            title: isEn ? 'Hotline' : 'Hotline',
            value: '1900 1111',
            subtitle: isEn ? 'Available on weekdays' : 'Sẵn sàng hỗ trợ trong giờ hành chính',
          ),
          _SupportCard(
            icon: Icons.schedule_rounded,
            title: isEn ? 'Working hours' : 'Thời gian hỗ trợ',
            value: isEn ? '08:00 - 17:00 (Mon - Fri)' : '08:00 - 17:00 (Thứ 2 - Thứ 6)',
            subtitle: isEn ? 'Closed on public holidays' : 'Tạm nghỉ vào ngày lễ',
          ),
          const SizedBox(height: 18),
          SectionHeader(title: isEn ? 'We can help with' : 'Chúng tôi hỗ trợ'),
          const SizedBox(height: 10),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _IssueChip(label: isEn ? 'Login issues' : 'Lỗi đăng nhập'),
              _IssueChip(label: isEn ? 'Transaction errors' : 'Sai giao dịch'),
              _IssueChip(label: isEn ? 'Wallet setup' : 'Thiết lập ví'),
              _IssueChip(label: isEn ? 'Budget adjustment' : 'Điều chỉnh ngân sách'),
              _IssueChip(label: isEn ? 'Language settings' : 'Cài đặt ngôn ngữ'),
              _IssueChip(label: isEn ? 'Account security' : 'Bảo mật tài khoản'),
            ],
          ),
          const SizedBox(height: 18),
          FinanceCard(
            color: const Color(0xFFE9FFF6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const CategoryIconBubble(icon: Icons.verified_user_outlined, color: kPrimary, size: 48),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isEn ? 'Support commitment' : 'Cam kết hỗ trợ', style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(
                        isEn
                            ? 'We aim to answer clearly, protect user information, and guide you until your issue is resolved.'
                            : 'Chúng tôi ưu tiên phản hồi rõ ràng, bảo mật thông tin và đồng hành cùng bạn cho đến khi vấn đề được giải quyết.',
                        style: const TextStyle(color: kMuted, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportHero extends StatelessWidget {
  final String title;
  final String description;

  const _SupportHero({required this.title, required this.description});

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
            child: const Icon(Icons.support_agent_rounded, color: Colors.white, size: 38),
          ),
          const SizedBox(height: 18),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900)),
          const SizedBox(height: 10),
          Text(description, style: const TextStyle(color: Colors.white70, height: 1.45)),
        ],
      ),
    );
  }
}

class _SupportCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;

  const _SupportCard({required this.icon, required this.title, required this.value, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: FinanceCard(
        radius: 22,
        child: Row(
          children: [
            CategoryIconBubble(icon: icon, color: kPrimary, size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: kText)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IssueChip extends StatelessWidget {
  final String label;
  const _IssueChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD6EEE4)),
      ),
      child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    );
  }
}
