import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../screens/budget/budget_screen.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/finance_ui.dart';
import 'add_category_screen.dart';

class AddTransactionScreen extends StatefulWidget {
  final TransactionType initialType;
  final bool lockType;
  final String? initialWalletId;

  const AddTransactionScreen({
    super.key,
    this.initialType = TransactionType.expense,
    this.lockType = false,
    this.initialWalletId,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  late TransactionType _type;
  CategoryModel? _category;
  WalletModel? _wallet;
  DateTime _date = DateTime.now();
  String _amount = '';
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _type = widget.initialType;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final app = context.read<AppProvider>();
      if (app.wallets.isEmpty || app.categories.isEmpty) app.loadHomeData();
    });
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  double get _amountValue => AppFormatters.parseMoney(_amount);

  void _onAmountChanged(String value) {
    setState(() {
      _amount = value;
    });
  }


  void _changeType(TransactionType type) {
    if (widget.lockType) return;
    setState(() {
      _type = type;
      _category = null;
    });
  }

  Future<void> _save() async {
    final app = context.read<AppProvider>();
    if (_amountValue <= 0) {
      _message('Vui lòng nhập số tiền lớn hơn 0');
      return;
    }
    if (_category == null || _wallet == null) {
      _message('Vui lòng chọn danh mục và nguồn tiền');
      return;
    }

    if (_type == TransactionType.expense && _wallet != null && _amountValue > _wallet!.balance) {
      _message('Số dư ví không đủ. Vui lòng chọn ví khác hoặc nhập số tiền nhỏ hơn.');
      return;
    }

    final warning = _type == TransactionType.expense
        ? _budgetWarningBeforeSave(app, _category!, _amountValue)
        : null;

    if (warning != null) {
      final openBudget = await _showBudgetWarning(warning);
      if (!mounted) return;
      if (openBudget == true) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const BudgetScreen()),
        );
      } else {
        _message('Giao dịch chưa được lưu vì vượt ngân sách.');
      }
      return;
    }

    final ok = await app.addTransaction(
      walletId: _wallet!.id,
      categoryId: _category!.id,
      title: _category!.name,
      type: _type,
      amount: _amountValue,
      date: _date,
      note: _noteController.text.trim(),
    );
    if (!mounted) return;

    if (!ok) {
      _message(app.errorMessage ?? 'Không thể lưu giao dịch');
      return;
    }

    _message(widget.lockType && _type == TransactionType.income ? 'Đã nạp tiền vào ví' : 'Đã lưu giao dịch');
    if (mounted) Navigator.pop(context);
  }

  _BudgetWarningData? _budgetWarningBeforeSave(
    AppProvider app,
    CategoryModel category,
    double newAmount,
  ) {
    final budget = app.budgets.where((item) {
      return item.categoryId == category.id &&
          item.month == _date.month &&
          item.year == _date.year;
    }).cast<BudgetModel?>().firstWhere((item) => item != null, orElse: () => null);

    if (budget == null || budget.limitAmount <= 0) return null;

    final currentSpent = app.transactions.where((transaction) {
      return transaction.type == TransactionType.expense &&
          transaction.categoryId == category.id &&
          transaction.date.month == budget.month &&
          transaction.date.year == budget.year;
    }).fold<double>(0, (sum, item) => sum + item.amount);

    final afterSpent = currentSpent + newAmount;
    if (afterSpent <= budget.limitAmount) return null;

    return _BudgetWarningData(
      categoryName: category.name,
      limitAmount: budget.limitAmount,
      spentAfterSave: afterSpent,
    );
  }

  Future<bool?> _showBudgetWarning(_BudgetWarningData warning) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: const [kCardShadow],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 86,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Color(0xFFFF6B6B), Color(0xFFFFB3B3)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Center(
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.25),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    children: [
                      const Text(
                        'Cảnh báo vượt ngân sách!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: kText,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Giao dịch này sẽ làm danh mục ${warning.categoryName} vượt hạn mức trong tháng này. App sẽ không lưu giao dịch để tránh sai số liệu.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: kMuted, height: 1.45),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Hạn mức cho phép',
                              style: TextStyle(
                                color: kMuted,
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              AppFormatters.money(warning.limitAmount),
                              style: const TextStyle(
                                color: kDanger,
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: LinearProgressIndicator(
                                value: 1,
                                minHeight: 6,
                                backgroundColor: const Color(0xFFE5E7EB),
                                valueColor: const AlwaysStoppedAnimation<Color>(kDanger),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Dự kiến sau giao dịch: ${AppFormatters.money(warning.spentAfterSave)}',
                              style: const TextStyle(color: kMuted, fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kPrimary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Xem chi tiết',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          style: TextButton.styleFrom(
                            foregroundColor: kText,
                            backgroundColor: const Color(0xFFE9ECEF),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                          ),
                          child: const Text(
                            'Không lưu',
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _message(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final categories = app.categories.where((item) => item.type == _type).toList();
    if (_category == null && categories.isNotEmpty) _category = categories.first;
    if (_category != null && !categories.any((item) => item.id == _category!.id)) {
      _category = categories.isEmpty ? null : categories.first;
    }
    if (_wallet == null && app.wallets.isNotEmpty) {
      final preferredWallets = widget.initialWalletId == null
          ? <WalletModel>[]
          : app.wallets.where((item) => item.id == widget.initialWalletId).toList();
      _wallet = preferredWallets.isNotEmpty ? preferredWallets.first : app.wallets.first;
    }
    if (_wallet != null && !app.wallets.any((item) => item.id == _wallet!.id)) {
      _wallet = app.wallets.isEmpty ? null : app.wallets.first;
    }

    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 720;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.lockType && _type == TransactionType.income ? 'Nạp tiền' : 'Thêm giao dịch'),
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.close_rounded),
        ),
        actions: [
          IconButton(
            onPressed: _save,
            icon: const Icon(Icons.check_circle_outline, color: kPrimary),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.fromLTRB(18, 8, 18, compact ? 18 : 26),
          children: [
            if (!(widget.lockType && _type == TransactionType.income))
              _TypeSwitch(type: _type, onChanged: _changeType),
            SizedBox(height: compact ? 12 : 18),
            FinanceCard(
              padding: EdgeInsets.symmetric(
                horizontal: 18,
                vertical: compact ? 14 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.lockType && _type == TransactionType.income
                        ? 'SỐ TIỀN NẠP'
                        : (_type == TransactionType.income
                            ? 'SỐ TIỀN THU NHẬP'
                            : 'SỐ TIỀN GIAO DỊCH'),
                    style: const TextStyle(
                      color: kMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _amountController,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    inputFormatters: const [MoneyInputFormatter()],
                    onChanged: _onAmountChanged,
                    style: TextStyle(
                      color: kPrimary,
                      fontSize: compact ? 28 : 32,
                      fontWeight: FontWeight.w900,
                    ),
                    decoration: InputDecoration(
                      hintText: 'Nhập số tiền',
                      suffixText: 'đ',
                      suffixStyle: const TextStyle(
                        color: kPrimary,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    amountInVietnamese(_amountController.text),
                    style: const TextStyle(color: kMuted, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _CategoryPickerStrip(
              categories: categories,
              selected: _category,
              onSelected: (category) => setState(() => _category = category),
              onAdd: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddCategoryScreen(initialType: _type),
                  ),
                );
                if (mounted) {
                  await context.read<AppProvider>().loadHomeData();
                  setState(() => _category = null);
                }
              },
            ),
            const SizedBox(height: 12),
            _SelectRow(
              icon: Icons.calendar_month_outlined,
              label: 'Ngày giao dịch',
              value: 'Hôm nay, ${AppFormatters.date(_date)}',
              onTap: _pickDate,
            ),
            _SelectRow(
              icon: Icons.account_balance_wallet_outlined,
              label: widget.lockType && _type == TransactionType.income ? 'Ví nhận tiền' : 'Nguồn tiền',
              value: _wallet?.name ?? 'Chọn ví',
              onTap: () => _selectWallet(context, app.wallets),
            ),
            FinanceCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              child: TextField(
                controller: _noteController,
                maxLines: compact ? 1 : 2,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.notes_rounded),
                  labelText: 'Ghi chú',
                  hintText: 'Nhập ghi chú giao dịch...',
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
            const SizedBox(height: 18),
            CustomButton(
              text: widget.lockType && _type == TransactionType.income ? 'Lưu khoản nạp' : 'Lưu giao dịch',
              icon: Icons.save_outlined,
              isLoading: app.isLoading,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) setState(() => _date = date);
  }

  void _selectWallet(BuildContext context, List<WalletModel> wallets) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 24),
        children: wallets.map((wallet) {
          return ListTile(
            leading: CategoryIconBubble(icon: AppFormatters.walletIcon(wallet.type)),
            title: Text(wallet.name, style: const TextStyle(fontWeight: FontWeight.w800)),
            subtitle: Text(AppFormatters.money(wallet.balance)),
            onTap: () {
              setState(() => _wallet = wallet);
              Navigator.pop(context);
            },
          );
        }).toList(),
      ),
    );
  }
}

class _BudgetWarningData {
  final String categoryName;
  final double limitAmount;
  final double spentAfterSave;

  const _BudgetWarningData({
    required this.categoryName,
    required this.limitAmount,
    required this.spentAfterSave,
  });
}

class _CategoryPickerStrip extends StatelessWidget {
  final List<CategoryModel> categories;
  final CategoryModel? selected;
  final ValueChanged<CategoryModel> onSelected;
  final VoidCallback onAdd;

  const _CategoryPickerStrip({
    required this.categories,
    required this.selected,
    required this.onSelected,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Danh mục',
                style: TextStyle(fontWeight: FontWeight.w900, color: kText),
              ),
            ),
            TextButton(
              onPressed: onAdd,
              style: TextButton.styleFrom(
                foregroundColor: kPrimary,
                padding: EdgeInsets.zero,
              ),
              child: const Text(
                'Tất cả',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (categories.isEmpty)
          FinanceCard(
            radius: 22,
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Chưa có danh mục. Hãy thêm danh mục trước khi lưu giao dịch.',
                    style: TextStyle(color: kMuted, height: 1.4),
                  ),
                ),
                IconButton(
                  onPressed: onAdd,
                  icon: const Icon(Icons.add_circle_outline, color: kPrimary),
                ),
              ],
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ...categories.map((category) {
                  final isSelected = selected?.id == category.id;
                  final color = AppFormatters.colorFromHex(category.color);
                  return Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () => onSelected(category),
                      borderRadius: BorderRadius.circular(22),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 68,
                        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 6),
                        decoration: BoxDecoration(
                          color: isSelected ? color.withOpacity(0.14) : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? color : Colors.transparent,
                            width: 1.3,
                          ),
                          boxShadow: const [kCardShadow],
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CategoryIconBubble(category: category, size: 38),
                            const SizedBox(height: 6),
                            Text(
                              category.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: isSelected ? color : kText,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
                InkWell(
                  onTap: onAdd,
                  borderRadius: BorderRadius.circular(22),
                  child: Container(
                    width: 60,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [kCardShadow],
                    ),
                    child: const Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircleAvatar(
                          radius: 18,
                          backgroundColor: Color(0xFFF0FDF4),
                          child: Icon(Icons.add_rounded, color: kPrimary, size: 19),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Thêm',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TypeSwitch extends StatelessWidget {
  final TransactionType type;
  final ValueChanged<TransactionType> onChanged;

  const _TypeSwitch({required this.type, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: const Color(0xFFE9ECEF),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        children: [
          _TypeItem(
            label: 'Chi tiêu',
            selected: type == TransactionType.expense,
            onTap: () => onChanged(TransactionType.expense),
          ),
          _TypeItem(
            label: 'Thu nhập',
            selected: type == TransactionType.income,
            onTap: () => onChanged(TransactionType.income),
          ),
        ],
      ),
    );
  }
}

class _TypeItem extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeItem({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            color: selected ? kPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : kText,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SelectRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _SelectRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: FinanceCard(
        radius: 20,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: onTap,
        child: Row(
          children: [
            CategoryIconBubble(icon: icon, size: 42),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label.toUpperCase(),
                    style: const TextStyle(
                      color: kMuted,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(value, style: const TextStyle(fontWeight: FontWeight.w900)),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: kMuted),
          ],
        ),
      ),
    );
  }
}

class _NumberPad extends StatelessWidget {
  final ValueChanged<String> onTap;
  final bool compact;

  const _NumberPad({required this.onTap, required this.compact});

  @override
  Widget build(BuildContext context) {
    final keys = [
      '7', '8', '9', '/',
      '4', '5', '6', 'x',
      '1', '2', '3', '-',
      '0', '000', '.', '+',
    ];
    final buttons = keys.map((key) {
      final isOp = ['/', 'x', '-', '+'].contains(key);
      return InkWell(
        onTap: isOp ? null : () => onTap(key),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: isOp ? const Color(0xFFE1FAEF) : Colors.white,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Center(
            child: Text(
              key,
              style: TextStyle(
                color: isOp ? kPrimary : kText,
                fontWeight: FontWeight.w900,
                fontSize: 16,
              ),
            ),
          ),
        ),
      );
    }).toList();
    buttons.add(
      InkWell(
        onTap: () => onTap('del'),
        borderRadius: BorderRadius.circular(18),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFFFD8D8),
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Icon(Icons.backspace_outlined, color: kDanger, size: 18),
        ),
      ),
    );
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 10,
      mainAxisSpacing: 10,
      childAspectRatio: compact ? 2.25 : 1.9,
      children: buttons,
    );
  }
}
