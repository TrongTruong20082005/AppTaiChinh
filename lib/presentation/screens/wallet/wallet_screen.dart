import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/finance_ui.dart';
import '../transaction/add_transaction_screen.dart';
import 'add_wallet_screen.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wallets = app.wallets;
    final cashWallet = _findWallet(wallets, const ['w003'], const ['tiền mặt', 'tien mat']);
    final primaryWallet = _findWallet(wallets, const ['w001'], const ['ví chính', 'vi chinh']);
    final momoWallet = _findWallet(wallets, const ['w004'], const ['ví momo', 'vi momo', 'momo']);
    final savingWallet = _findWallet(wallets, const ['w002'], const ['tiết kiệm', 'tiet kiem']);
    final visibleWallets = [
      if (cashWallet != null) cashWallet,
      if (primaryWallet != null) primaryWallet,
      if (momoWallet != null) momoWallet,
    ];
    final extraWallets = wallets.where((wallet) {
      return !visibleWallets.any((item) => item.id == wallet.id) &&
          (savingWallet == null || wallet.id != savingWallet.id);
    }).toList();
    final walletPageTotal = visibleWallets.fold<double>(0, (sum, item) => sum + item.balance);
    final recent = app.transactions.take(2).toList();

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: RefreshIndicator(
          color: kPrimary,
          onRefresh: app.loadHomeData,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 110),
            children: [
              Padding(
                padding: EdgeInsets.only(left: 2, bottom: 8),
                child: Text(
                  AppText.tr(context, 'Ví của tôi'),
                  style: TextStyle(
                    color: Color(0xFF98A2B3),
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              HeaderTitle(
                title: AppText.tr(context, 'Danh sách Ví'),
                onProfileTap: () => app.setBottomIndex(4),
                onBell: () => _showInfo(
                  context,
                  AppText.tr(context, 'Thông báo ví'),
                  AppText.tr(context, 'Mục Ví được tách riêng với Trang chủ để quản lý chi tiết các tài khoản sử dụng hằng ngày.'),
                ),
              ),
              const SizedBox(height: 10),
              BalanceHeroCard(
                label: AppText.tr(context, 'Tổng số dư'),
                amount: walletPageTotal,
                footer: AppText.tr(context, '+ 12.5% so với tháng trước'),
                showGraph: true,
              ),
              const SizedBox(height: 18),
              SectionHeader(
                title: AppText.tr(context, 'Tài khoản của bạn'),
                action: AppText.tr(context, 'Xem tất cả'),
                onTap: () => _showInfo(
                  context,
                  'Tài khoản của bạn',
                  AppText.tr(context, 'Trang này ưu tiên hiển thị Tiền mặt, Ví chính và Ví Momo như mẫu bạn yêu cầu.'),
                ),
              ),
              const SizedBox(height: 10),
              if (cashWallet != null) ...[
                _CompactWalletCard(wallet: cashWallet, subtitle: AppText.tr(context, 'Ví mặc định cho tiêu dùng')),
                const SizedBox(height: 12),
              ],
              if (primaryWallet != null) ...[
                _PrimaryWalletCard(wallet: primaryWallet),
                const SizedBox(height: 12),
              ],
              if (momoWallet != null) ...[
                _CompactWalletCard(wallet: momoWallet, subtitle: AppText.tr(context, 'Thanh toán hóa đơn')),
                const SizedBox(height: 12),
              ],
              ...extraWallets.map(
                (wallet) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _CompactWalletCard(
                    wallet: wallet,
                    subtitle: _subtitleForWallet(wallet),
                  ),
                ),
              ),
              _AddWalletDashedButton(
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AddWalletScreen()),
                  );
                  if (context.mounted) {
                    context.read<AppProvider>().loadHomeData();
                  }
                },
              ),
              const SizedBox(height: 22),
              SectionHeader(title: AppText.tr(context, 'Hoạt động gần đây')),
              const SizedBox(height: 10),
              if (recent.isEmpty)
                EmptyState(
                  icon: Icons.receipt_long_outlined,
                  message: AppText.tr(context, 'Chưa có hoạt động ví gần đây.'),
                )
              else
                FinanceCard(
                  padding: EdgeInsets.zero,
                  radius: 24,
                  child: Column(
                    children: recent.map((transaction) {
                      final category = app.findCategory(transaction.categoryId);
                      return _RecentWalletActivity(
                        transaction: transaction,
                        category: category,
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static WalletModel? _findWallet(
    List<WalletModel> wallets,
    List<String> ids,
    List<String> names,
  ) {
    for (final wallet in wallets) {
      final normalized = wallet.name.trim().toLowerCase();
      if (ids.contains(wallet.id) || names.contains(normalized)) {
        return wallet;
      }
    }
    return null;
  }

  static String _subtitleForWallet(WalletModel wallet) {
    switch (wallet.type) {
      case WalletType.cash:
        return 'Ví mặc định cho tiêu dùng';
      case WalletType.bank:
        return 'Tài khoản ngân hàng';
      case WalletType.eWallet:
        return 'Thanh toán hóa đơn';
      case WalletType.saving:
        return 'Tài khoản tiết kiệm';
      case WalletType.other:
        return 'Tài khoản khác';
    }
  }

  static void _showInfo(BuildContext context, String title, String message) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(AppText.tr(context, title)),
        content: Text(AppText.tr(context, message)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(AppText.tr(context, 'Đóng')),
          ),
        ],
      ),
    );
  }
}

