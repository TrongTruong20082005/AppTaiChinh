import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';
import '../../widgets/finance_ui.dart';

class GoalScreen extends StatelessWidget {
  const GoalScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final totalSaved = app.goals.fold<double>(0, (sum, goal) => sum + goal.currentAmount);
    final totalTarget = app.goals.fold<double>(0, (sum, goal) => sum + goal.targetAmount);
    final overallPercent = totalTarget <= 0 ? 0.0 : (totalSaved / totalTarget).clamp(0.0, 1.0).toDouble();
    final active = app.goals.where((goal) => !goal.isCompleted).length;
    final done = app.goals.where((goal) => goal.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr(context, 'Mục tiêu tiết kiệm')),
        leading: Navigator.canPop(context) ? IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18)) : null,
        actions: [IconButton(onPressed: () => _showAddGoalSheet(context), icon: const Icon(Icons.add_circle_outline))],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        children: [
          Text(AppText.tr(context, 'Mục tiêu tiết kiệm'), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: kText)),
          const SizedBox(height: 6),
          Text(AppText.tr(context, 'Quản lý các khoản tích lũy của bạn một cách thông minh.'), style: const TextStyle(color: kMuted, height: 1.45)),
          const SizedBox(height: 22),
          BalanceHeroCard(
            label: 'Tổng tích lũy',
            amount: totalSaved,
            footer: app.goals.isEmpty ? 'Chưa có mục tiêu nào' : '${app.goals.length} mục tiêu đang lưu',
            trailing: CircleAvatar(
              radius: 21,
              backgroundColor: const Color(0x33FFFFFF),
              child: Text(
                '${(overallPercent * 100).round()}%\nMục\ntiêu',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.w900),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(children: [
            Expanded(child: FinanceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(AppText.tr(context, 'ĐANG THỰC HIỆN'), style: const TextStyle(color: kMuted, fontSize: 11, fontWeight: FontWeight.w900)), const SizedBox(height: 8), Text(active.toString().padLeft(2, '0'), style: const TextStyle(color: kPrimary, fontSize: 22, fontWeight: FontWeight.w900))]))),
            const SizedBox(width: 12),
            Expanded(child: FinanceCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(AppText.tr(context, 'ĐÃ HOÀN THÀNH'), style: const TextStyle(color: kMuted, fontSize: 11, fontWeight: FontWeight.w900)), const SizedBox(height: 8), Text(done.toString().padLeft(2, '0'), style: const TextStyle(color: kPrimary, fontSize: 22, fontWeight: FontWeight.w900))]))),
          ]),
          const SizedBox(height: 22),
          SectionHeader(title: 'Danh sách mục tiêu', action: '+ Thêm mới', onTap: () => _showAddGoalSheet(context)),
          const SizedBox(height: 10),
          if (app.goals.isEmpty)
            const EmptyState(icon: Icons.flag_outlined, message: 'Chưa có mục tiêu tiết kiệm.')
          else
            ...app.goals.map((goal) => _GoalItem(goal: goal)),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(color: const Color(0xFF0F172A), borderRadius: BorderRadius.circular(26)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppText.tr(context, 'Tiết kiệm là đầu tư cho tương lai'), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 17)),
              const SizedBox(height: 8),
              Text(AppText.tr(context, 'Thiết lập mục tiêu tài chính để đạt được ước mơ nhanh hơn.'), style: const TextStyle(color: Colors.white70)),
            ]),
          ),
        ],
      ),
    );
  }

  static void _showAddGoalSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => const _AddGoalSheet(),
    );
  }
}

