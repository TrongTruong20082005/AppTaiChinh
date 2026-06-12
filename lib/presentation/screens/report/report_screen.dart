import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/finance_ui.dart';
import '../budget/budget_screen.dart';
import '../goal/goal_screen.dart';
import '../transaction/category_management_screen.dart';
import '../transaction/recurring_transaction_screen.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

enum _ReportPeriod { thisMonth, lastMonth, custom }

class _ReportScreenState extends State<ReportScreen> {
  _ReportPeriod _period = _ReportPeriod.thisMonth;
  DateTimeRange? _customRange;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final selectedTransactions = _filteredTransactions(app.transactions);
    final income = selectedTransactions
        .where((item) => item.type == TransactionType.income)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final expense = selectedTransactions
        .where((item) => item.type == TransactionType.expense)
        .fold<double>(0, (sum, item) => sum + item.amount);
    final balance = income - expense;
    final rows = _expenseRows(app, selectedTransactions, expense);
    final monthlyRows = _monthlyComparisonRows(app.transactions);

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
          children: [
            HeaderTitle(
              title: app.currentUser?.fullName ?? 'Tài khoản của bạn',
              onProfileTap: () => app.setBottomIndex(4),
              onBell: () => _showPeriodInfo(context),
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _PeriodPill(
                    text: 'Tháng này',
                    selected: _period == _ReportPeriod.thisMonth,
                    onTap: () => setState(() => _period = _ReportPeriod.thisMonth),
                  ),
                  const SizedBox(width: 10),
                  _PeriodPill(
                    text: 'Tháng trước',
                    selected: _period == _ReportPeriod.lastMonth,
                    onTap: () => setState(() => _period = _ReportPeriod.lastMonth),
                  ),
                  const SizedBox(width: 10),
                  _PeriodPill(
                    text: _period == _ReportPeriod.custom && _customRange != null
                        ? '${AppFormatters.date(_customRange!.start)} - ${AppFormatters.date(_customRange!.end)}'
                        : 'Tùy chỉnh',
                    selected: _period == _ReportPeriod.custom,
                    onTap: _pickCustomRange,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            BalanceHeroCard(
              label: 'Dòng tiền ròng',
              amount: balance,
              footer: '${selectedTransactions.length} giao dịch • ${_periodTitle()}',
            ),
            const SizedBox(height: 14),
            Row(children: [
              Expanded(child: MoneyPill(title: 'Tổng thu', amount: income, color: kPrimary, icon: Icons.arrow_upward_rounded)),
              const SizedBox(width: 12),
              Expanded(child: MoneyPill(title: 'Tổng chi', amount: expense, color: kDanger, icon: Icons.arrow_downward_rounded)),
            ]),
            const SizedBox(height: 22),
            const SectionHeader(title: 'Thống kê thu - chi theo tháng'),
            const SizedBox(height: 12),
            _MonthlyBarChart(rows: monthlyRows),
            const SizedBox(height: 22),
            const SectionHeader(title: 'Cơ cấu chi tiêu', action: '•••'),
            const SizedBox(height: 12),
            FinanceCard(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                children: [
                  if (rows.isEmpty) ...[
                    const EmptyState(icon: Icons.donut_large_rounded, message: 'Chưa có khoản chi trong khoảng thời gian này.'),
                  ] else ...[
                    SizedBox(
                      height: 78,
                      child: Center(
                        child: Text(
                          AppFormatters.money(expense),
                          style: const TextStyle(color: kPrimary, fontSize: 24, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                    ...rows.map((row) => _CategoryExpenseRow(row: row)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 18),
            if (rows.isNotEmpty)
              FinanceCard(
                color: const Color(0xFFDDF8EA),
                padding: const EdgeInsets.all(18),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        'Mẹo tiết kiệm\n${rows.first.category.name} là khoản chi lớn nhất trong kỳ: ${AppFormatters.money(rows.first.amount)}.',
                        style: const TextStyle(height: 1.45, fontWeight: FontWeight.w700),
                      ),
                    ),
                    const Icon(Icons.lightbulb_outline_rounded, color: kPrimary),
                  ],
                ),
              ),
            const SizedBox(height: 18),
            InkWell(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen())),
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(color: kPrimaryDark, borderRadius: BorderRadius.circular(24), boxShadow: const [kCardShadow]),
                child: Row(children: [
                  const CategoryIconBubble(icon: Icons.account_balance_rounded, color: Colors.white),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "${AppText.tr(context, 'Thiết lập ngân sách')}\n${AppText.tr(context, 'Kiểm soát chi tiêu tốt hơn mỗi tháng')}",
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, height: 1.35),
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded, color: Colors.white),
                ]),
              ),
            ),
            const SizedBox(height: 18),
            const SectionHeader(title: 'Lối tắt quản lý'),
            const SizedBox(height: 12),
            LayoutBuilder(
              builder: (context, constraints) {
                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisExtent: 128,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final items = [
                      _ShortcutCard(icon: Icons.pie_chart_outline_rounded, title: 'Ngân sách', subtitle: 'Kiểm soát hạn mức chi theo từng danh mục', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BudgetScreen()))),
                      _ShortcutCard(icon: Icons.flag_outlined, title: 'Mục tiêu', subtitle: 'Theo dõi tích lũy và thêm tiền tiết kiệm', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GoalScreen()))),
                      _ShortcutCard(icon: Icons.category_outlined, title: 'Danh mục', subtitle: 'Quản lý nhóm thu nhập và chi tiêu', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoryManagementScreen()))),
                      _ShortcutCard(icon: Icons.repeat_rounded, title: 'Định kỳ', subtitle: 'Theo dõi hóa đơn và khoản lặp lại', onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RecurringTransactionScreen()))),
                    ];
                    return items[index];
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }


  List<_MonthlyReportData> _monthlyComparisonRows(List<TransactionModel> transactions) {
    final now = DateTime.now();
    final months = <DateTime>[];
    for (var index = 5; index >= 0; index--) {
      months.add(DateTime(now.year, now.month - index));
    }

    return months.map((month) {
      final income = transactions.where((item) {
        return item.type == TransactionType.income &&
            item.date.month == month.month &&
            item.date.year == month.year;
      }).fold<double>(0, (sum, item) => sum + item.amount);

      final expense = transactions.where((item) {
        return item.type == TransactionType.expense &&
            item.date.month == month.month &&
            item.date.year == month.year;
      }).fold<double>(0, (sum, item) => sum + item.amount);

      return _MonthlyReportData(
        label: 'T${month.month}',
        month: month.month,
        year: month.year,
        income: income,
        expense: expense,
      );
    }).toList();
  }

  List<TransactionModel> _filteredTransactions(List<TransactionModel> transactions) {
    final now = DateTime.now();
    if (_period == _ReportPeriod.custom && _customRange != null) {
      final start = DateTime(_customRange!.start.year, _customRange!.start.month, _customRange!.start.day);
      final end = DateTime(_customRange!.end.year, _customRange!.end.month, _customRange!.end.day, 23, 59, 59);
      return transactions.where((item) => !item.date.isBefore(start) && !item.date.isAfter(end)).toList();
    }
    final target = _period == _ReportPeriod.thisMonth
        ? DateTime(now.year, now.month)
        : DateTime(now.month == 1 ? now.year - 1 : now.year, now.month == 1 ? 12 : now.month - 1);
    return transactions.where((item) => item.date.month == target.month && item.date.year == target.year).toList();
  }

  List<_ExpenseRowData> _expenseRows(AppProvider app, List<TransactionModel> transactions, double totalExpense) {
    final totals = <String, double>{};
    for (final transaction in transactions.where((item) => item.type == TransactionType.expense)) {
      totals[transaction.categoryId] = (totals[transaction.categoryId] ?? 0) + transaction.amount;
    }
    final rows = <_ExpenseRowData>[];
    for (final entry in totals.entries) {
      final category = app.findCategory(entry.key);
      if (category == null || entry.value <= 0) continue;
      rows.add(_ExpenseRowData(
        category: category,
        amount: entry.value,
        percent: totalExpense == 0 ? 0 : (entry.value / totalExpense).clamp(0.0, 1.0).toDouble(),
        color: AppFormatters.colorFromHex(category.color),
      ));
    }
    rows.sort((a, b) => b.amount.compareTo(a.amount));
    return rows;
  }

  String _periodTitle() {
    final now = DateTime.now();
    if (_period == _ReportPeriod.custom && _customRange != null) return 'Tùy chỉnh';
    if (_period == _ReportPeriod.lastMonth) {
      final target = DateTime(now.month == 1 ? now.year - 1 : now.year, now.month == 1 ? 12 : now.month - 1);
      return 'Tháng ${target.month}/${target.year}';
    }
    return 'Tháng ${now.month}/${now.year}';
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _customRange ?? DateTimeRange(start: DateTime(now.year, now.month, 1), end: now),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _period = _ReportPeriod.custom;
        _customRange = picked;
      });
    }
  }

  void _showPeriodInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(AppText.tr(context, 'Báo cáo')),
        content: Text('Đang xem dữ liệu: ${_periodTitle()}'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(AppText.tr(context, 'Đóng')))],
      ),
    );
  }
}


