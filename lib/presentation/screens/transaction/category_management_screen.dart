import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import 'add_category_screen.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() => _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  TransactionType _type = TransactionType.expense;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final primary = Theme.of(context).colorScheme.primary;
    final categories = app.categories.where((item) => item.type == _type).toList();

    return Scaffold(
      appBar: AppBar(title: Text('Quản lý danh mục - ${AppFormatters.transactionTypeText(_type)}')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
        children: [
          Container(
            height: 48,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(color: const Color(0xFFE9ECEF), borderRadius: BorderRadius.circular(18)),
            child: Row(
              children: [
                Expanded(
                  child: _TypeTab(
                    label: 'Chi tiêu',
                    selected: _type == TransactionType.expense,
                    onTap: () => setState(() => _type = TransactionType.expense),
                  ),
                ),
                Expanded(
                  child: _TypeTab(
                    label: 'Thu nhập',
                    selected: _type == TransactionType.income,
                    onTap: () => setState(() => _type = TransactionType.income),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          ...categories.map((category) {
            final color = AppFormatters.colorFromHex(category.color, fallback: primary);
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.12),
                  child: Icon(AppFormatters.categoryIcon(category.icon), color: color),
                ),
                title: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                subtitle: Text(_type == TransactionType.income ? 'Thu nhập cố định hoặc phát sinh' : 'Khoản chi tiêu cá nhân'),
                trailing: IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _showCategoryDetail(context, category),
                ),
                onTap: () => _showCategoryDetail(context, category),
              ),
            );
          }),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF006B4A), Color(0xFF009966)]),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Row(
              children: [
                Icon(Icons.trending_up_rounded, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Mẹo tài chính: Tạo danh mục cụ thể giúp bạn theo dõi đúng thói quen thu chi hằng tháng.',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primary,
        foregroundColor: Colors.white,
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddCategoryScreen(initialType: _type)),
        ),
        icon: const Icon(Icons.add_circle_outline),
        label: Text('Thêm danh mục ${_type == TransactionType.income ? 'thu nhập' : 'chi tiêu'}'),
      ),
    );
  }

  void _showCategoryDetail(BuildContext context, CategoryModel category) {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final color = AppFormatters.colorFromHex(category.color);
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: color.withOpacity(0.12),
                    child: Icon(AppFormatters.categoryIcon(category.icon), color: color),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                        Text(AppFormatters.transactionTypeText(category.type), style: const TextStyle(color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const Text(
                'Danh mục này được dùng trong thêm giao dịch, báo cáo, ngân sách và giao dịch định kỳ. Nếu đã có dữ liệu phát sinh, app sẽ không cho xóa để tránh sai số liệu.',
                style: TextStyle(height: 1.45),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AddCategoryScreen(initialType: category.type, category: category)),
                        );
                        if (context.mounted) context.read<AppProvider>().loadHomeData();
                      },
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Sửa'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50, foregroundColor: Colors.red.shade700, elevation: 0),
                      onPressed: () async {
                        Navigator.pop(sheetContext);
                        final ok = await _confirmDeleteCategory(context, category);
                        if (ok != true || !context.mounted) return;
                        final app = context.read<AppProvider>();
                        final deleted = await app.deleteCategory(category.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(deleted ? 'Đã xóa danh mục' : (app.errorMessage ?? 'Không thể xóa danh mục'))),
                        );
                      },
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Xóa'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Future<bool?> _confirmDeleteCategory(BuildContext context, CategoryModel category) {
    return showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Xóa danh mục?'),
        content: Text('Bạn có chắc muốn xóa danh mục "${category.name}" không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(onPressed: () => Navigator.pop(context, true), child: const Text('Xóa')),
        ],
      ),
    );
  }
}

class _TypeTab extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _TypeTab({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: selected ? Colors.white : const Color(0xFF4B5563),
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}
