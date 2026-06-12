import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/finance_ui.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final now = DateTime.now();
    final budgets = app.budgets.where((item) => item.month == now.month && item.year == now.year).toList();
    final rows = budgets.map((budget) => _BudgetViewData.fromBudget(budget, app)).toList();
    final totalLimit = rows.fold<double>(0, (sum, item) => sum + item.budget.limitAmount);
    final totalSpent = rows.fold<double>(0, (sum, item) => sum + item.spentAmount);
    final remaining = totalLimit - totalSpent;
    final actualPercent = totalLimit <= 0 ? 0.0 : totalSpent / totalLimit;
    final percent = actualPercent.clamp(0.0, 1.0).toDouble();

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(context, 'Ngân sách')),
        leading: Navigator.canPop(context)
            ? IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18))
            : null,
        actions: [
          IconButton(onPressed: () => _showBudgetSheet(context), icon: const Icon(Icons.add_circle_outline)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF007A55), Color(0xFF009966)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [kCardShadow],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("${AppText.tr(context, 'Tổng ngân sách')} ${AppText.tr(context, 'Tháng').toLowerCase()} ${now.month}", style: const TextStyle(color: Colors.white70, fontSize: 12)),
                const SizedBox(height: 8),
                Text(AppFormatters.money(totalLimit), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(child: Text("${AppText.tr(context, 'Đã chi tiêu')}: ${AppFormatters.money(totalSpent)}", style: const TextStyle(color: Colors.white70, fontSize: 12))),
                    Text(
                      actualPercent > 1 ? "${AppText.tr(context, 'Vượt')} ${(actualPercent * 100).round()}%" : '${(actualPercent * 100).round()}%',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: percent,
                    minHeight: 8,
                    backgroundColor: Colors.white.withOpacity(0.2),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  remaining < 0 ? "${AppText.tr(context, 'Vượt')}: ${AppFormatters.money(remaining.abs())}" : "${AppText.tr(context, 'Còn lại')}: ${AppFormatters.money(remaining)}",
                  style: const TextStyle(color: Colors.white70, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SectionHeader(title: 'Danh mục ngân sách', action: '+ Thêm', onTap: () => _showBudgetSheet(context)),
          const SizedBox(height: 10),
          if (rows.isEmpty)
            EmptyState(icon: Icons.pie_chart_outline_rounded, message: AppText.tr(context, 'Chưa có ngân sách nào. Nhấn + để thêm ngân sách.'))
          else
            ...rows.map((row) => _BudgetItem(row: row)),
          const SizedBox(height: 14),
          if (rows.isNotEmpty)
            FinanceCard(
              color: const Color(0xFFDDF8EA),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(AppText.tr(context, 'Gợi ý từ dữ liệu'), style: const TextStyle(fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  Text(_budgetTip(rows), style: const TextStyle(height: 1.4)),
                  const SizedBox(height: 12),
                  Row(
                    children: const [
                      Icon(Icons.edit_note_rounded, color: kPrimary),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bạn có thể chạm vào từng thẻ ngân sách để chỉnh hạn mức hoặc danh mục.',
                          style: TextStyle(color: kMuted),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: kPrimaryDark,
        foregroundColor: Colors.white,
        onPressed: () => _showBudgetSheet(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  static String _budgetTip(List<_BudgetViewData> rows) {
    final over = rows.where((item) => item.isOverBudget).toList();
    if (over.isNotEmpty) {
      over.sort((a, b) => b.spentAmount.compareTo(a.spentAmount));
      return '${over.first.category?.name ?? 'Một danh mục'} đã vượt hạn mức. Bạn nên giảm chi ở danh mục này trong các giao dịch tiếp theo.';
    }
    final high = rows.where((item) => item.percent >= 0.8).toList();
    if (high.isNotEmpty) {
      high.sort((a, b) => b.percent.compareTo(a.percent));
      return '${high.first.category?.name ?? 'Một danh mục'} sắp chạm hạn mức. Hãy theo dõi thêm trước khi chi tiêu.';
    }
    return 'Các ngân sách hiện tại vẫn trong mức an toàn dựa trên giao dịch đã lưu.';
  }

  static void _showBudgetSheet(BuildContext context, {BudgetModel? budget}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => _BudgetFormSheet(budget: budget),
    );
  }
}

class _BudgetViewData {
  final BudgetModel budget;
  final CategoryModel? category;
  final double spentAmount;

  const _BudgetViewData({required this.budget, required this.category, required this.spentAmount});

  factory _BudgetViewData.fromBudget(BudgetModel budget, AppProvider app) {
    final spent = app.transactions.where((transaction) {
      return transaction.type == TransactionType.expense &&
          transaction.categoryId == budget.categoryId &&
          transaction.date.month == budget.month &&
          transaction.date.year == budget.year;
    }).fold<double>(0, (sum, item) => sum + item.amount);
    return _BudgetViewData(budget: budget, category: app.findCategory(budget.categoryId), spentAmount: spent);
  }

  double get percent => budget.limitAmount <= 0 ? 0 : spentAmount / budget.limitAmount;

  double get remainingAmount {
    final remaining = budget.limitAmount - spentAmount;
    return remaining < 0 ? 0 : remaining;
  }

  bool get isOverBudget => spentAmount > budget.limitAmount;
}

class _BudgetItem extends StatelessWidget {
  final _BudgetViewData row;
  const _BudgetItem({required this.row});

  @override
  Widget build(BuildContext context) {
    final color = AppFormatters.colorFromHex(row.category?.color ?? '#009966');
    final percent = row.percent.clamp(0.0, 1.0).toDouble();
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.all(15),
      onTap: () => BudgetScreen._showBudgetSheet(context, budget: row.budget),
      child: Column(
        children: [
          Row(
            children: [
              CategoryIconBubble(category: row.category, color: color),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(row.category?.name ?? AppText.tr(context, 'Danh mục'), style: const TextStyle(fontWeight: FontWeight.w900)),
                    const SizedBox(height: 3),
                    Text("${AppText.tr(context, 'Hạn mức')}: ${AppFormatters.money(row.budget.limitAmount)}", style: const TextStyle(color: kMuted, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text("${AppText.tr(context, 'Đã chi')}: ${AppFormatters.money(row.spentAmount)}", style: const TextStyle(color: kMuted, fontSize: 12)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: row.isOverBudget ? const Color(0xFFFFE7E7) : color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit_outlined, size: 14, color: row.isOverBudget ? kDanger : color),
                        const SizedBox(width: 4),
                        Text(AppText.tr(context, 'Chỉnh sửa'), style: TextStyle(color: row.isOverBudget ? kDanger : color, fontWeight: FontWeight.w800, fontSize: 11)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    row.isOverBudget ? "${AppText.tr(context, 'Vượt')} ${(row.percent * 100).round()}%" : '${(row.percent * 100).round()}%',
                    style: TextStyle(color: row.isOverBudget ? kDanger : color, fontWeight: FontWeight.w900),
                  ),
                  Text(
                    row.isOverBudget ? "${AppText.tr(context, 'Vượt')} ${AppFormatters.money(row.spentAmount - row.budget.limitAmount)}" : "${AppText.tr(context, 'Còn')} ${AppFormatters.money(row.remainingAmount)}",
                    style: const TextStyle(color: kMuted, fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E7EB),
              valueColor: AlwaysStoppedAnimation<Color>(row.isOverBudget ? kDanger : color),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppText.tr(context, row.isOverBudget ? 'Đã vượt hạn mức' : 'Đang chi tiêu ổn định'),
                  style: TextStyle(color: row.isOverBudget ? kDanger : color, fontWeight: FontWeight.w800, fontSize: 11),
                ),
              ),
              TextButton.icon(
                onPressed: () => _confirmDelete(context, row.budget),
                style: TextButton.styleFrom(foregroundColor: kDanger, padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4)),
                icon: const Icon(Icons.delete_outline, size: 18),
                label: Text(AppText.tr(context, 'Xóa'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  static Future<void> _confirmDelete(BuildContext context, BudgetModel budget) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(AppText.tr(context, 'Xóa ngân sách?')),
        content: Text(AppText.tr(context, 'Ngân sách này sẽ được xóa khỏi dữ liệu hiện tại.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Hủy'))),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(AppText.tr(context, 'Xóa'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final app = context.read<AppProvider>();
    await app.deleteBudget(budget.id);
  }
}

class _BudgetFormSheet extends StatefulWidget {
  final BudgetModel? budget;
  const _BudgetFormSheet({this.budget});

  @override
  State<_BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends State<_BudgetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _limitController = TextEditingController();
  CategoryModel? _category;

  bool get _isEdit => widget.budget != null;

  @override
  void initState() {
    super.initState();
    if (widget.budget != null) {
      _limitController.text = MoneyInputFormatter.formatNumber(widget.budget!.limitAmount);
    }
    _limitController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _limitController.removeListener(_refresh);
    _limitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppText.tr(context, 'Vui lòng chọn danh mục'))));
      return;
    }
    final app = context.read<AppProvider>();
    final limit = AppFormatters.parseMoney(_limitController.text);
    final ok = _isEdit
        ? await app.updateBudget(budgetId: widget.budget!.id, categoryId: _category!.id, limitAmount: limit)
        : await app.addBudget(categoryId: _category!.id, limitAmount: limit);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? AppText.tr(context, _isEdit ? 'Đã cập nhật ngân sách' : 'Đã thêm ngân sách') : (app.errorMessage ?? AppText.tr(context, 'Không thể lưu ngân sách')))),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final now = DateTime.now();
    final currentBudget = widget.budget;
    final usedCategoryIds = app.budgets
        .where((budget) => budget.month == now.month && budget.year == now.year && budget.id != currentBudget?.id)
        .map((budget) => budget.categoryId)
        .toSet();
    final categories = app.categories.where((item) {
      final canUseCurrent = currentBudget != null && item.id == currentBudget.categoryId;
      return item.type == TransactionType.expense && (canUseCurrent || !usedCategoryIds.contains(item.id));
    }).toList();

    if (_category == null && categories.isNotEmpty) {
      _category = currentBudget == null
          ? categories.first
          : categories.firstWhere(
              (item) => item.id == currentBudget.categoryId,
              orElse: () => categories.first,
            );
    }
    if (_category != null && !categories.any((item) => item.id == _category!.id)) {
      _category = categories.isEmpty ? null : categories.first;
    }

    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppText.tr(context, _isEdit ? 'Chỉnh sửa ngân sách' : 'Thêm ngân sách mới'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 8),
            Text(
              AppText.tr(context, _isEdit ? 'Điều chỉnh hạn mức hoặc đổi danh mục cho ngân sách này.' : 'Tạo hạn mức chi tiêu cho từng danh mục trong tháng hiện tại.'),
              style: const TextStyle(color: kMuted),
            ),
            const SizedBox(height: 18),
            if (categories.isEmpty)
              EmptyState(icon: Icons.category_outlined, message: AppText.tr(context, 'Tất cả danh mục chi tiêu đã có ngân sách trong tháng này.'))
            else ...[
              DropdownButtonFormField<CategoryModel>(
                value: _category,
                decoration: InputDecoration(labelText: AppText.tr(context, 'Danh mục'), prefixIcon: const Icon(Icons.category_outlined)),
                items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c.name))).toList(),
                onChanged: (value) => setState(() => _category = value),
              ),
              const SizedBox(height: 16),
              CustomTextField(
                controller: _limitController,
                label: 'Hạn mức',
                hintText: '5.000.000',
                prefixIcon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
                inputFormatters: const [MoneyInputFormatter()],
                helperText: amountInVietnamese(_limitController.text),
                validator: (value) => AppFormatters.parseMoney(value ?? '') <= 0 ? 'Hạn mức phải lớn hơn 0' : null,
              ),
              if (currentBudget != null) ...[
                const SizedBox(height: 14),
                FinanceCard(
                  color: const Color(0xFFF4F9F7),
                  radius: 18,
                  child: Row(
                    children: [
                      const CategoryIconBubble(icon: Icons.analytics_outlined, color: kPrimary, size: 44),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(AppText.tr(context, 'Thông tin hiện tại'), style: const TextStyle(fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Text("${AppText.tr(context, 'Tháng')} ${currentBudget.month}/${currentBudget.year}", style: const TextStyle(color: kMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              Consumer<AppProvider>(builder: (context, app, _) => CustomButton(text: _isEdit ? 'Lưu thay đổi' : 'Lưu ngân sách', isLoading: app.isLoading, onPressed: _save)),
            ],
          ],
        ),
      ),
    );
  }
}