class _MonthlyReportData {
  final String label;
  final int month;
  final int year;
  final double income;
  final double expense;

  const _MonthlyReportData({
    required this.label,
    required this.month,
    required this.year,
    required this.income,
    required this.expense,
  });
}

class _MonthlyBarChart extends StatefulWidget {
  final List<_MonthlyReportData> rows;

  const _MonthlyBarChart({required this.rows});

  @override
  State<_MonthlyBarChart> createState() => _MonthlyBarChartState();
}

class _MonthlyBarChartState extends State<_MonthlyBarChart> {
  int _selectedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final rows = widget.rows;
    final maxValue = rows.fold<double>(0, (max, item) {
      final localMax = item.income > item.expense ? item.income : item.expense;
      return localMax > max ? localMax : max;
    });
    final totalIncome = rows.fold<double>(0, (sum, item) => sum + item.income);
    final totalExpense = rows.fold<double>(0, (sum, item) => sum + item.expense);

    final hasChartData = rows.any((item) => item.income > 0 || item.expense > 0);
    if (rows.isNotEmpty && (_selectedIndex < 0 || _selectedIndex >= rows.length)) {
      _selectedIndex = rows.length - 1;
    }
    final selectedMonth = rows.isEmpty ? null : rows[_selectedIndex];

    return FinanceCard(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: _ChartSummary(label: AppText.tr(context, 'Tổng thu 6 tháng'), amount: totalIncome, color: kPrimary)),
              const SizedBox(width: 10),
              Expanded(child: _ChartSummary(label: AppText.tr(context, 'Tổng chi 6 tháng'), amount: totalExpense, color: kDanger)),
            ],
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 190,
            child: !hasChartData
                ? EmptyState(icon: Icons.bar_chart_rounded, message: AppText.tr(context, 'Chưa có dữ liệu thu chi để vẽ biểu đồ.'))
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: rows.asMap().entries.map((entry) {
                      return Expanded(
                        child: _MonthBarGroup(
                          data: entry.value,
                          maxValue: maxValue,
                          selected: entry.key == _selectedIndex,
                          onTap: () => setState(() => _selectedIndex = entry.key),
                        ),
                      );
                    }).toList(),
                  ),
          ),
          const SizedBox(height: 14),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(color: kPrimary, text: 'Thu'),
              SizedBox(width: 18),
              _LegendDot(color: kDanger, text: 'Chi'),
            ],
          ),
          if (selectedMonth != null && hasChartData) ...[
            const SizedBox(height: 16),
            _MonthlyDetailCard(data: selectedMonth),
          ],
        ],
      ),
    );
  }
}