class _CompactWalletCard extends StatelessWidget {
  final WalletModel wallet;
  final String subtitle;

  const _CompactWalletCard({required this.wallet, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final color = AppFormatters.colorFromHex(wallet.color);
    return FinanceCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: () => _WalletActions.open(context, wallet),
      child: Row(
        children: [
          CategoryIconBubble(
            icon: AppFormatters.walletIcon(wallet.type),
            color: color,
            size: 40,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  wallet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: kText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppText.tr(context, subtitle),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: kMuted,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              AppFormatters.money(wallet.balance),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                color: kText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrimaryWalletCard extends StatefulWidget {
  final WalletModel wallet;

  const _PrimaryWalletCard({required this.wallet});

  @override
  State<_PrimaryWalletCard> createState() => _PrimaryWalletCardState();
}

class _PrimaryWalletCardState extends State<_PrimaryWalletCard> {
  bool _showAccountNumber = false;
  String _accountNumber = '';

  @override
  void initState() {
    super.initState();
    _loadAccountNumber();
  }

  Future<void> _loadAccountNumber() async {
    final number = await SqliteDatabase.instance.getWalletAccountNumber(widget.wallet.id);
    if (!mounted) return;
    setState(() => _accountNumber = number);
  }

  String _maskAccount(String value) {
    if (value.length <= 4) return '**** $value';
    return '**** ${value.substring(value.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    final color = AppFormatters.colorFromHex(widget.wallet.color);
    final accountNumber = _accountNumber;
    final displayAccountNumber = accountNumber.isEmpty
        ? '••••'
        : (_showAccountNumber ? accountNumber : _maskAccount(accountNumber));

    return InkWell(
      onTap: () => _WalletActions.open(context, widget.wallet),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 15, 16, 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color.withOpacity(0.98), const Color(0xFF00563F)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [kCardShadow],
        ),
        child: Stack(
          children: [
            Positioned(
              right: -6,
              top: 0,
              child: Opacity(
                opacity: 0.09,
                child: Icon(
                  AppFormatters.walletIcon(widget.wallet.type),
                  size: 104,
                  color: Colors.white,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        widget.wallet.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFF18B97E),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Text(
                        'MẶC ĐỊNH',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        displayAccountNumber,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.1,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => setState(() => _showAccountNumber = !_showAccountNumber),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          _showAccountNumber ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                          size: 18,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'Số dư khả dụng',
                  style: TextStyle(
                    color: Colors.white60,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  AppFormatters.money(widget.wallet.balance),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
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

class _AddWalletDashedButton extends StatelessWidget {
  final VoidCallback onTap;

  const _AddWalletDashedButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        height: 56,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC9D1D8)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 10,
              backgroundColor: Color(0xFFF0F2F5),
              child: Icon(Icons.add, size: 14, color: kMuted),
            ),
            const SizedBox(width: 8),
            Text(
              AppText.tr(context, 'Thêm ví mới'),
              style: const TextStyle(fontWeight: FontWeight.w800, color: kText),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecentWalletActivity extends StatelessWidget {
  final TransactionModel transaction;
  final CategoryModel? category;

  const _RecentWalletActivity({required this.transaction, this.category});

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? kPrimary : kDanger;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          CategoryIconBubble(category: category, color: color),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 3),
                Text(
                  AppFormatters.date(transaction.date),
                  style: const TextStyle(color: kMuted, fontSize: 11),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Text(
            '${isIncome ? '+' : '-'}${AppFormatters.money(transaction.amount)}',
            style: TextStyle(color: color, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

class _WalletActions {
  static void open(BuildContext context, WalletModel wallet) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              wallet.name,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              'Số dư: ${AppFormatters.money(wallet.balance)}',
              style: const TextStyle(color: kMuted),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AddTransactionScreen(
                            initialType: TransactionType.income,
                            lockType: true,
                            initialWalletId: wallet.id,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.add),
                    label: const Text('Nạp tiền'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                    label: const Text('Đóng'),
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
