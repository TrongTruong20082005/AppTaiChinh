import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() => _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  TransactionType? _filterType;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final transactions = _filterType == null
        ? app.transactions
        : app.transactions.where((item) => item.type == _filterType).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Lịch sử giao dịch'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddTransactionScreen())),
            icon: const Icon(Icons.add_circle_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Row(
            children: [
              ChoiceChip(label: const Text('Tất cả'), selected: _filterType == null, onSelected: (_) => setState(() => _filterType = null)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Chi tiêu'), selected: _filterType == TransactionType.expense, onSelected: (_) => setState(() => _filterType = TransactionType.expense)),
              const SizedBox(width: 8),
              ChoiceChip(label: const Text('Thu nhập'), selected: _filterType == TransactionType.income, onSelected: (_) => setState(() => _filterType = TransactionType.income)),
            ],
          ),
          const SizedBox(height: 18),
          if (transactions.isEmpty)
            Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22)),
              child: const Center(child: Text('Không có giao dịch phù hợp')),
            )
          else
            ...transactions.map(
              (transaction) => InkWell(
                onTap: () => _showDetail(context, transaction),
                borderRadius: BorderRadius.circular(20),
                child: TransactionCard(
                  transaction: transaction,
                  category: app.findCategory(transaction.categoryId),
                  wallet: app.findWallet(transaction.walletId),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showDetail(BuildContext context, TransactionModel transaction) {
    final app = context.read<AppProvider>();
    final category = app.findCategory(transaction.categoryId);
    final wallet = app.findWallet(transaction.walletId);
    final isIncome = transaction.type == TransactionType.income;
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(transaction.title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 10),
            Text('Loại: ${isIncome ? 'Thu nhập' : 'Chi tiêu'}'),
            Text('Số tiền: ${isIncome ? '+' : '-'}${AppFormatters.money(transaction.amount)}'),
            Text('Danh mục: ${category?.name ?? 'Danh mục'}'),
            Text('Ví: ${wallet?.name ?? 'Ví'}'),
            Text('Ngày: ${AppFormatters.date(transaction.date)}'),
            if (transaction.note.trim().isNotEmpty) Text('Ghi chú: ${transaction.note}'),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Đóng'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () async {
                      final ok = await app.deleteTransaction(transaction.id);
                      if (context.mounted) {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(ok ? 'Đã xóa giao dịch' : (app.errorMessage ?? 'Không thể xóa giao dịch'))),
                        );
                      }
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Xóa'),
                    style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE53935)),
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