class _GoalItem extends StatelessWidget {
  final GoalModel goal;
  const _GoalItem({required this.goal});
  @override
  Widget build(BuildContext context) {
    final color = AppFormatters.colorFromHex(goal.color);
    final percent = goal.percent.clamp(0.0, 1.0).toDouble();
    return FinanceCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          CategoryIconBubble(icon: AppFormatters.categoryIcon(goal.icon), color: color),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(goal.name, style: const TextStyle(fontWeight: FontWeight.w900)), const SizedBox(height: 3), Text("${AppText.tr(context, 'Hạn chót')}: ${AppFormatters.date(goal.deadline)}", style: const TextStyle(color: kMuted, fontSize: 12))])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(20)), child: Text('${(percent * 100).round()}%', style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11))),
          IconButton(
            tooltip: 'Xóa mục tiêu',
            onPressed: () => _confirmDelete(context, goal),
            icon: const Icon(Icons.delete_outline_rounded, color: kDanger, size: 20),
          ),
        ]),
        const SizedBox(height: 14),
        ClipRRect(borderRadius: BorderRadius.circular(20), child: LinearProgressIndicator(value: percent, minHeight: 8, backgroundColor: const Color(0xFFE5E7EB), valueColor: AlwaysStoppedAnimation<Color>(color))),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: _SmallGoalMoney(title: 'ĐÃ TÍCH LŨY', amount: goal.currentAmount)),
          Expanded(child: _SmallGoalMoney(title: 'CÒN THIẾU', amount: goal.remainingAmount, danger: true)),
        ]),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => _showAddMoney(context, goal),
          icon: const Icon(Icons.add),
          label: Text(AppText.tr(context, 'Thêm tiền vào mục tiêu')),
        ),
      ]),
    );
  }

  static Future<void> _confirmDelete(BuildContext context, GoalModel goal) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(AppText.tr(context, 'Xóa mục tiêu?')),
        content: Text('Bạn có chắc muốn xóa mục tiêu "${goal.name}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Hủy'))),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: Text(AppText.tr(context, 'Xóa'))),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final app = context.read<AppProvider>();
    final deleted = await app.deleteGoal(goal.id);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(deleted ? 'Đã xóa mục tiêu' : (app.errorMessage ?? 'Không thể xóa mục tiêu'))),
    );
  }

  static void _showAddMoney(BuildContext context, GoalModel goal) {
    final controller = TextEditingController();
    String? selectedWalletId;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) {
          final app = context.watch<AppProvider>();
          final wallets = app.wallets.where((wallet) => wallet.userId == goal.userId).toList();
          if (selectedWalletId == null && wallets.isNotEmpty) {
            selectedWalletId = wallets.first.id;
          }
          WalletModel? selectedWallet;
          for (final wallet in wallets) {
            if (wallet.id == selectedWalletId) {
              selectedWallet = wallet;
              break;
            }
          }
          final amount = AppFormatters.parseMoney(controller.text);
          final hasEnoughBalance = selectedWallet != null && amount > 0 && amount <= selectedWallet.balance;
          final isOverGoal = amount > goal.remainingAmount && goal.remainingAmount > 0;

          return Padding(
            padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
            child: SingleChildScrollView(
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text("${AppText.tr(context, 'Thêm tiền')}: ${goal.name}", style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Text(
                  AppText.tr(context, 'Số tiền thêm vào sẽ được trừ trực tiếp từ ví nguồn và lưu thành một giao dịch tiết kiệm.'),
                  style: const TextStyle(color: kMuted, height: 1.45),
                ),
                const SizedBox(height: 16),
                if (wallets.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: kDanger.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: kDanger.withOpacity(0.18)),
                    ),
                    child: Text(
                      AppText.tr(context, 'Bạn chưa có ví nào để trích tiền vào mục tiêu.'),
                      style: const TextStyle(color: kDanger, fontWeight: FontWeight.w700),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    value: selectedWalletId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: AppText.tr(context, 'Ví nguồn'),
                      prefixIcon: const Icon(Icons.account_balance_wallet_outlined),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(18)),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
                      ),
                    ),
                    items: wallets
                        .map(
                          (wallet) => DropdownMenuItem<String>(
                            value: wallet.id,
                            child: Text('${wallet.name} • ${AppFormatters.money(wallet.balance)}'),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setModalState(() => selectedWalletId = value),
                  ),
                const SizedBox(height: 12),
                CustomTextField(
                  controller: controller,
                  label: 'Số tiền',
                  hintText: '1,000,000',
                  prefixIcon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                  inputFormatters: const [MoneyInputFormatter()],
                  helperText: amountInVietnamese(controller.text),
                  onChanged: (_) => setModalState(() {}),
                ),
                const SizedBox(height: 10),
                Row(children: [
                  Expanded(
                    child: _GoalTransferInfo(
                      title: 'CÒN THIẾU',
                      value: AppFormatters.money(goal.remainingAmount),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _GoalTransferInfo(
                      title: 'SỐ DƯ VÍ',
                      value: selectedWallet == null ? '--' : AppFormatters.money(selectedWallet.balance),
                      danger: selectedWallet != null && amount > selectedWallet.balance,
                    ),
                  ),
                ]),
                if (amount > 0 && !hasEnoughBalance && selectedWallet != null) ...[
                  const SizedBox(height: 8),
                  Text(AppText.tr(context, 'Số dư ví không đủ để thêm vào mục tiêu.'), style: const TextStyle(color: kDanger, fontWeight: FontWeight.w700, fontSize: 12)),
                ],
                if (amount > 0 && isOverGoal) ...[
                  const SizedBox(height: 8),
                  Text(AppText.tr(context, 'Số tiền thêm vào không được vượt quá số tiền còn thiếu.'), style: const TextStyle(color: kDanger, fontWeight: FontWeight.w700, fontSize: 12)),
                ],
                const SizedBox(height: 16),
                CustomButton(
                  text: 'Lưu',
                  onPressed: wallets.isEmpty
                      ? null
                      : () async {
                          final amount = AppFormatters.parseMoney(controller.text);
                          final walletId = selectedWalletId;
                          if (walletId == null || walletId.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(AppText.tr(context, 'Vui lòng chọn ví nguồn'))),
                            );
                            return;
                          }

                          final app = context.read<AppProvider>();
                          final ok = await app.addMoneyToGoal(
                            goalId: goal.id,
                            walletId: walletId,
                            amount: amount,
                          );
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(ok
                                  ? AppText.tr(context, 'Đã thêm tiền vào mục tiêu và trừ số dư ví')
                                  : (app.errorMessage ?? AppText.tr(context, 'Không thể thêm tiền vào mục tiêu'))),
                            ),
                          );
                          if (ok) Navigator.pop(context);
                        },
                ),
              ]),
            ),
          );
        },
      ),
    );
  }
}


