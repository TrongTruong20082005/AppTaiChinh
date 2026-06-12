import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/finance_ui.dart';
import 'add_recurring_transaction_screen.dart';

class RecurringTransactionScreen extends StatefulWidget {
  const RecurringTransactionScreen({super.key});

  @override
  State<RecurringTransactionScreen> createState() => _RecurringTransactionScreenState();
}

class _RecurringTransactionScreenState extends State<RecurringTransactionScreen> {
  bool _showUpcoming = true;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final now = DateTime.now();
    final active = app.recurringTransactions.where((item) => item.isActive).toList()
      ..sort((a, b) => a.nextDate.compareTo(b.nextDate));
    final upcoming = active.where((item) {
      final endOfNextMonth = DateTime(now.year, now.month + 2, 0, 23, 59, 59);
      return !item.nextDate.isBefore(DateTime(now.year, now.month, now.day)) &&
          !item.nextDate.isAfter(endOfNextMonth);
    }).toList();
    final displayed = _showUpcoming ? upcoming : app.recurringTransactions;
    final incomeDue = active.where((item) => item.type == TransactionType.income)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final expenseDue = active.where((item) => item.type == TransactionType.expense)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final totalExpenseThisMonth = active.where((item) {
      return item.type == TransactionType.expense &&
          item.nextDate.month == now.month &&
          item.nextDate.year == now.year;
    }).fold<double>(0, (sum, item) => sum + item.amount);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Giao dịch định kỳ'),
        actions: [
          IconButton(
            tooltip: 'Thêm giao dịch định kỳ',
            onPressed: () => _openAddScreen(context),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
          children: [
            _SegmentedTabs(
              showUpcoming: _showUpcoming,
              onChanged: (value) => setState(() => _showUpcoming = value),
            ),
            const SizedBox(height: 18),
            if (_showUpcoming) ...[
              _AddUpcomingCard(onTap: () => _openAddScreen(context)),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryMiniCard(
                      icon: Icons.flash_on_rounded,
                      title: 'Tiền đến',
                      value: incomeDue,
                      caption: active.any((item) => item.type == TransactionType.income)
                          ? 'Khoản thu sắp tới'
                          : 'Chưa có khoản thu',
                      color: kPrimary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _SummaryMiniCard(
                      icon: Icons.credit_card_rounded,
                      title: 'Tiền thường',
                      value: expenseDue,
                      caption: active.any((item) => item.type == TransactionType.expense)
                          ? 'Khoản chi lặp lại'
                          : 'Chưa có khoản chi',
                      color: const Color(0xFF0F766E),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SectionHeader(title: 'Đang theo dõi', action: 'Lọc', onTap: () => setState(() => _showUpcoming = false)),
            ] else ...[
              _MonthlyTotalCard(
                total: totalExpenseThisMonth,
                count: active.where((item) => item.nextDate.month == now.month && item.nextDate.year == now.year).length,
              ),
              const SizedBox(height: 16),
              SectionHeader(title: 'Lịch sử giao dịch', action: 'Xem tất cả'),
            ],
            const SizedBox(height: 10),
            if (displayed.isEmpty)
              EmptyState(
                icon: Icons.event_repeat_outlined,
                message: _showUpcoming
                    ? 'Chưa có giao dịch sắp tới. Nhấn “Thêm giao dịch” để tạo lịch nhắc.'
                    : 'Chưa có giao dịch định kỳ nào trong dữ liệu.',
              )
            else
              ...displayed.map((item) => _RecurringItemTile(item: item)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        onPressed: () => _openAddScreen(context),
        icon: const Icon(Icons.add),
        label: const Text('Thêm giao dịch'),
      ),
    );
  }

  Future<void> _openAddScreen(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddRecurringTransactionScreen()),
    );
    if (mounted) await context.read<AppProvider>().persistNow();
  }
}

class _SegmentedTabs extends StatelessWidget {
  final bool showUpcoming;
  final ValueChanged<bool> onChanged;