class _MonthBarGroup extends StatelessWidget {
  final _MonthlyReportData data;
  final double maxValue;
  final bool selected;
  final VoidCallback onTap;

  const _MonthBarGroup({
    required this.data,
    required this.maxValue,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final incomeHeight = maxValue == 0 ? 0.0 : (data.income / maxValue * 116).clamp(6.0, 116.0).toDouble();
    final expenseHeight = maxValue == 0 ? 0.0 : (data.expense / maxValue * 116).clamp(6.0, 116.0).toDouble();

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        margin: const EdgeInsets.symmetric(horizontal: 1),
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? kPrimary.withOpacity(0.08) : Colors.transparent,
          borderRadius: BorderRadius.circular(18),
          border: selected ? Border.all(color: kPrimary.withOpacity(0.18)) : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Expanded(
              child: Align(
                alignment: Alignment.bottomCenter,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    _AnimatedBar(height: data.income <= 0 ? 4 : incomeHeight, color: kPrimary),
                    const SizedBox(width: 4),
                    _AnimatedBar(height: data.expense <= 0 ? 4 : expenseHeight, color: kDanger),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              data.label,
              style: TextStyle(
                color: selected ? kPrimary : kMuted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthlyDetailCard extends StatelessWidget {
  final _MonthlyReportData data;

  const _MonthlyDetailCard({required this.data});

  @override
  Widget build(BuildContext context) {
    final remaining = data.income - data.expense;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7FAF9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3EEE9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Chi tiết tháng ${data.month}/${data.year}',
            style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
          ),
          const SizedBox(height: 12),
          _MonthlyDetailRow(label: AppText.tr(context, 'Thu'), amount: data.income, color: kPrimary, icon: Icons.arrow_upward_rounded),
          const SizedBox(height: 8),
          _MonthlyDetailRow(label: AppText.tr(context, 'Chi'), amount: data.expense, color: kDanger, icon: Icons.arrow_downward_rounded),
          const SizedBox(height: 8),
          _MonthlyDetailRow(
            label: AppText.tr(context, 'Còn lại'),
            amount: remaining,
            color: remaining >= 0 ? kPrimaryDark : kDanger,
            icon: Icons.account_balance_wallet_outlined,
          ),
        ],
      ),
    );
  }
}

class _MonthlyDetailRow extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;
  final IconData icon;

  const _MonthlyDetailRow({
    required this.label,
    required this.amount,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(color: kMuted, fontWeight: FontWeight.w800))),
        Text(AppFormatters.money(amount), style: TextStyle(color: color, fontWeight: FontWeight.w900)),
      ],
    );
  }
}

