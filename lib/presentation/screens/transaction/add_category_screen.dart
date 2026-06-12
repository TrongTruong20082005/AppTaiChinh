import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class AddCategoryScreen extends StatefulWidget {
  final TransactionType initialType;
  final CategoryModel? category;

  const AddCategoryScreen({super.key, this.initialType = TransactionType.expense, this.category});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  late TransactionType _type;
  String _icon = 'payments';
  String _color = '#009966';

  final _icons = const [
    'payments',
    'restaurant',
    'directions_bus',
    'shopping_bag',
    'receipt_long',
    'card_giftcard',
    'savings',
    'bank',
    'work',
    'more',
  ];

  final _colors = const [
    '#009966',
    '#00AA88',
    '#2F80ED',
    '#7B2CBF',
    '#C9184A',
    '#FF6B35',
    '#FFB000',
    '#111827',
  ];

  @override
  void initState() {
    super.initState();
    _type = widget.category?.type ?? widget.initialType;
    final category = widget.category;
    if (category != null) {
      _nameController.text = category.name;
      _icon = category.icon;
      _color = category.color;
    }
    _nameController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _nameController.removeListener(_refresh);
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final app = context.read<AppProvider>();
    final category = widget.category;
    final ok = category == null
        ? await app.addCategory(
            name: _nameController.text,
            type: _type,
            icon: _icon,
            color: _color,
          )
        : await app.updateCategory(
            id: category.id,
            name: _nameController.text,
            type: _type,
            icon: _icon,
            color: _color,
          );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ok ? (widget.category == null ? 'Đã lưu danh mục' : 'Đã cập nhật danh mục') : (app.errorMessage ?? 'Không thể lưu danh mục'))),
    );
    if (ok) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final selectedColor = AppFormatters.colorFromHex(_color);

    return Scaffold(
      appBar: AppBar(title: Text('${widget.category == null ? 'Tạo' : 'Sửa'} danh mục ${_type == TransactionType.income ? 'thu nhập' : 'chi tiêu'}')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(color: selectedColor, borderRadius: BorderRadius.circular(24)),
                child: Text(
                  'Loại: ${AppFormatters.transactionTypeText(_type)}',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28)),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: selectedColor.withOpacity(0.12),
                    child: Icon(AppFormatters.categoryIcon(_icon), color: selectedColor, size: 34),
                  ),
                  const SizedBox(height: 16),
                  const Text('BẢN XEM TRƯỚC', style: TextStyle(color: Color(0xFF6B7280), fontSize: 11)),
                  const SizedBox(height: 4),
                  Text(
                    _nameController.text.trim().isEmpty ? 'Tên danh mục' : _nameController.text.trim(),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            CustomTextField(
              controller: _nameController,
              label: 'Tên danh mục',
              hintText: _type == TransactionType.income ? 'Ví dụ: Lương, Thưởng...' : 'Ví dụ: Ăn uống, Di chuyển...',
              prefixIcon: Icons.edit_outlined,
              validator: (value) => value == null || value.trim().isEmpty ? 'Vui lòng nhập tên danh mục' : null,
            ),
            const SizedBox(height: 18),
            const Text('Loại danh mục', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ChoiceChip(
                    selected: _type == TransactionType.expense,
                    label: const Center(child: Text('Chi tiêu')),
                    onSelected: (_) => setState(() => _type = TransactionType.expense),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ChoiceChip(
                    selected: _type == TransactionType.income,
                    label: const Center(child: Text('Thu nhập')),
                    onSelected: (_) => setState(() => _type = TransactionType.income),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            const Text('Chọn biểu tượng', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _icons.map((icon) {
                final selected = _icon == icon;
                return InkWell(
                  onTap: () => setState(() => _icon = icon),
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: selected ? selectedColor : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: selected ? selectedColor : const Color(0xFFE5E7EB)),
                    ),
                    child: Icon(AppFormatters.categoryIcon(icon), color: selected ? Colors.white : selectedColor, size: 20),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 18),
            const Text('Màu sắc chủ đạo', style: TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _colors.map((colorHex) {
                final color = AppFormatters.colorFromHex(colorHex);
                final selected = _color == colorHex;
                return InkWell(
                  onTap: () => setState(() => _color = colorHex),
                  customBorder: const CircleBorder(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(color: selected ? Colors.black : Colors.white, width: selected ? 3 : 2),
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            Consumer<AppProvider>(
              builder: (context, app, _) => CustomButton(
                text: 'Lưu danh mục',
                icon: Icons.check_circle_outline,
                isLoading: app.isLoading,
                onPressed: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