class _GoalTransferInfo extends StatelessWidget {
  final String title;
  final String value;
  final bool danger;

  const _GoalTransferInfo({
    required this.title,
    required this.value,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppText.tr(context, title), style: const TextStyle(color: kMuted, fontSize: 10, fontWeight: FontWeight.w900)),
        const SizedBox(height: 5),
        Text(value, style: TextStyle(color: danger ? kDanger : kText, fontWeight: FontWeight.w900, fontSize: 12)),
      ]),
    );
  }
}

class _SmallGoalMoney extends StatelessWidget {
  final String title;
  final double amount;
  final bool danger;
  const _SmallGoalMoney({required this.title, required this.amount, this.danger = false});
  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(AppText.tr(context, title), style: const TextStyle(color: kMuted, fontSize: 10, fontWeight: FontWeight.w900)), const SizedBox(height: 4), Text(AppFormatters.money(amount), style: TextStyle(color: danger ? kDanger : kText, fontWeight: FontWeight.w900, fontSize: 12))]);
  }
}

class _AddGoalSheet extends StatefulWidget {
  const _AddGoalSheet();
  @override
  State<_AddGoalSheet> createState() => _AddGoalSheetState();
}

class _AddGoalSheetState extends State<_AddGoalSheet> {
  final _name = TextEditingController();
  final _target = TextEditingController();
  final _current = TextEditingController(text: '0');
  DateTime _deadline = DateTime.now().add(const Duration(days: 180));

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    _current.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final app = context.read<AppProvider>();
    final ok = await app.addGoal(name: _name.text.trim(), targetAmount: AppFormatters.parseMoney(_target.text), currentAmount: AppFormatters.parseMoney(_current.text), deadline: _deadline, icon: 'flag', color: '#009966');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ok ? 'Đã thêm mục tiêu' : (app.errorMessage ?? 'Không thể thêm mục tiêu'))));
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 20, right: 20, bottom: MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(AppText.tr(context, 'Thêm mục tiêu mới'), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
        const SizedBox(height: 16),
        CustomTextField(controller: _name, label: 'Tên mục tiêu', hintText: 'Du lịch Nhật', prefixIcon: Icons.flag_outlined),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _target,
          label: 'Số tiền mục tiêu',
          hintText: '50,000,000',
          prefixIcon: Icons.payments_outlined,
          keyboardType: TextInputType.number,
          inputFormatters: const [MoneyInputFormatter()],
          helperText: amountInVietnamese(_target.text),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        CustomTextField(
          controller: _current,
          label: 'Đã tích lũy',
          hintText: '0',
          prefixIcon: Icons.savings_outlined,
          keyboardType: TextInputType.number,
          inputFormatters: const [MoneyInputFormatter()],
          helperText: amountInVietnamese(_current.text),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 12),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const CategoryIconBubble(icon: Icons.calendar_month_outlined),
          title: Text(AppText.tr(context, 'Hạn chót')),
          subtitle: Text(AppFormatters.date(_deadline)),
          onTap: () async {
            final picked = await showDatePicker(context: context, initialDate: _deadline, firstDate: DateTime.now(), lastDate: DateTime(2035));
            if (picked != null) setState(() => _deadline = picked);
          },
        ),
        const SizedBox(height: 16),
        CustomButton(text: 'Lưu mục tiêu', onPressed: _save),
      ]),
    );
  }
}