class _AnimatedBar extends StatelessWidget {
  final double height;
  final Color color;

  const _AnimatedBar({required this.height, required this.color});

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: 11,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }
}

class _ChartSummary extends StatelessWidget {
  final String label;
  final double amount;
  final Color color;

  const _ChartSummary({required this.label, required this.amount, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: color.withOpacity(0.08), borderRadius: BorderRadius.circular(18)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 11, fontWeight: FontWeight.w900)),
          const SizedBox(height: 4),
          Text(AppFormatters.money(amount), style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 15)),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendDot({required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 6),
        Text(text, style: const TextStyle(color: kMuted, fontWeight: FontWeight.w800, fontSize: 12)),
      ],
    );
  }
}

class _ExpenseRowData {
  final CategoryModel category;
  final double amount;
  final double percent;
  final Color color;

  const _ExpenseRowData({required this.category, required this.amount, required this.percent, required this.color});
}

class _PeriodPill extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;

  const _PeriodPill({required this.text, required this.onTap, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(color: selected ? kPrimary : Colors.white, borderRadius: BorderRadius.circular(24)),
        child: Text(text, style: TextStyle(color: selected ? Colors.white : kMuted, fontWeight: FontWeight.w800, fontSize: 12)),
      ),
    );
  }
}

class _CategoryExpenseRow extends StatelessWidget {
  final _ExpenseRowData row;

  const _CategoryExpenseRow({required this.row});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: row.color.withOpacity(0.08), borderRadius: BorderRadius.circular(18)),
      child: Row(children: [
        CategoryIconBubble(category: row.category, color: row.color, size: 38),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [Expanded(child: Text(row.category.name, style: const TextStyle(fontWeight: FontWeight.w900))), Text(AppFormatters.money(row.amount), style: TextStyle(color: row.color, fontWeight: FontWeight.w900, fontSize: 12))]),
          const SizedBox(height: 6),
          ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: row.percent, minHeight: 6, backgroundColor: Colors.white, valueColor: AlwaysStoppedAnimation<Color>(row.color))),
          const SizedBox(height: 4),
          Text("${(row.percent * 100).round()}% ${AppText.tr(context, 'tổng chi tiêu')}", style: const TextStyle(color: kMuted, fontSize: 10)),
        ])),
      ]),
    );
  }
}

class _ShortcutCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _ShortcutCard({required this.icon, required this.title, required this.subtitle, required this.onTap});
  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CategoryIconBubble(icon: icon, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(AppText.tr(context, title), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
                const SizedBox(height: 5),
                Text(AppText.tr(context, subtitle), maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: kMuted, fontSize: 12, height: 1.25)),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(AppText.tr(context, 'Mở'), style: const TextStyle(color: kPrimary, fontSize: 12, fontWeight: FontWeight.w900)),
                    const SizedBox(width: 4),
                    const Icon(Icons.arrow_forward_rounded, color: kPrimary, size: 14),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
