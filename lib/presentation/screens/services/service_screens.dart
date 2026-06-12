import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../data/data.dart';
import '../../providers/app_provider.dart';
import '../../utils/app_formatters.dart';
import '../../utils/app_text.dart';
import '../../widgets/finance_ui.dart';

class PhoneTopUpScreen extends StatefulWidget {
  const PhoneTopUpScreen({super.key});

  @override
  State<PhoneTopUpScreen> createState() => _PhoneTopUpScreenState();
}

class _PhoneTopUpScreenState extends State<PhoneTopUpScreen> {
  final TextEditingController _phoneController = TextEditingController();

  final List<_CarrierOption> _carriers = const [
    _CarrierOption(
      name: 'Viettel',
      shortName: 'VT',
      icon: Icons.wifi_calling_3_rounded,
      primaryColor: Color(0xFF0F9D74),
      secondaryColor: Color(0xFFE5F7F0),
    ),
    _CarrierOption(
      name: 'MobiFone',
      shortName: 'MB',
      icon: Icons.sim_card_rounded,
      primaryColor: Color(0xFF0F63B6),
      secondaryColor: Color(0xFFEAF3FF),
      accentColor: Color(0xFFEA4335),
    ),
    _CarrierOption(
      name: 'VinaPhone',
      shortName: 'VN',
      icon: Icons.network_cell_rounded,
      primaryColor: Color(0xFF1E73BE),
      secondaryColor: Color(0xFFEAF4FF),
    ),
    _CarrierOption(
      name: 'Vietnamobile',
      shortName: 'VM',
      icon: Icons.signal_cellular_alt_rounded,
      primaryColor: Color(0xFFF2A10A),
      secondaryColor: Color(0xFFFFF5DF),
      accentColor: Color(0xFF1277C0),
    ),
  ];
  final List<int> _amounts = const [10000, 20000, 50000, 100000, 200000, 500000];

  int _selectedCarrier = 0;
  int _selectedAmount = 20000;
  int _selectedWallet = 0;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _phoneController.text = '84901234567';
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wallets = _paymentWallets(app.wallets);
    final recentTopUps = _extractRecentTopUps(app.transactions);
    final discountPrice = (_selectedAmount * 0.98).round();
    if (_selectedWallet >= wallets.length && wallets.isNotEmpty) {
      _selectedWallet = 0;
    }

    return _ServicePageFrame(
      title: 'Nạp tiền điện thoại',
      subtitle: 'Nhanh chóng, tiện lợi và bảo mật tuyệt đối.',
      actionLabel: 'Tiếp tục',
      isBusy: _isSubmitting,
      onAction: () => _submit(wallets),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FinanceCard(
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppText.tr(context, 'Số điện thoại'), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kMuted)),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFB),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE8EDF2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.phone_outlined, color: kMuted),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            hintText: 'Nhập số điện thoại',
                            border: InputBorder.none,
                            isDense: true,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.contact_phone_outlined, color: kPrimary),
                      ),
                    ],
                  ),
                ),
                if (recentTopUps.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text(
                    'Số đã nạp gần đây',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: kMuted),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 74,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: recentTopUps.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 10),
                      itemBuilder: (context, index) {
                        final item = recentTopUps[index];
                        final selected = _phoneController.text.trim() == item.number;
                        return InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () => _selectRecentNumber(item),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 164,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: selected ? const Color(0xFFEFFBF6) : Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(color: selected ? kPrimary : const Color(0xFFE6ECF1), width: selected ? 1.5 : 1),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  item.number,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w900, color: kText, fontSize: 17),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF4F7F9),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    item.carrier,
                                    style: const TextStyle(fontSize: 10, color: kMuted, fontWeight: FontWeight.w800),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('THANH TOÁN TỪ'),
          const SizedBox(height: 10),
          _WalletSourceSelector(
            wallets: wallets,
            selectedIndex: _selectedWallet,
            onSelected: (index) => setState(() => _selectedWallet = index),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('NHÀ MẠNG'),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _carriers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.25,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
            ),
            itemBuilder: (context, index) {
              final item = _carriers[index];
              final selected = index == _selectedCarrier;
              return InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => setState(() => _selectedCarrier = index),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: selected ? item.primaryColor : const Color(0xFFE6ECF1), width: selected ? 2 : 1),
                    boxShadow: const [kCardShadow],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          color: item.secondaryColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Icon(item.icon, color: item.primaryColor, size: 24),
                            Positioned(
                              bottom: 10,
                              child: Text(
                                item.shortName,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: item.accentColor ?? item.primaryColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        item.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 15,
                          color: selected ? item.primaryColor : kText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          const _SectionLabel('MỆNH GIÁ NẠP'),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _amounts.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.26,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final amount = _amounts[index];
              final selected = amount == _selectedAmount;
              return _SelectableCard(
                selected: selected,
                onTap: () => setState(() => _selectedAmount = amount),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppFormatters.money(amount.toDouble()),
                      style: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: selected ? kPrimary : kText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Giá: ${AppFormatters.money(discountPriceForAmount(amount).toDouble())}',
                      style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          FinanceCard(
            color: const Color(0xFFEFFBF6),
            radius: 22,
            child: Row(
              children: [
                const CategoryIconBubble(icon: Icons.local_offer_outlined, color: kPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppText.tr(context, 'Ưu đãi đang áp dụng'), style: const TextStyle(fontWeight: FontWeight.w900)),
                      const SizedBox(height: 4),
                      Text(
                        'Nạp ${AppFormatters.money(_selectedAmount.toDouble())} chỉ còn ${AppFormatters.money(discountPrice.toDouble())}.',
                        style: const TextStyle(color: kMuted, height: 1.35),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _selectRecentNumber(_RecentTopUpContact item) {
    setState(() {
      _phoneController.text = item.number;
      final carrierIndex = _carriers.indexWhere((carrier) => carrier.name == item.carrier);
      if (carrierIndex >= 0) {
        _selectedCarrier = carrierIndex;
      }
    });
  }

  List<_RecentTopUpContact> _extractRecentTopUps(List<TransactionModel> transactions) {
    final items = <_RecentTopUpContact>[];
    final seen = <String>{};
    final sorted = List<TransactionModel>.from(transactions)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    for (final transaction in sorted) {
      final item = _recentTopUpFromTransaction(transaction);
      if (item == null) continue;
      final key = '${item.number}|${item.carrier}';
      if (seen.add(key)) {
        items.add(item);
      }
      if (items.length >= 6) break;
    }
    return items;
  }

  _RecentTopUpContact? _recentTopUpFromTransaction(TransactionModel transaction) {
    final note = transaction.note.trim();
    if (note.startsWith('PHONE_TOPUP|')) {
      final parts = note.split('|');
      if (parts.length >= 3 && parts[1].isNotEmpty && parts[2].isNotEmpty) {
        return _RecentTopUpContact(number: parts[1], carrier: parts[2]);
      }
    }

    final titleMatch = RegExp(r'(\d{9,11})').firstMatch(transaction.title);
    final noteCarrier = _carriers.where((carrier) => note.contains(carrier.name)).map((e) => e.name).cast<String?>().firstWhere((e) => e != null, orElse: () => null);
    if (titleMatch != null && noteCarrier != null) {
      return _RecentTopUpContact(number: titleMatch.group(1)!, carrier: noteCarrier);
    }
    return null;
  }

  int discountPriceForAmount(int amount) => (amount * 0.98).round();

  Future<void> _submit(List<WalletModel> wallets) async {
    final phone = _phoneController.text.trim();
    if (phone.isEmpty) {
      _showMessage('Vui lòng nhập số điện thoại cần nạp.');
      return;
    }
    if (wallets.isEmpty) {
      _showMessage('Hiện chưa có ví để thực hiện giao dịch.');
      return;
    }

    final carrier = _carriers[_selectedCarrier];
    final wallet = wallets[_selectedWallet];
    final amount = discountPriceForAmount(_selectedAmount).toDouble();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(AppText.tr(context, 'Xác nhận nạp tiền')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DialogLine(label: 'Số điện thoại', value: phone),
            _DialogLine(label: 'Nhà mạng', value: carrier.name),
            _DialogLine(label: 'Mệnh giá', value: AppFormatters.money(_selectedAmount.toDouble())),
            _DialogLine(label: 'Thanh toán', value: AppFormatters.money(amount)),
            _DialogLine(label: 'Nguồn tiền', value: wallet.name),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Đóng'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.tr(context, 'Xác nhận')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    final app = context.read<AppProvider>();
    final success = await app.addTransaction(
      walletId: wallet.id,
      categoryId: _resolveExpenseCategoryId(app),
      title: 'Nạp tiền $phone',
      type: TransactionType.expense,
      amount: amount,
      date: DateTime.now(),
      note: 'PHONE_TOPUP|$phone|${carrier.name}',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      _showMessage(app.errorMessage ?? 'Không thể thực hiện giao dịch.');
      return;
    }

    final updatedWallet = _walletById(app, wallet.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSuccessScreen(
          headline: 'Nạp tiền thành công',
          amount: amount,
          description: 'Bạn đã nạp tiền điện thoại thành công cho $phone.',
          accentIcon: Icons.phone_android_rounded,
          details: [
            _SuccessDetailItem('Nhà mạng', carrier.name),
            _SuccessDetailItem('Số điện thoại', phone),
            _SuccessDetailItem('Mệnh giá', AppFormatters.money(_selectedAmount.toDouble())),
            _SuccessDetailItem('Thanh toán', AppFormatters.money(amount)),
            _SuccessDetailItem('Nguồn tiền', wallet.name),
            _SuccessDetailItem('Số dư còn lại', AppFormatters.money(updatedWallet?.balance ?? wallet.balance)),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}


class FavoriteServicesScreen extends StatelessWidget {
  const FavoriteServicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(18),
                  child: const Padding(
                    padding: EdgeInsets.all(6),
                    child: Icon(Icons.arrow_back_ios_new_rounded, size: 22),
                  ),
                ),
                const Expanded(
                  child: Text(
                    'Dịch vụ yêu thích',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: kText),
                  ),
                ),
                const SizedBox(width: 34),
              ],
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF059669), Color(0xFF16D6A1)],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: const [kCardShadow],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.16),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: const Icon(Icons.grid_view_rounded, color: Colors.white, size: 32),
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Dịch vụ yêu thích',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const _SectionLabel('TIỆN ÍCH'),
            const SizedBox(height: 10),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.08,
              children: [
                _FavoriteServiceTile(
                  title: 'Nạp điện thoại',
                  subtitle: 'Nạp tiền nhanh',
                  icon: Icons.phone_android_rounded,
                  accent: const Color(0xFFEFFBF6),
                  iconColor: kPrimary,
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhoneTopUpScreen())),
                ),
                _FavoriteServiceTile(
                  title: 'Quét mã QR',
                  subtitle: 'Thanh toán QR',
                  icon: Icons.qr_code_scanner_rounded,
                  accent: const Color(0xFFF1F7FF),
                  iconColor: const Color(0xFF2563EB),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QrPaymentScreen())),
                ),
                _FavoriteServiceTile(
                  title: 'Hóa đơn',
                  subtitle: 'Thanh toán hóa đơn',
                  icon: Icons.receipt_long_rounded,
                  accent: const Color(0xFFFFF6E8),
                  iconColor: const Color(0xFFF59E0B),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BillPaymentScreen())),
                ),
                _FavoriteServiceTile(
                  title: 'Chuyển tiền',
                  subtitle: 'Chuyển khoản',
                  icon: Icons.swap_horiz_rounded,
                  accent: const Color(0xFFF5F3FF),
                  iconColor: const Color(0xFF7C3AED),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TransferMoneyScreen())),
                ),
                _FavoriteServiceTile(
                  title: 'Mua data',
                  subtitle: 'Gói cước di động',
                  icon: Icons.bar_chart_rounded,
                  accent: const Color(0xFFE9F8FE),
                  iconColor: const Color(0xFF0EA5E9),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BuyDataScreen())),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class QrPaymentScreen extends StatefulWidget {
  const QrPaymentScreen({super.key});

  @override
  State<QrPaymentScreen> createState() => _QrPaymentScreenState();
}

