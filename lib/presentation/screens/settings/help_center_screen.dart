import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/language_provider.dart';
import '../../widgets/finance_ui.dart';
import 'support_center_screen.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isEn = lang.isEnglish;
    final faqs = _faqItems(isEn);

    return Scaffold(
      appBar: AppBar(title: Text(isEn ? 'Frequently Asked Questions' : 'Câu hỏi thường gặp')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 28),
        children: [
          _HeroHeader(
            icon: Icons.help_center_outlined,
            title: isEn ? 'Frequently Asked Questions' : 'Câu hỏi thường gặp',
            description: isEn
                ? 'Quick guidance to help you use the Nhom 11 finance app smoothly and confidently.'
                : 'Các câu hỏi phổ biến giúp bạn sử dụng ứng dụng Nhóm 11 thuận tiện và dễ hiểu hơn.',
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: FinanceCard(
                  radius: 22,
                  child: _MiniInfo(
                    icon: Icons.bolt_rounded,
                    title: isEn ? 'Quick tips' : 'Mẹo nhanh',
                    subtitle: isEn ? 'Learn core actions in under 2 minutes.' : 'Nắm thao tác chính chỉ trong vài phút.',
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FinanceCard(
                  radius: 22,
                  color: const Color(0xFFE9FFF6),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SupportCenterScreen())),
                  child: _MiniInfo(
                    icon: Icons.support_agent_rounded,
                    title: isEn ? 'Need support?' : 'Cần hỗ trợ?',
                    subtitle: isEn ? 'Contact our support team quickly.' : 'Liên hệ đội ngũ hỗ trợ ngay.',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          ...faqs.map((item) => _FaqTile(item: item)),
          const SizedBox(height: 16),
          FinanceCard(
            color: const Color(0xFFEFFAF5),
            child: Row(
              children: [
                const CategoryIconBubble(icon: Icons.lightbulb_outline_rounded, color: kPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isEn
                        ? 'Tip: update your budgets regularly to keep alerts accurate and helpful.'
                        : 'Gợi ý: hãy cập nhật ngân sách thường xuyên để các cảnh báo chi tiêu chính xác hơn.',
                    style: const TextStyle(color: kMuted, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<_FaqItem> _faqItems(bool isEn) {
    return [
      _FaqItem(
        question: isEn ? 'How do I add a new transaction?' : 'Làm sao để thêm giao dịch mới?',
        answer: isEn
            ? 'Tap the + button in the bottom navigation, choose income or expense, then fill in wallet, category, amount, date and note. Save to update your balance instantly.'
            : 'Nhấn nút + ở thanh dưới, chọn thu hoặc chi rồi điền ví, danh mục, số tiền, ngày và ghi chú. Khi lưu, số dư sẽ được cập nhật ngay lập tức.',
      ),
      _FaqItem(
        question: isEn ? 'How do I create a new wallet?' : 'Làm sao để tạo ví mới?',
        answer: isEn
            ? 'Go to the Wallet screen, choose “Add new wallet”, enter a wallet name, type and starting balance. The wallet will appear in both the wallet screen and payment source selector.'
            : 'Vào màn hình Ví, chọn “Thêm ví mới”, nhập tên ví, loại ví và số dư ban đầu. Ví sẽ xuất hiện ở màn hình Ví và trong phần chọn nguồn thanh toán.',
      ),
      _FaqItem(
        question: isEn ? 'Can I edit my budget later?' : 'Tôi có chỉnh sửa ngân sách sau này được không?',
        answer: isEn
            ? 'Yes. Tap any budget card to edit its category or limit. The app will automatically recalculate the usage percentage and warning state after you save.'
            : 'Có. Bạn chỉ cần chạm vào từng thẻ ngân sách để chỉnh danh mục hoặc hạn mức. Ứng dụng sẽ tự tính lại phần trăm đã dùng và trạng thái cảnh báo sau khi lưu.',
      ),
      _FaqItem(
        question: isEn ? 'Why did a bill disappear after payment?' : 'Vì sao hóa đơn biến mất sau khi thanh toán?',
        answer: isEn
            ? 'Bills that are marked as paid are hidden from the active bill list to keep the list clean. You can still review the payment from your transaction history.'
            : 'Những hóa đơn đã thanh toán sẽ được ẩn khỏi danh sách hóa đơn đang hoạt động để giao diện gọn hơn. Bạn vẫn có thể xem lại trong lịch sử giao dịch.',
      ),
      _FaqItem(
        question: isEn ? 'Can I switch to English?' : 'Ứng dụng có đổi sang tiếng Anh được không?',
        answer: isEn
            ? 'Yes. Open Settings > Language and choose English. Important support pages will update immediately to match your language selection.'
            : 'Có. Vào Cài đặt > Ngôn ngữ và chọn English. Những màn hình hỗ trợ chính sẽ đổi nội dung tương ứng ngay sau khi chọn.',
      ),
    ];
  }
}

class _FaqItem {
  final String question;
  final String answer;

  const _FaqItem({required this.question, required this.answer});
}

class _FaqTile extends StatelessWidget {
  final _FaqItem item;

  const _FaqTile({required this.item});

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
          leading: const CategoryIconBubble(icon: Icons.check_rounded, size: 46),
          title: Text(item.question, style: const TextStyle(fontWeight: FontWeight.w800)),
          childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
          children: [
            Text(item.answer, style: const TextStyle(color: kMuted, height: 1.5)),
          ],
        ),
      ),
    );
  }
}

class _MiniInfo extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _MiniInfo({required this.icon, required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CategoryIconBubble(icon: icon, color: kPrimary, size: 48),
        const SizedBox(height: 12),
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        const SizedBox(height: 6),
        Text(subtitle, style: const TextStyle(color: kMuted, fontSize: 12, height: 1.35)),
      ],
    );
  }
}

class _HeroHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _HeroHeader({required this.icon, required this.title, required this.description});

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
            child: Icon(icon, color: Colors.white, size: 38),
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