  const _SegmentedTabs({required this.showUpcoming, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      decoration: BoxDecoration(
        color: const Color(0xFFEAF6F0),
        borderRadius: BorderRadius.circular(0),
      ),
      child: Row(
        children: [
          Expanded(
            child: _UnderlineTab(
              label: 'Sắp tới',
              selected: showUpcoming,
              onTap: () => onChanged(true),
            ),
          ),
          Expanded(
            child: _UnderlineTab(
              label: 'Định kỳ',
              selected: !showUpcoming,
              onTap: () => onChanged(false),
            ),
          ),
        ],
      ),
    );
  }
}

class _UnderlineTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _UnderlineTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  color: selected ? kPrimaryDark : kMuted,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 3,
            width: selected ? double.infinity : 0,
            color: selected ? kPrimary : Colors.transparent,
          ),
        ],
      ),
    );
  }
}

class _AddUpcomingCard extends StatelessWidget {
  final VoidCallback onTap;

  const _AddUpcomingCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
      child: Column(
        children: [
          const Text(
            'Thêm giao dịch sắp tới',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          const Text(
            'Ví dụ: Hẹn thanh toán tiền điện, cước mạng, khoản thu lặp lại…',
            textAlign: TextAlign.center,
            style: TextStyle(color: kMuted, height: 1.35, fontSize: 12),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 38,
            child: OutlinedButton(
              onPressed: onTap,
              style: OutlinedButton.styleFrom(
                foregroundColor: kPrimary,
                side: const BorderSide(color: kPrimary),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              ),
              child: const Text('Thêm giao dịch', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryMiniCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final double value;
  final String caption;
  final Color color;

  const _SummaryMiniCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.caption,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.all(16),
      color: const Color(0xFFF3FBF7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: Colors.white,
            child: Icon(icon, color: color, size: 18),
          ),
          const SizedBox(height: 14),
          Text(title.toUpperCase(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(
            value <= 0 ? '0đ' : AppFormatters.money(value),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(caption, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 10, height: 1.25)),
        ],
      ),
    );
  }
}

class _MonthlyTotalCard extends StatelessWidget {
  final double total;
  final int count;

  const _MonthlyTotalCard({required this.total, required this.count});

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 22,
      color: const Color(0xFFE2F8EE),
      padding: const EdgeInsets.all(20),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Tổng tiền tháng này', style: TextStyle(color: kPrimaryDark, fontSize: 12, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                Text(AppFormatters.money(total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: kText)),
                const SizedBox(height: 6),
                Text('$count hóa đơn trong tháng', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800, fontSize: 12)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
            child: Text('$count hóa đơn', style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900, fontSize: 11)),
          ),
        ],
      ),
    );
  }
}

class _RecurringItemTile extends StatelessWidget {
  final RecurringTransactionItem item;

  const _RecurringItemTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final category = app.findCategory(item.categoryId);
    final wallet = app.findWallet(item.walletId);
    final color = item.type == TransactionType.income ? kPrimary : kDanger;
    final sign = item.type == TransactionType.income ? '+' : '-';

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FinanceCard(
        radius: 22,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => _showDetail(context, item),
        child: Row(
          children: [
            CategoryIconBubble(category: category, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 3),
                  Text(
                    '${AppFormatters.date(item.nextDate)} • ${wallet?.name ?? 'Ví'}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: kMuted, fontSize: 11),
                  ),
                  const SizedBox(height: 3),
                  Text(item.frequency, style: const TextStyle(color: kPrimary, fontSize: 10, fontWeight: FontWeight.w800)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '$sign${AppFormatters.money(item.amount)}',
                  style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 13),
                ),
                Transform.scale(
                  scale: 0.75,
                  child: Switch(
                    value: item.isActive,
                    activeColor: kPrimary,
                    onChanged: (_) => app.toggleRecurring(item.id),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showDetail(BuildContext context, RecurringTransactionItem item) async {
    final app = context.read<AppProvider>();
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text('Số tiền: ${AppFormatters.money(item.amount)}'),
            Text('Loại: ${AppFormatters.transactionTypeText(item.type)}'),
            Text('Lặp lại: ${item.frequency}'),
            Text('Ngày tiếp theo: ${AppFormatters.date(item.nextDate)}'),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await app.deleteRecurringTransaction(item.id);
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                    },
                    icon: const Icon(Icons.delete_outline, color: kDanger),
                    label: const Text('Xóa', style: TextStyle(color: kDanger)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(sheetContext),
                    child: const Text('Đóng'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