class _QrPaymentScreenState extends State<QrPaymentScreen> {
  final TextEditingController _merchantController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  int _selectedWallet = 0;
  int? _selectedRecentIndex;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _amountController.addListener(_refreshAmountText);
  }

  void _refreshAmountText() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amountController.removeListener(_refreshAmountText);
    _merchantController.dispose();
    _contentController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wallets = _paymentWallets(app.wallets);
    final recentPayments = _recentQrPaymentsFromTransactions(app);
    if (_selectedWallet >= wallets.length && wallets.isNotEmpty) {
      _selectedWallet = 0;
    }

    return _ServicePageFrame(
      title: 'Quét mã QR',
      subtitle: 'Thanh toán không chạm, xác thực nhanh chỉ trong vài giây.',
      actionLabel: 'Thanh toán QR',
      isBusy: _isSubmitting,
      onAction: () => _submit(wallets),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF0A7C57), Color(0xFF1ED39C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(26),
              boxShadow: const [BoxShadow(color: Color(0x22009666), blurRadius: 22, offset: Offset(0, 12))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppText.tr(context, 'Quét mã QR'), style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
                const SizedBox(height: 14),
                Container(
                  height: 210,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.4),
                  ),
                  child: Stack(
                    children: [
                      Center(
                        child: Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                          child: const Icon(Icons.qr_code_2_rounded, size: 76, color: Colors.white),
                        ),
                      ),
                      const Positioned(left: 24, top: 18, child: _ScanCorner(alignment: Alignment.topLeft)),
                      const Positioned(right: 24, top: 18, child: _ScanCorner(alignment: Alignment.topRight)),
                      const Positioned(left: 24, bottom: 18, child: _ScanCorner(alignment: Alignment.bottomLeft)),
                      const Positioned(right: 24, bottom: 18, child: _ScanCorner(alignment: Alignment.bottomRight)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('THANH TOÁN TỪ'),
          const SizedBox(height: 10),
          _WalletSourceSelector(
            wallets: wallets,
            selectedIndex: _selectedWallet,
            onSelected: (index) => setState(() => _selectedWallet = index),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('THÔNG TIN THANH TOÁN'),
          const SizedBox(height: 10),
          _InputCard(
            controller: _merchantController,
            label: 'Tên điểm thanh toán',
            hintText: 'Nhập tên điểm thanh toán',
            icon: Icons.storefront_outlined,
          ),
          const SizedBox(height: 12),
          _InputCard(
            controller: _contentController,
            label: 'Nội dung thanh toán',
            hintText: 'Nhập nội dung',
            icon: Icons.notes_outlined,
          ),
          const SizedBox(height: 12),
          _InputCard(
            controller: _amountController,
            label: 'Số tiền',
            hintText: 'Nhập số tiền',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: const [_MoneyInputFormatter()],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              _amountInVietnamese(_amountController.text),
              style: const TextStyle(color: kMuted, fontSize: 13, fontWeight: FontWeight.w700, height: 1.35),
            ),
          ),
          if (recentPayments.isNotEmpty) ...[
            const SizedBox(height: 22),
            const _SectionLabel('ĐIỂM THANH TOÁN GẦN ĐÂY'),
            const SizedBox(height: 10),
            ...List.generate(recentPayments.length, (index) {
              final merchant = recentPayments[index];
              final selected = index == _selectedRecentIndex;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableCard(
                  selected: selected,
                  onTap: () => _selectRecentPayment(index, merchant),
                  child: Row(
                    children: [
                      CategoryIconBubble(icon: merchant.icon, color: kPrimary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(merchant.name, style: const TextStyle(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(merchant.subtitle, style: const TextStyle(color: kMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(AppFormatters.money(merchant.amount.toDouble()), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }

  void _selectRecentPayment(int index, _QuickMerchant merchant) {
    setState(() {
      _selectedRecentIndex = index;
      _merchantController.text = merchant.name;
      _contentController.text = merchant.subtitle;
      _amountController.text = _MoneyInputFormatter.formatNumber(merchant.amount);
    });
  }

  List<_QuickMerchant> _recentQrPaymentsFromTransactions(AppProvider app) {
    final result = <_QuickMerchant>[];
    final seen = <String>{};
    final sorted = List<TransactionModel>.from(app.transactions)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final item in sorted) {
      if (item.type != TransactionType.expense || item.amount <= 0) continue;
      final isQr = item.note.startsWith('QR_PAYMENT|') || item.title.startsWith('Thanh toán QR');
      if (!isQr) continue;
      final parsed = _parseQrTransaction(item, app);
      final key = '${parsed.name}|${parsed.subtitle}|${parsed.amount}';
      if (seen.add(key)) result.add(parsed);
      if (result.length >= 6) break;
    }
    return result;
  }

  _QuickMerchant _parseQrTransaction(TransactionModel item, AppProvider app) {
    final category = app.findCategory(item.categoryId);
    if (item.note.startsWith('QR_PAYMENT|')) {
      final parts = item.note.split('|');
      if (parts.length >= 3) {
        return _QuickMerchant(
          name: parts[1].trim().isEmpty ? item.title.replaceFirst('Thanh toán QR - ', '') : parts[1].trim(),
          subtitle: parts[2].trim().isEmpty ? (category?.name ?? 'Thanh toán QR') : parts[2].trim(),
          icon: category == null ? Icons.storefront_outlined : AppFormatters.categoryIcon(category.icon),
          amount: item.amount.round(),
        );
      }
    }
    return _QuickMerchant(
      name: item.title.replaceFirst('Thanh toán QR - ', ''),
      subtitle: item.note.trim().isEmpty ? (category?.name ?? 'Thanh toán QR') : item.note.trim(),
      icon: category == null ? Icons.storefront_outlined : AppFormatters.categoryIcon(category.icon),
      amount: item.amount.round(),
    );
  }

  Future<void> _submit(List<WalletModel> wallets) async {
    final merchantName = _merchantController.text.trim();
    final content = _contentController.text.trim();
    final amount = AppFormatters.parseMoney(_amountController.text);

    if (wallets.isEmpty) {
      _showMessage('Hiện chưa có ví để thực hiện giao dịch.');
      return;
    }
    if (merchantName.isEmpty) {
      _showMessage('Vui lòng nhập tên điểm thanh toán.');
      return;
    }
    if (amount <= 0) {
      _showMessage('Vui lòng nhập số tiền thanh toán.');
      return;
    }
    final wallet = wallets[_selectedWallet];
    if (amount > wallet.balance) {
      _showMessage('Số dư ví không đủ. Vui lòng chọn ví khác hoặc nhập số tiền nhỏ hơn.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(AppText.tr(context, 'Xác nhận thanh toán QR')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DialogLine(label: 'Điểm thanh toán', value: merchantName),
            if (content.isNotEmpty) _DialogLine(label: 'Nội dung', value: content),
            _DialogLine(label: 'Số tiền', value: AppFormatters.money(amount)),
            _DialogLine(label: 'Nguồn tiền', value: wallet.name),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Đóng'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.tr(context, 'Xác nhận')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    final app = context.read<AppProvider>();
    final success = await app.addTransaction(
      walletId: wallet.id,
      categoryId: _resolveExpenseCategoryId(app),
      title: 'Thanh toán QR - $merchantName',
      type: TransactionType.expense,
      amount: amount,
      date: DateTime.now(),
      note: 'QR_PAYMENT|$merchantName|$content',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      _showMessage(app.errorMessage ?? 'Không thể thực hiện giao dịch.');
      return;
    }

    final updatedWallet = _walletById(app, wallet.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSuccessScreen(
          headline: 'Thanh toán thành công',
          amount: amount,
          description: 'Giao dịch QR của bạn đã được xác nhận thành công.',
          accentIcon: Icons.qr_code_scanner_rounded,
          details: [
            _SuccessDetailItem('Điểm thanh toán', merchantName),
            if (content.isNotEmpty) _SuccessDetailItem('Nội dung', content),
            _SuccessDetailItem('Số tiền', AppFormatters.money(amount)),
            _SuccessDetailItem('Nguồn tiền', wallet.name),
            _SuccessDetailItem('Số dư còn lại', AppFormatters.money(updatedWallet?.balance ?? wallet.balance)),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class BillPaymentScreen extends StatefulWidget {
  const BillPaymentScreen({super.key});

  @override
  State<BillPaymentScreen> createState() => _BillPaymentScreenState();
}

class _BillPaymentScreenState extends State<BillPaymentScreen> {
  int _selectedCategory = 0;
  int _selectedBill = 0;
  int _selectedWallet = 0;
  bool _isSubmitting = false;

  final List<_BillCategory> _categories = const [
    _BillCategory('Điện', Icons.bolt_outlined),
    _BillCategory('Nước', Icons.water_drop_outlined),
    _BillCategory('Internet', Icons.router_outlined),
    _BillCategory('Học phí', Icons.school_outlined),
  ];

  final Map<int, List<_BillItem>> _bills = const {
    0: [
      _BillItem(id: 'bill_electric_01', provider: 'EVN Hà Nội', code: 'Mã KH: EVN-228901', amount: 780000, dueDate: 'Hạn thanh toán 29/05', icon: Icons.bolt_outlined),
      _BillItem(id: 'bill_electric_02', provider: 'EVN Dự phòng', code: 'Mã KH: EVN-114522', amount: 320000, dueDate: 'Hạn thanh toán 02/06', icon: Icons.electric_meter_outlined),
    ],
    1: [
      _BillItem(id: 'bill_water_01', provider: 'Nước sạch Thành phố', code: 'Mã KH: NC-039922', amount: 210000, dueDate: 'Hạn thanh toán 31/05', icon: Icons.water_drop_outlined),
      _BillItem(id: 'bill_water_02', provider: 'Cấp nước quận 7', code: 'Mã KH: Q7-552100', amount: 165000, dueDate: 'Hạn thanh toán 03/06', icon: Icons.opacity_outlined),
    ],
    2: [
      _BillItem(id: 'bill_net_01', provider: 'FPT Telecom', code: 'Mã HĐ: NET-884421', amount: 275000, dueDate: 'Hạn thanh toán 30/05', icon: Icons.wifi_outlined),
      _BillItem(id: 'bill_net_02', provider: 'VNPT Internet', code: 'Mã HĐ: VNPT-773501', amount: 350000, dueDate: 'Hạn thanh toán 04/06', icon: Icons.router_outlined),
    ],
    3: [
      _BillItem(id: 'bill_tuition_01', provider: 'Trường Đại học', code: 'Mã SV: 202311001', amount: 2500000, dueDate: 'Hạn thanh toán 15/06', icon: Icons.school_outlined),
      _BillItem(id: 'bill_tuition_02', provider: 'Khoá học online', code: 'Mã KH: ELS-8820', amount: 890000, dueDate: 'Hạn thanh toán 06/06', icon: Icons.menu_book_outlined),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wallets = _paymentWallets(app.wallets);
    if (_selectedWallet >= wallets.length && wallets.isNotEmpty) {
      _selectedWallet = 0;
    }
    final allBills = _bills[_selectedCategory] ?? const <_BillItem>[];
    final currentBills = allBills.where((item) => !app.isBillPaid(item.id)).toList();
    if (_selectedBill >= currentBills.length) _selectedBill = 0;
    final bill = currentBills.isEmpty ? null : currentBills[_selectedBill];

    return _ServicePageFrame(
      title: 'Hóa đơn',
      subtitle: 'Quản lý và thanh toán hóa đơn chỉ trong một chạm.',
      actionLabel: 'Thanh toán hóa đơn',
      isBusy: _isSubmitting,
      onAction: () => _submit(wallets, bill),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('THANH TOÁN TỪ'),
          const SizedBox(height: 10),
          _WalletSourceSelector(
            wallets: wallets,
            selectedIndex: _selectedWallet,
            onSelected: (index) => setState(() => _selectedWallet = index),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('DANH MỤC HÓA ĐƠN'),
          const SizedBox(height: 10),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _categories.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 2.1,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemBuilder: (context, index) {
              final category = _categories[index];
              final selected = index == _selectedCategory;
              return _SelectableCard(
                selected: selected,
                compact: true,
                onTap: () => setState(() {
                  _selectedCategory = index;
                  _selectedBill = 0;
                }),
                child: Row(
                  children: [
                    CategoryIconBubble(icon: category.icon, color: kPrimary, size: 40),
                    const SizedBox(width: 10),
                    Expanded(child: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w800))),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          const _SectionLabel('DANH SÁCH HÓA ĐƠN'),
          const SizedBox(height: 10),
          if (currentBills.isEmpty)
            const FinanceCard(
              radius: 22,
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: EmptyState(
                  icon: Icons.verified_rounded,
                  message: 'Tất cả hóa đơn trong danh mục này đã được thanh toán.',
                ),
              ),
            )
          else ...List.generate(currentBills.length, (index) {
            final item = currentBills[index];
            final selected = index == _selectedBill;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _SelectableCard(
                selected: selected,
                onTap: () => setState(() => _selectedBill = index),
                child: Row(
                  children: [
                    CategoryIconBubble(icon: item.icon, color: kPrimary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item.provider, style: const TextStyle(fontWeight: FontWeight.w900)),
                          const SizedBox(height: 4),
                          Text(item.code, style: const TextStyle(fontSize: 12, color: kMuted)),
                          const SizedBox(height: 4),
                          Text(item.dueDate, style: const TextStyle(fontSize: 11, color: kPrimaryDark, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(AppFormatters.money(item.amount.toDouble()), style: const TextStyle(fontWeight: FontWeight.w900)),
                    ),
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          if (bill != null)
            FinanceCard(
              color: const Color(0xFFEAF8F2),
              radius: 22,
              child: Row(
                children: [
                  const CategoryIconBubble(icon: Icons.payments_outlined, color: kPrimary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(AppText.tr(context, 'Tổng thanh toán'), style: const TextStyle(color: kMuted, fontSize: 12, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 4),
                        Text(AppFormatters.money(bill.amount.toDouble()), style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
                    child: Text(AppText.tr(context, 'Phí: 0đ'), style: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _submit(List<WalletModel> wallets, _BillItem? bill) async {
    if (bill == null) {
      _showMessage('Hiện chưa có hóa đơn để thanh toán.');
      return;
    }
    if (wallets.isEmpty) {
      _showMessage('Hiện chưa có ví để thực hiện giao dịch.');
      return;
    }
    final wallet = wallets[_selectedWallet];

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: Text(AppText.tr(context, 'Xác nhận thanh toán hóa đơn')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DialogLine(label: 'Nhà cung cấp', value: bill.provider),
            _DialogLine(label: 'Mã hóa đơn', value: bill.code),
            _DialogLine(label: 'Số tiền', value: AppFormatters.money(bill.amount.toDouble())),
            _DialogLine(label: 'Nguồn tiền', value: wallet.name),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Đóng'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.tr(context, 'Xác nhận')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    final app = context.read<AppProvider>();
    final success = await app.addTransaction(
      walletId: wallet.id,
      categoryId: _resolveExpenseCategoryId(app),
      title: bill.provider,
      type: TransactionType.expense,
      amount: bill.amount.toDouble(),
      date: DateTime.now(),
      note: 'Thanh toán hóa đơn',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      _showMessage(app.errorMessage ?? 'Không thể thực hiện giao dịch.');
      return;
    }

    await app.markBillAsPaid(bill.id);
    final updatedWallet = _walletById(app, wallet.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSuccessScreen(
          headline: 'Thanh toán hóa đơn thành công',
          amount: bill.amount.toDouble(),
          description: 'Hóa đơn của bạn đã được thanh toán thành công.',
          accentIcon: Icons.receipt_long_rounded,
          details: [
            _SuccessDetailItem('Nhà cung cấp', bill.provider),
            _SuccessDetailItem('Mã hóa đơn', bill.code),
            _SuccessDetailItem('Hạn thanh toán', bill.dueDate),
            _SuccessDetailItem('Số tiền', AppFormatters.money(bill.amount.toDouble())),
            _SuccessDetailItem('Nguồn tiền', wallet.name),
            _SuccessDetailItem('Số dư còn lại', AppFormatters.money(updatedWallet?.balance ?? wallet.balance)),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class BuyDataScreen extends StatefulWidget {
  const BuyDataScreen({super.key});

  @override
  State<BuyDataScreen> createState() => _BuyDataScreenState();
}

class _BuyDataScreenState extends State<BuyDataScreen> {
  final TextEditingController _phoneController = TextEditingController();
  int _selectedProvider = 0;
  int _selectedPackage = 0;
  int _selectedWallet = 0;
  bool _isSubmitting = false;
  bool _isLoadingServiceData = true;
  bool _phoneInitialized = false;

  List<_CarrierOption> _providers = [];
  Map<String, List<_DataPackage>> _packagesByCarrierId = {};

  @override
  void initState() {
    super.initState();
    _loadServiceDataFromSqlite();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_phoneInitialized) return;
    final userPhone = _digitsOnly(context.read<AppProvider>().currentUser?.phone ?? '');
    if (userPhone.isNotEmpty) {
      _phoneController.text = userPhone;
    }
    _phoneInitialized = true;
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _loadServiceDataFromSqlite() async {
    try {
      final carrierRows = await SqliteDatabase.instance.getServiceCarriers();
      final packageRows = await SqliteDatabase.instance.getDataPackages();
      final providers = carrierRows.map((row) {
        final primary = AppFormatters.colorFromHex(row['primaryColor']?.toString() ?? '#009966');
        final secondary = AppFormatters.colorFromHex(row['secondaryColor']?.toString() ?? '#E5F7F0');
        final accentText = row['accentColor']?.toString() ?? '';
        return _CarrierOption(
          id: row['id']?.toString() ?? '',
          name: row['name']?.toString() ?? '',
          shortName: row['shortName']?.toString() ?? '',
          icon: _serviceIcon(row['icon']?.toString() ?? ''),
          primaryColor: primary,
          secondaryColor: secondary,
          accentColor: accentText.trim().isEmpty ? null : AppFormatters.colorFromHex(accentText),
        );
      }).where((item) => item.id.isNotEmpty && item.name.isNotEmpty).toList();

      final packagesByCarrierId = <String, List<_DataPackage>>{};
      for (final row in packageRows) {
        final carrierId = row['carrierId']?.toString() ?? '';
        if (carrierId.isEmpty) continue;
        packagesByCarrierId.putIfAbsent(carrierId, () => <_DataPackage>[]).add(
          _DataPackage(
            carrierId: carrierId,
            name: row['name']?.toString() ?? '',
            detail: row['detail']?.toString() ?? '',
            benefit: row['benefit']?.toString() ?? '',
            price: ((row['price'] as num?)?.toDouble() ?? 0).round(),
          ),
        );
      }

      if (!mounted) return;
      setState(() {
        _providers = providers;
        _packagesByCarrierId = packagesByCarrierId;
        _isLoadingServiceData = false;
        if (_selectedProvider >= _providers.length) _selectedProvider = 0;
        _selectedPackage = 0;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingServiceData = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppProvider>();
    final wallets = _paymentWallets(app.wallets);
    final recentNumbers = _recentDataNumbers(app.transactions);
    if (_selectedWallet >= wallets.length && wallets.isNotEmpty) {
      _selectedWallet = 0;
    }

    final providerIndex = _providers.isEmpty ? 0 : _selectedProvider.clamp(0, _providers.length - 1).toInt();
    final provider = _providers.isEmpty ? null : _providers[providerIndex];
    final packs = provider == null ? <_DataPackage>[] : (_packagesByCarrierId[provider.id] ?? <_DataPackage>[]);
    if (_selectedPackage >= packs.length) _selectedPackage = 0;
    final currentPack = packs.isEmpty ? null : packs[_selectedPackage];

    return _ServicePageFrame(
      title: 'Mua data',
      subtitle: 'Chọn gói cước phù hợp để luôn kết nối mọi lúc mọi nơi.',
      actionLabel: 'Mua gói data',
      isBusy: _isSubmitting || _isLoadingServiceData,
      onAction: () => _submit(wallets, provider, currentPack),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('SỐ ĐIỆN THOẠI'),
          const SizedBox(height: 10),
          _InputCard(
            controller: _phoneController,
            label: 'Số điện thoại nhận data',
            hintText: 'Nhập số điện thoại',
            icon: Icons.phone_android_outlined,
            keyboardType: TextInputType.phone,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          if (recentNumbers.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: recentNumbers.map((phone) {
                return ActionChip(
                  label: Text(phone),
                  onPressed: () => setState(() => _phoneController.text = phone),
                  backgroundColor: const Color(0xFFEFFBF6),
                  labelStyle: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800),
                  side: BorderSide.none,
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 22),
          const _SectionLabel('THANH TOÁN TỪ'),
          const SizedBox(height: 10),
          _WalletSourceSelector(
            wallets: wallets,
            selectedIndex: _selectedWallet,
            onSelected: (index) => setState(() => _selectedWallet = index),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('NHÀ MẠNG'),
          const SizedBox(height: 10),
          if (_isLoadingServiceData)
            const FinanceCard(
              radius: 22,
              child: Center(child: CircularProgressIndicator(color: kPrimary)),
            )
          else if (_providers.isEmpty)
            const EmptyState(icon: Icons.sim_card_outlined, message: 'Chưa có nhà mạng trong dữ liệu.')
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(_providers.length, (index) {
                final item = _providers[index];
                final selected = index == _selectedProvider;
                return ChoiceChip(
                  selected: selected,
                  label: Text(item.name),
                  avatar: Icon(item.icon, size: 18, color: selected ? Colors.white : item.primaryColor),
                  selectedColor: item.primaryColor,
                  labelStyle: TextStyle(color: selected ? Colors.white : kText, fontWeight: FontWeight.w800),
                  backgroundColor: item.secondaryColor,
                  side: BorderSide(color: selected ? item.primaryColor : const Color(0xFFE1E8ED)),
                  onSelected: (_) => setState(() {
                    _selectedProvider = index;
                    _selectedPackage = 0;
                  }),
                );
              }),
            ),
          const SizedBox(height: 22),
          const _SectionLabel('GÓI CƯỚC'),
          const SizedBox(height: 10),
          if (provider != null && packs.isEmpty)
            const EmptyState(icon: Icons.bar_chart_outlined, message: 'Chưa có gói cước cho nhà mạng này trong dữ liệu.')
          else
            ...List.generate(packs.length, (index) {
              final pack = packs[index];
              final selected = index == _selectedPackage;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _SelectableCard(
                  selected: selected,
                  onTap: () => setState(() => _selectedPackage = index),
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          color: kPrimary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Center(child: Text(pack.name, style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimary))),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pack.detail, style: const TextStyle(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 4),
                            Text(pack.benefit, style: const TextStyle(color: kMuted, fontSize: 12)),
                          ],
                        ),
                      ),
                      Text(AppFormatters.money(pack.price.toDouble()), style: const TextStyle(fontWeight: FontWeight.w900)),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  IconData _serviceIcon(String key) {
    switch (key) {
      case 'wifi_tethering':
        return Icons.wifi_tethering_rounded;
      case 'signal_cellular_alt':
        return Icons.signal_cellular_alt_rounded;
      case 'network_cell':
      default:
        return Icons.network_cell_rounded;
    }
  }

  List<String> _recentDataNumbers(List<TransactionModel> transactions) {
    final result = <String>[];
    final seen = <String>{};
    final sorted = List<TransactionModel>.from(transactions)..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    for (final transaction in sorted) {
      if (!transaction.note.startsWith('DATA_PURCHASE|')) continue;
      final parts = transaction.note.split('|');
      if (parts.length < 2) continue;
      final phone = _digitsOnly(parts[1]);
      if (phone.isEmpty) continue;
      if (seen.add(phone)) result.add(phone);
      if (result.length >= 6) break;
    }
    return result;
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

  Future<void> _submit(List<WalletModel> wallets, _CarrierOption? provider, _DataPackage? currentPack) async {
    final phone = _digitsOnly(_phoneController.text.trim());
    if (wallets.isEmpty) {
      _showMessage('Hiện chưa có ví để thực hiện giao dịch.');
      return;
    }
    if (phone.isEmpty) {
      _showMessage('Vui lòng nhập số điện thoại nhận data.');
      return;
    }
    if (provider == null) {
      _showMessage('Chưa có nhà mạng trong dữ liệu.');
      return;
    }
    if (currentPack == null) {
      _showMessage('Chưa có gói cước trong dữ liệu.');
      return;
    }
    final wallet = wallets[_selectedWallet];
    if (currentPack.price > wallet.balance) {
      _showMessage('Số dư ví không đủ. Vui lòng chọn ví khác hoặc chọn gói nhỏ hơn.');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
        title: const Text('Xác nhận mua data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DialogLine(label: 'Số điện thoại', value: phone),
            _DialogLine(label: 'Nhà mạng', value: provider.name),
            _DialogLine(label: 'Gói cước', value: currentPack.name),
            _DialogLine(label: 'Chi tiết', value: currentPack.detail),
            _DialogLine(label: 'Thanh toán', value: AppFormatters.money(currentPack.price.toDouble())),
            _DialogLine(label: 'Nguồn tiền', value: wallet.name),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(AppText.tr(context, 'Đóng'))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppText.tr(context, 'Xác nhận')),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    final app = context.read<AppProvider>();
    final success = await app.addTransaction(
      walletId: wallet.id,
      categoryId: _resolveExpenseCategoryId(app),
      title: 'Mua data ${currentPack.name}',
      type: TransactionType.expense,
      amount: currentPack.price.toDouble(),
      date: DateTime.now(),
      note: 'DATA_PURCHASE|$phone|${provider.id}|${provider.name}|${currentPack.name}|${currentPack.detail}|${currentPack.benefit}',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      _showMessage(app.errorMessage ?? 'Không thể thực hiện giao dịch.');
      return;
    }

    final updatedWallet = _walletById(app, wallet.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSuccessScreen(
          headline: 'Mua data thành công',
          amount: currentPack.price.toDouble(),
          description: 'Gói data đã được kích hoạt cho số $phone.',
          accentIcon: Icons.bar_chart_rounded,
          details: [
            _SuccessDetailItem('Số điện thoại', phone),
            _SuccessDetailItem('Nhà mạng', provider.name),
            _SuccessDetailItem('Gói cước', currentPack.name),
            _SuccessDetailItem('Chi tiết', currentPack.detail),
            _SuccessDetailItem('Ưu đãi', currentPack.benefit),
            _SuccessDetailItem('Thanh toán', AppFormatters.money(currentPack.price.toDouble())),
            _SuccessDetailItem('Nguồn tiền', wallet.name),
            _SuccessDetailItem('Số dư còn lại', AppFormatters.money(updatedWallet?.balance ?? wallet.balance)),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class TransferMoneyScreen extends StatefulWidget {
  const TransferMoneyScreen({super.key});

  @override
  State<TransferMoneyScreen> createState() => _TransferMoneyScreenState();
}

class _TransferMoneyScreenState extends State<TransferMoneyScreen> {
  final TextEditingController _accountController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  int _selectedWallet = 0;
  int _selectedBank = -1;
  bool _isSubmitting = false;
  bool _isLookingUpAccount = false;
  bool _accountExistsAtDifferentBank = false;
  BankAccountRecord? _matchedAccount;
  List<RecentRecipientRecord> _recentRecipients = [];
  List<String> _banks = [];

  final List<int> _quickAmounts = const [100000, 300000, 500000, 1000000];

  @override
  void initState() {
    super.initState();
    _amountController.text = _MoneyInputFormatter.formatDigits(_amountController.text);
    _amountController.addListener(_refreshAmountText);
    _accountController.addListener(_lookupRecipient);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadBankNames();
      _loadRecentRecipients();
      _lookupRecipient();
    });
  }

  void _refreshAmountText() {
    if (mounted) setState(() {});
  }

  String _digitsOnly(String value) => value.replaceAll(RegExp(r'[^0-9]'), '');

  Future<void> _loadBankNames() async {
    final items = await SqliteDatabase.instance.getBankNames();
    if (!mounted) return;
    setState(() {
      _banks = items;
      if (_selectedBank >= _banks.length) _selectedBank = -1;
    });
  }

  Future<void> _loadRecentRecipients() async {
    final userId = context.read<AppProvider>().activeUserId;
    final items = await SqliteDatabase.instance.getRecentRecipients(userId);
    if (!mounted) return;
    setState(() => _recentRecipients = items);
  }

  Future<void> _lookupRecipient() async {
    final normalized = _digitsOnly(_accountController.text);

    if (normalized.length < 6 || _selectedBank < 0) {
      if (mounted) {
        setState(() {
          _matchedAccount = null;
          _accountExistsAtDifferentBank = false;
          _isLookingUpAccount = false;
          if (_nameController.text.isNotEmpty) {
            _nameController.clear();
          }
        });
      }
      return;
    }

    final selectedBankName = _banks[_selectedBank];
    setState(() => _isLookingUpAccount = true);
    final account = await SqliteDatabase.instance.findBankAccountByNumber(normalized);
    if (!mounted || normalized != _digitsOnly(_accountController.text)) return;

    final bankMatches = account != null &&
        account.bankName.toLowerCase() == selectedBankName.toLowerCase();

    setState(() {
      _matchedAccount = bankMatches ? account : null;
      _accountExistsAtDifferentBank = account != null && !bankMatches;
      _isLookingUpAccount = false;
      if (bankMatches) {
        _nameController.text = account.accountName;
      } else if (_nameController.text.isNotEmpty) {
        _nameController.clear();
      }
    });
  }

  void _selectBankByName(String bankName) {
    final index = _banks.indexWhere((item) => item.toLowerCase() == bankName.toLowerCase());
    if (index >= 0) {
      _selectedBank = index;
    }
  }

  void _selectRecentRecipient(RecentRecipientRecord recipient) {
    setState(() {
      _accountController.text = recipient.accountNumber;
      _nameController.text = recipient.accountName;
      _selectBankByName(recipient.bankName);
      _accountExistsAtDifferentBank = false;
      _matchedAccount = BankAccountRecord(
        accountNumber: recipient.accountNumber,
        accountName: recipient.accountName,
        bankName: recipient.bankName,
      );
    });
  }

  @override
  void dispose() {
    _amountController.removeListener(_refreshAmountText);
    _accountController.removeListener(_lookupRecipient);
    _accountController.dispose();
    _nameController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wallets = _paymentWallets(context.watch<AppProvider>().wallets);
    if (_selectedWallet >= wallets.length && wallets.isNotEmpty) {
      _selectedWallet = 0;
    }

    return _ServicePageFrame(
      title: 'Chuyển tiền',
      subtitle: 'Chuyển khoản nhanh, an toàn và hoàn toàn không mất phí.',
      actionLabel: 'Tiếp tục',
      isBusy: _isSubmitting,
      onAction: () => _submitTransfer(wallets),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('NGUỒN TIỀN'),
          const SizedBox(height: 10),
          _WalletSourceSelector(
            wallets: wallets,
            selectedIndex: _selectedWallet,
            onSelected: (index) => setState(() => _selectedWallet = index),
            large: true,
          ),
          if (_recentRecipients.isNotEmpty) ...[
            const SizedBox(height: 22),
            const _SectionLabel('NGƯỜI NHẬN GẦN ĐÂY'),
            const SizedBox(height: 10),
            SizedBox(
              height: 96,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _recentRecipients.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) {
                  final item = _recentRecipients[index];
                  return _RecentRecipientChip(
                    recipient: item,
                    onTap: () => _selectRecentRecipient(item),
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 22),
          const _SectionLabel('THÔNG TIN NGƯỜI NHẬN'),
          const SizedBox(height: 10),
          _InputCard(
            controller: _accountController,
            label: 'Số tài khoản',
            hintText: 'Nhập số tài khoản người nhận',
            icon: Icons.credit_card_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
          const SizedBox(height: 10),
          _AccountLookupStatusCard(
            isLoading: _isLookingUpAccount,
            account: _matchedAccount,
            hasEnoughDigits: _digitsOnly(_accountController.text).length >= 6,
            hasSelectedBank: _selectedBank >= 0,
            accountExistsAtDifferentBank: _accountExistsAtDifferentBank,
            selectedBankName: _selectedBank >= 0 ? _banks[_selectedBank] : '',
          ),
          const SizedBox(height: 10),
          _InputCard(
            controller: _nameController,
            label: 'Tên người nhận',
            hintText: 'Hiển thị sau khi chọn đúng ngân hàng và số tài khoản',
            icon: Icons.person_outline,
            readOnly: true,
          ),
          const SizedBox(height: 10),
          FinanceCard(
            radius: 22,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Ngân hàng thụ hưởng', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12, color: kMuted)),
                const SizedBox(height: 6),
                const Text(
                  'Vui lòng chọn ngân hàng trước. Tên người nhận chỉ hiển thị khi số tài khoản khớp đúng ngân hàng đã chọn.',
                  style: TextStyle(color: kMuted, fontSize: 12, height: 1.35, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                if (_banks.isEmpty)
                  const EmptyState(icon: Icons.account_balance_outlined, message: 'Chưa có ngân hàng khả dụng.')
                else
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(_banks.length, (index) {
                      final selected = index == _selectedBank;
                      return ChoiceChip(
                        selected: selected,
                        label: Text(_banks[index]),
                        selectedColor: kPrimary,
                        backgroundColor: const Color(0xFFF9FBFC),
                        labelStyle: TextStyle(color: selected ? Colors.white : kText, fontWeight: FontWeight.w800),
                        side: BorderSide(color: selected ? kPrimary : const Color(0xFFE1E8ED)),
                        onSelected: (_) {
                          setState(() {
                            _selectedBank = index;
                            _matchedAccount = null;
                            _accountExistsAtDifferentBank = false;
                            if (_nameController.text.isNotEmpty) {
                              _nameController.clear();
                            }
                          });
                          _lookupRecipient();
                        },
                      );
                    }),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const _SectionLabel('SỐ TIỀN'),
          const SizedBox(height: 10),
          _InputCard(
            controller: _amountController,
            label: 'Nhập số tiền',
            icon: Icons.payments_outlined,
            keyboardType: TextInputType.number,
            inputFormatters: const [_MoneyInputFormatter()],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 8),
            child: Text(
              _amountInVietnamese(_amountController.text),
              style: const TextStyle(
                color: kMuted,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.35,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickAmounts
                .map(
                  (amount) => ActionChip(
                    label: Text(AppFormatters.money(amount.toDouble())),
                    onPressed: () => setState(() => _amountController.text = _MoneyInputFormatter.formatNumber(amount)),
                    backgroundColor: const Color(0xFFEFFBF6),
                    labelStyle: const TextStyle(color: kPrimary, fontWeight: FontWeight.w800),
                    side: BorderSide.none,
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 10),
          _InputCard(controller: _noteController, label: 'Lời nhắn', icon: Icons.sticky_note_2_outlined),
          const SizedBox(height: 22),
          FinanceCard(
            color: const Color(0xFFEAF8F2),
            radius: 22,
            child: Row(
              children: [
                const CategoryIconBubble(icon: Icons.verified_user_outlined, color: kPrimary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      Text('Miễn phí chuyển khoản', style: TextStyle(fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('Giao dịch được xác nhận qua lớp bảo mật của ứng dụng.', style: TextStyle(color: kMuted, height: 1.35)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submitTransfer(List<WalletModel> wallets) async {
    final name = _nameController.text.trim();
    final account = _digitsOnly(_accountController.text.trim());
    final amount = AppFormatters.parseMoney(_amountController.text.trim());
    if (wallets.isEmpty) {
      _showMessage('Hiện chưa có ví để thực hiện giao dịch.');
      return;
    }
    if (account.isEmpty || amount <= 0) {
      _showMessage('Vui lòng nhập số tài khoản và số tiền chuyển.');
      return;
    }
    if (_selectedBank < 0) {
      _showMessage('Vui lòng chọn ngân hàng thụ hưởng.');
      return;
    }
    if (name.isEmpty || _matchedAccount == null) {
      _showMessage('Vui lòng nhập đúng số tài khoản và chọn đúng ngân hàng để xác minh người nhận.');
      return;
    }
    if (_matchedAccount!.accountNumber != account ||
        _matchedAccount!.bankName.toLowerCase() != _banks[_selectedBank].toLowerCase()) {
      _showMessage('Thông tin người nhận chưa khớp ngân hàng đã chọn. Vui lòng kiểm tra lại.');
      return;
    }
    final wallet = wallets[_selectedWallet];

    final confirm = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Xác nhận chuyển tiền', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 14),
            _DialogLine(label: 'Người nhận', value: name),
            _DialogLine(label: 'Tài khoản', value: account),
            _DialogLine(label: 'Ngân hàng', value: _banks[_selectedBank]),
            _DialogLine(label: 'Nguồn tiền', value: wallet.name),
            _DialogLine(label: 'Số tiền', value: AppFormatters.money(amount)),
            _DialogLine(label: 'Nội dung', value: _noteController.text.trim()),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: kPrimary, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)),
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Xác nhận giao dịch'),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirm != true) return;

    setState(() => _isSubmitting = true);
    final app = context.read<AppProvider>();
    final success = await app.addTransaction(
      walletId: wallet.id,
      categoryId: _resolveExpenseCategoryId(app),
      title: 'Chuyển tiền cho $name',
      type: TransactionType.expense,
      amount: amount,
      date: DateTime.now(),
      note: _noteController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (!success) {
      _showMessage(app.errorMessage ?? 'Không thể thực hiện giao dịch.');
      return;
    }

    await SqliteDatabase.instance.saveRecentRecipient(
      userId: app.activeUserId,
      accountNumber: account,
      accountName: name,
      bankName: _banks[_selectedBank],
    );
    await _loadRecentRecipients();

    final updatedWallet = _walletById(app, wallet.id);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => ServiceSuccessScreen(
          headline: 'Chuyển tiền thành công',
          amount: amount,
          description: 'Lệnh chuyển tiền của bạn đã được tạo thành công.',
          accentIcon: Icons.swap_horiz_rounded,
          details: [
            _SuccessDetailItem('Người nhận', name),
            _SuccessDetailItem('Tài khoản', account),
            _SuccessDetailItem('Ngân hàng', _banks[_selectedBank]),
            _SuccessDetailItem('Nguồn tiền', wallet.name),
            _SuccessDetailItem('Số tiền', AppFormatters.money(amount)),
            _SuccessDetailItem('Nội dung', _noteController.text.trim()),
            _SuccessDetailItem('Số dư còn lại', AppFormatters.money(updatedWallet?.balance ?? wallet.balance)),
          ],
        ),
      ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }
}

class _RecentRecipientChip extends StatelessWidget {
  final RecentRecipientRecord recipient;
  final VoidCallback onTap;

  const _RecentRecipientChip({
    required this.recipient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        width: 210,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE6ECF1)),
          boxShadow: const [kCardShadow],
        ),
        child: Row(
          children: [
            const CategoryIconBubble(icon: Icons.account_balance_rounded, color: kPrimary),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    recipient.accountName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w900, color: kText),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${recipient.bankName} • ${recipient.accountNumber}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountLookupStatusCard extends StatelessWidget {
  final bool isLoading;
  final bool hasEnoughDigits;
  final bool hasSelectedBank;
  final bool accountExistsAtDifferentBank;
  final String selectedBankName;
  final BankAccountRecord? account;

  const _AccountLookupStatusCard({
    required this.isLoading,
    required this.hasEnoughDigits,
    required this.hasSelectedBank,
    required this.accountExistsAtDifferentBank,
    required this.selectedBankName,
    required this.account,
  });

  @override
  Widget build(BuildContext context) {
    if (!hasEnoughDigits) {
      return const SizedBox.shrink();
    }

    final found = account != null;
    final isWarning = !found;
    final message = isLoading
        ? 'Đang kiểm tra thông tin người nhận...'
        : !hasSelectedBank
            ? 'Vui lòng chọn ngân hàng thụ hưởng để hệ thống kiểm tra người nhận.'
            : accountExistsAtDifferentBank
                ? 'Số tài khoản không thuộc $selectedBankName. Vui lòng chọn đúng ngân hàng thụ hưởng.'
                : 'Không tìm thấy người nhận tại $selectedBankName. Vui lòng kiểm tra lại số tài khoản.';

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: found ? const Color(0xFFEAF8F2) : const Color(0xFFFFF8E7),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: found ? const Color(0xFFC9F0DD) : const Color(0xFFFFE2A6)),
      ),
      child: Row(
        children: [
          if (isLoading)
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary),
            )
          else
            Icon(
              found ? Icons.verified_rounded : Icons.info_outline_rounded,
              color: found ? kPrimary : const Color(0xFFD99000),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: found
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Người nhận: ${account!.accountName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: kPrimaryDark,
                          fontWeight: FontWeight.w900,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${account!.bankName} • ${account!.accountNumber}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF047857),
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                          height: 1.25,
                        ),
                      ),
                    ],
                  )
                : Text(
                    message,
                    style: TextStyle(
                      color: isWarning ? const Color(0xFF8A6200) : kPrimaryDark,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class ServiceSuccessScreen extends StatelessWidget {
  final String headline;
  final double amount;
  final String description;
  final IconData accentIcon;
  final List<_SuccessDetailItem> details;

  const ServiceSuccessScreen({
    super.key,
    required this.headline,
    required this.amount,
    required this.description,
    required this.accentIcon,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    final reference = 'GD${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}';

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 24),
          children: [
            FinanceCard(
              radius: 30,
              child: Column(
                children: [
                  Container(
                    width: 84,
                    height: 84,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE8FBF1),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Icon(accentIcon, color: kPrimary, size: 34),
                        const Positioned(
                          right: 12,
                          bottom: 12,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: kPrimary,
                            child: Icon(Icons.check, color: Colors.white, size: 15),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(AppText.tr(context, headline), textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: kText, letterSpacing: -0.4)),
                  const SizedBox(height: 10),
                  Text(AppText.tr(context, description), textAlign: TextAlign.center, style: const TextStyle(color: kMuted, height: 1.45)),
                  const SizedBox(height: 18),
                  Text(AppFormatters.money(amount), style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: kPrimary)),
                  const SizedBox(height: 6),
                  Text(AppText.tr(context, 'Số tiền giao dịch'), style: TextStyle(color: kMuted, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 22),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7FBF9),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      children: [
                        ...details.map((item) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: Text(AppText.tr(context, item.label), style: const TextStyle(color: kMuted, fontWeight: FontWeight.w700))),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      item.value,
                                      textAlign: TextAlign.right,
                                      style: const TextStyle(color: kText, fontWeight: FontWeight.w900),
                                    ),
                                  ),
                                ],
                              ),
                            )),
                        Row(
                          children: [
                            Expanded(child: Text(AppText.tr(context, 'Mã giao dịch'), style: TextStyle(color: kMuted, fontWeight: FontWeight.w700))),
                            const SizedBox(width: 12),
                            Text(reference, style: const TextStyle(color: kText, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                ),
                onPressed: () => Navigator.pop(context),
                child: Text(AppText.tr(context, 'Về trang chủ'), style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ServicePageFrame extends StatelessWidget {
  final String title;
  final String subtitle;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget child;
  final bool isBusy;

  const _ServicePageFrame({
    required this.title,
    required this.subtitle,
    required this.actionLabel,
    required this.onAction,
    required this.child,
    this.isBusy = false,
  });

  @override
  Widget build(BuildContext context) {
    final currentUser = context.watch<AppProvider>().currentUser;
    final displayName = currentUser?.fullName.trim().isNotEmpty == true
        ? currentUser!.fullName.trim()
        : AppText.tr(context, 'Tài khoản của bạn');

    return Scaffold(
      backgroundColor: kBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => Navigator.pop(context),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [kCardShadow]),
                      child: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w900, color: kPrimary, fontSize: 18),
                    ),
                  ),
                  IconButton(onPressed: () => _showToast(context, AppText.tr(context, 'Tính năng tìm kiếm đang được chuẩn bị.')), icon: const Icon(Icons.search_rounded)),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                children: [
                  Text(AppText.tr(context, title), style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: kText, letterSpacing: -0.7)),
                  const SizedBox(height: 8),
                  Text(AppText.tr(context, subtitle), style: const TextStyle(color: kMuted, height: 1.45)),
                  const SizedBox(height: 20),
                  child,
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF25C76E),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        disabledBackgroundColor: const Color(0xFF9DDBB7),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      onPressed: isBusy ? null : onAction,
                      child: isBusy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                            )
                          : Text(AppText.tr(context, actionLabel), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WalletSourceSelector extends StatelessWidget {
  final List<WalletModel> wallets;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final bool large;

  const _WalletSourceSelector({
    required this.wallets,
    required this.selectedIndex,
    required this.onSelected,
    this.large = false,
  });

  @override
  Widget build(BuildContext context) {
    if (wallets.isEmpty) {
      return EmptyState(icon: Icons.account_balance_wallet_outlined, message: AppText.tr(context, 'Chưa có ví nào khả dụng.'));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        int columns;
        if (maxWidth < 360) {
          columns = 1;
        } else if (maxWidth < 680) {
          columns = 2;
        } else {
          columns = 3;
        }

        final spacing = 12.0;
        final itemWidth = columns == 1
            ? maxWidth
            : (maxWidth - spacing * (columns - 1)) / columns;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: List.generate(wallets.length, (index) {
            final wallet = wallets[index];
            final selected = index == selectedIndex;
            return InkWell(
              onTap: () => onSelected(index),
              borderRadius: BorderRadius.circular(24),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: itemWidth,
                constraints: BoxConstraints(minHeight: large ? 126 : 114),
                padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
                decoration: BoxDecoration(
                  color: selected ? kPrimary : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: selected ? kPrimary : const Color(0xFFE1E8ED)),
                  boxShadow: const [kCardShadow],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(
                      AppFormatters.walletIcon(wallet.type),
                      color: selected ? Colors.white : kPrimary,
                      size: 23,
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          wallet.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected ? Colors.white : kText,
                            fontWeight: FontWeight.w900,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          AppText.tr(context, _walletTypeLabel(wallet.type)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: selected ? Colors.white70 : kMuted,
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 5),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            AppFormatters.money(wallet.balance),
                            maxLines: 1,
                            style: TextStyle(
                              color: selected ? Colors.white : kText,
                              fontWeight: FontWeight.w900,
                              fontSize: 12.2,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }
}


class _MoneyInputFormatter extends TextInputFormatter {
  const _MoneyInputFormatter();

  static String formatNumber(int value) => formatDigits(value.toString());

  static String formatDigits(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final fromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write(',');
    }
    return buffer.toString();
  }

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final formatted = formatDigits(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String _amountInVietnamese(String input) {
  final amount = AppFormatters.parseMoney(input).round();
  if (amount <= 0) return 'Bằng chữ: Không đồng';
  final text = _capitalizeFirst(_numberToVietnamese(amount));
  return 'Bằng chữ: $text đồng';
}

String _capitalizeFirst(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

String _numberToVietnamese(int number) {
  if (number == 0) return 'không';
  final scales = ['', 'nghìn', 'triệu', 'tỷ'];
  final groups = <int>[];
  var n = number;
  while (n > 0) {
    groups.add(n % 1000);
    n ~/= 1000;
  }

  final parts = <String>[];
  for (var i = groups.length - 1; i >= 0; i--) {
    final group = groups[i];
    if (group == 0) continue;
    final shouldReadFull = i < groups.length - 1 && group < 100;
    final scale = i < scales.length ? scales[i] : 'tỷ';
    parts.add('${_readThreeDigits(group, shouldReadFull)} ${scale}'.trim());
  }
  return parts.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim();
}

String _readThreeDigits(int number, bool full) {
  const digits = ['không', 'một', 'hai', 'ba', 'bốn', 'năm', 'sáu', 'bảy', 'tám', 'chín'];
  final hundred = number ~/ 100;
  final ten = (number % 100) ~/ 10;
  final one = number % 10;
  final words = <String>[];

  if (full || hundred > 0) {
    words.add('${digits[hundred]} trăm');
    if (ten == 0 && one > 0) words.add('linh');
  }

  if (ten > 1) {
    words.add('${digits[ten]} mươi');
    if (one == 1) {
      words.add('mốt');
    } else if (one == 4) {
      words.add('tư');
    } else if (one == 5) {
      words.add('lăm');
    } else if (one > 0) {
      words.add(digits[one]);
    }
  } else if (ten == 1) {
    words.add('mười');
    if (one == 5) {
      words.add('lăm');
    } else if (one > 0) {
      words.add(digits[one]);
    }
  } else if (one > 0) {
    words.add(digits[one]);
  }

  return words.join(' ');
}

class _InputCard extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final String? hintText;
  final bool readOnly;

  const _InputCard({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.inputFormatters,
    this.hintText,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 22,
      child: Row(
        children: [
          CategoryIconBubble(icon: icon, color: kPrimary, size: 42),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              inputFormatters: inputFormatters,
              readOnly: readOnly,
              decoration: InputDecoration(
                labelText: AppText.tr(context, label),
                hintText: hintText == null ? null : AppText.tr(context, hintText!),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SelectableCard extends StatelessWidget {
  final Widget child;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  const _SelectableCard({required this.child, required this.selected, required this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: EdgeInsets.all(compact ? 12 : 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: selected ? kPrimary : const Color(0xFFE5EBEF), width: selected ? 1.8 : 1),
          boxShadow: const [kCardShadow],
        ),
        child: child,
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;
  const _SectionLabel(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(AppText.tr(context, title), style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w900, letterSpacing: 0.4));
  }
}

class _DialogLine extends StatelessWidget {
  final String label;
  final String value;
  const _DialogLine({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 108, child: Text(AppText.tr(context, label), style: const TextStyle(color: kMuted))),
          const SizedBox(width: 10),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w800))),
        ],
      ),
    );
  }
}

class _ScanCorner extends StatelessWidget {
  final Alignment alignment;
  const _ScanCorner({required this.alignment});

  @override
  Widget build(BuildContext context) {
    BorderRadius radius;
    if (alignment == Alignment.topLeft) {
      radius = const BorderRadius.only(topLeft: Radius.circular(18));
    } else if (alignment == Alignment.topRight) {
      radius = const BorderRadius.only(topRight: Radius.circular(18));
    } else if (alignment == Alignment.bottomLeft) {
      radius = const BorderRadius.only(bottomLeft: Radius.circular(18));
    } else {
      radius = const BorderRadius.only(bottomRight: Radius.circular(18));
    }

    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border(
          top: alignment.y < 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
          bottom: alignment.y > 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
          left: alignment.x < 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
          right: alignment.x > 0 ? const BorderSide(color: Colors.white, width: 4) : BorderSide.none,
        ),
      ),
    );
  }
}

class _CarrierOption {
  final String id;
  final String name;
  final String shortName;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final Color? accentColor;

  const _CarrierOption({
    this.id = '',
    required this.name,
    required this.shortName,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    this.accentColor,
  });
}


class _RecentTopUpContact {
  final String number;
  final String carrier;

  const _RecentTopUpContact({
    required this.number,
    required this.carrier,
  });
}

class _FavoriteServiceTile extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final Color iconColor;
  final VoidCallback onTap;

  const _FavoriteServiceTile({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE7EDF1)),
          boxShadow: const [kCardShadow],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: accent,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: iconColor),
            ),
            const Spacer(),
            Text(AppText.tr(context, title), style: const TextStyle(fontWeight: FontWeight.w900, color: kText, fontSize: 14.5)),
            const SizedBox(height: 6),
            Text(AppText.tr(context, subtitle), style: const TextStyle(color: kMuted, fontSize: 11.5, fontWeight: FontWeight.w700, height: 1.35)),
          ],
        ),
      ),
    );
  }
}

class _FavoriteServiceOption extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _FavoriteServiceOption({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return FinanceCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      onTap: onTap,
      child: Row(
        children: [
          CategoryIconBubble(icon: icon, color: iconColor, size: 44),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(AppText.tr(context, title), style: const TextStyle(fontWeight: FontWeight.w900, color: kText)),
                const SizedBox(height: 4),
                Text(AppText.tr(context, subtitle), style: const TextStyle(fontSize: 12, color: kMuted, fontWeight: FontWeight.w700, height: 1.35)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.chevron_right_rounded, color: kMuted),
        ],
      ),
    );
  }
}

class _QuickMerchant {
  final String name;
  final String subtitle;
  final IconData icon;
  final int amount;

  const _QuickMerchant({required this.name, required this.subtitle, required this.icon, required this.amount});
}

class _BillCategory {
  final String name;
  final IconData icon;
  const _BillCategory(this.name, this.icon);
}

class _BillItem {
  final String id;
  final String provider;
  final String code;
  final int amount;
  final String dueDate;
  final IconData icon;

  const _BillItem({
    required this.id,
    required this.provider,
    required this.code,
    required this.amount,
    required this.dueDate,
    required this.icon,
  });
}

class _DataPackage {
  final String carrierId;
  final String name;
  final String detail;
  final String benefit;
  final int price;
  const _DataPackage({this.carrierId = '', required this.name, required this.detail, required this.benefit, required this.price});
}

class _SuccessDetailItem {
  final String label;
  final String value;
  const _SuccessDetailItem(this.label, this.value);
}

String _resolveExpenseCategoryId(AppProvider app) {
  for (final category in app.categories) {
    if (category.type == TransactionType.expense && category.name.toLowerCase().contains('hóa đơn')) {
      return category.id;
    }
  }
  for (final category in app.categories) {
    if (category.type == TransactionType.expense) return category.id;
  }
  return 'c004';
}

List<WalletModel> _paymentWallets(List<WalletModel> wallets) {
  final items = List<WalletModel>.from(wallets);
  int rank(WalletModel wallet) {
    final name = wallet.name.trim().toLowerCase();
    if (wallet.id == 'w001' || name == 'ví chính' || name == 'vi chinh' || wallet.type == WalletType.bank) {
      return 0;
    }
    if (wallet.id == 'w004' || name.contains('momo') || wallet.type == WalletType.eWallet) {
      return 1;
    }
    if (wallet.id == 'w003' || name == 'tiền mặt' || name == 'tien mat' || wallet.type == WalletType.cash) {
      return 2;
    }
    if (wallet.id == 'w002' || name == 'tiết kiệm' || name == 'tiet kiem' || wallet.type == WalletType.saving) {
      return 3;
    }
    return 4;
  }

  items.sort((a, b) {
    final compare = rank(a).compareTo(rank(b));
    if (compare != 0) return compare;
    return a.createdAt.compareTo(b.createdAt);
  });
  return items;
}

String _walletTypeLabel(WalletType type) {
  switch (type) {
    case WalletType.bank:
      return 'Ngân hàng';
    case WalletType.eWallet:
      return 'Ví điện tử';
    case WalletType.cash:
      return 'Tiền mặt';
    case WalletType.saving:
      return 'Tiết kiệm';
    case WalletType.other:
      return 'Ví khác';
  }
}

WalletModel? _walletById(AppProvider app, String id) {
  for (final wallet in app.wallets) {
    if (wallet.id == id) return wallet;
  }
  return null;
}

void _showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}
