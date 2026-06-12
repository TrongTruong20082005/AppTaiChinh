import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class AddRecurringTransactionScreen extends StatefulWidget {
  const AddRecurringTransactionScreen({super.key});

  @override
  State<AddRecurringTransactionScreen> createState() => _AddRecurringTransactionScreenState();
}

class _AddRecurringTransactionScreenState extends State<AddRecurringTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  TransactionType _type = TransactionType.expense;
  CategoryModel? _category;
  WalletModel? _wallet;
  String _frequency = 'Hàng tháng';
  DateTime _nextDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_refresh);
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _nextDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (date != null) setState(() => _nextDate = date);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_category == null || _wallet == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Vui lòng chọn danh mục và ví')));
      return;
    }
    final amount = AppFormatters.parseMoney(_amountController.text);
    await context.read<AppProvider>().addRecurringTransaction(
      title: _titleController.text.trim(),
      amount: amount,
      type: _type,
      categoryId: _category!.id,
      walletId: _wallet!.id,
      frequency: _frequency,
      nextDate: _nextDate,
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã lưu giao dịch định kỳ')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final categories = app.categories.where((item) => item.type == _type).toList();
    if (_category == null && categories.isNotEmpty) _category = categories.first;
    if (_wallet == null && app.wallets.isNotEmpty) _wallet = app.wallets.first;

    return Scaffold(
      appBar: AppBar(title: const Text('Thêm giao dịch định kỳ')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF007A55), Color(0xFF009966)]),
                borderRadius: BorderRadius.circular(26),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Số tiền định kỳ', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 8),
                  Text(
                    _amountController.text.isEmpty ? '0 VND' : '${_amountController.text} VND',
                    style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    selected: _type == TransactionType.expense,
                    label: const Center(child: Text('Chi tiêu')),
                    onSelected: (_) => setState(() {
                      _type = TransactionType.expense;
                      _category = null;
                    }),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    selected: _type == TransactionType.income,
                    label: const Center(child: Text('Thu nhập')),
                    onSelected: (_) => setState(() {
                      _type = TransactionType.income;
                      _category = null;
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            CustomTextField(
              controller: _titleController,
              label: 'Tên dịch vụ',
              hintText: 'Ví dụ: Netflix, Internet, Lương...',
              prefixIcon: Icons.edit_outlined,
              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tên dịch vụ' : null,
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _amountController,
              label: 'Số tiền',
              hintText: '260.000',
              prefixIcon: Icons.payments_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: const [MoneyInputFormatter()],
              helperText: amountInVietnamese(_amountController.text),
              validator: (value) => AppFormatters.parseMoney(value ?? '') <= 0 ? 'Số tiền phải lớn hơn 0' : null,
            ),
            const SizedBox(height: 16),
            _WhiteCard(
              child: DropdownButtonFormField<CategoryModel>(
                value: _category,
                decoration: const InputDecoration(labelText: 'Danh mục', prefixIcon: Icon(Icons.category_outlined)),
                items: categories.map((category) => DropdownMenuItem(value: category, child: Text(category.name))).toList(),
                onChanged: (value) => setState(() => _category = value),
              ),
            ),
            const SizedBox(height: 12),
            _WhiteCard(
              child: DropdownButtonFormField<WalletModel>(
                value: _wallet,
                decoration: const InputDecoration(labelText: 'Ví thanh toán', prefixIcon: Icon(Icons.account_balance_wallet_outlined)),
                items: app.wallets.map((wallet) => DropdownMenuItem(value: wallet, child: Text(wallet.name))).toList(),
                onChanged: (value) => setState(() => _wallet = value),
              ),
            ),
            const SizedBox(height: 16),
            const Text('Tần suất lặp lại', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: ['Hàng ngày', 'Hàng tuần', 'Hàng tháng', 'Hàng năm'].map((value) {
                return ChoiceChip(
                  selected: _frequency == value,
                  label: Text(value),
                  onSelected: (_) => setState(() => _frequency = value),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(20),
              child: _WhiteCard(
                child: Row(
                  children: [
                    Icon(Icons.calendar_month_outlined, color: primary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Ngày bắt đầu', style: TextStyle(color: Color(0xFF6B7280), fontSize: 12)),
                          Text(AppFormatters.date(_nextDate), style: const TextStyle(fontWeight: FontWeight.w800)),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            CustomTextField(
              controller: _noteController,
              label: 'Ghi chú',
              hintText: 'Nhập ghi chú giao dịch này...',
              prefixIcon: Icons.notes_outlined,
              maxLines: 2,
            ),
            const SizedBox(height: 26),
            CustomButton(text: 'Lưu giao dịch định kỳ', icon: Icons.save_outlined, onPressed: _save),
          ],
        ),
      ),
    );
  }
}

class _WhiteCard extends StatelessWidget {
  final Widget child;
  const _WhiteCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
      child: child,
    );
  }
}
