import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../data/data.dart';


class MoneyInputFormatter extends TextInputFormatter {
  const MoneyInputFormatter();

  static String formatNumber(num value) => formatDigits(value.round().toString());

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

String amountInVietnamese(String input) {
  final amount = AppFormatters.parseMoney(input).round();
  if (amount <= 0) return 'Bằng chữ: Không đồng';
  return 'Bằng chữ: ${_capitalizeFirst(_numberToVietnamese(amount))} đồng';
}

String _capitalizeFirst(String text) {
  if (text.isEmpty) return text;
  return text[0].toUpperCase() + text.substring(1);
}

String _numberToVietnamese(int number) {
  if (number == 0) return 'không';
  final units = <String>['', 'nghìn', 'triệu', 'tỷ', 'nghìn tỷ', 'triệu tỷ'];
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
    final full = i < groups.length - 1 && group < 100;
    final unit = i < units.length ? units[i] : 'tỷ';
    parts.add('${_readThreeDigits(group, full)} $unit'.trim());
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

class AppFormatters {
  AppFormatters._();

  static String money(double value) {
    final isNegative = value < 0;
    final text = value.abs().round().toString();
    final buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      final fromEnd = text.length - i;
      buffer.write(text[i]);
      if (fromEnd > 1 && fromEnd % 3 == 1) buffer.write('.');
    }
    return '${isNegative ? '-' : ''}${buffer}đ';
  }

  static String compactMoney(double value) {
    return money(value).replaceAll('đ', '');
  }

  static double parseMoney(String value) {
    final normalized = value.replaceAll('.', '').replaceAll(',', '').trim();
    return double.tryParse(normalized) ?? 0;
  }

  static String date(DateTime value) {
    return '${value.day.toString().padLeft(2, '0')}/${value.month.toString().padLeft(2, '0')}/${value.year}';
  }

  static Color colorFromHex(String hex, {Color fallback = const Color(0xFF009966)}) {
    try {
      final clean = hex.replaceAll('#', '').trim();
      if (clean.length == 6) return Color(int.parse('FF$clean', radix: 16));
      if (clean.length == 8) return Color(int.parse(clean, radix: 16));
    } catch (_) {}
    return fallback;
  }

  static IconData categoryIcon(String? name) {
    switch (name) {
      case 'restaurant':
        return Icons.restaurant_rounded;
      case 'directions_bus':
        return Icons.directions_bus_rounded;
      case 'shopping_bag':
        return Icons.shopping_bag_rounded;
      case 'receipt_long':
        return Icons.receipt_long_rounded;
      case 'payments':
        return Icons.payments_rounded;
      case 'card_giftcard':
        return Icons.card_giftcard_rounded;
      case 'savings':
        return Icons.savings_rounded;
      case 'bank':
        return Icons.account_balance_rounded;
      case 'work':
        return Icons.work_rounded;
      case 'directions_car':
        return Icons.directions_car_rounded;
      case 'flight':
        return Icons.flight_rounded;
      case 'laptop_mac':
        return Icons.laptop_mac_rounded;
      case 'flag':
        return Icons.flag_rounded;
      case 'more':
        return Icons.more_horiz_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static IconData walletIcon(WalletType type) {
    switch (type) {
      case WalletType.cash:
        return Icons.account_balance_wallet_rounded;
      case WalletType.bank:
        return Icons.account_balance_rounded;
      case WalletType.eWallet:
        return Icons.phone_iphone_rounded;
      case WalletType.saving:
        return Icons.savings_rounded;
      case WalletType.other:
        return Icons.wallet_rounded;
    }
  }

  static String walletTypeText(WalletType type) {
    switch (type) {
      case WalletType.cash:
        return 'Tiền mặt';
      case WalletType.bank:
        return 'Ngân hàng';
      case WalletType.eWallet:
        return 'Ví điện tử';
      case WalletType.saving:
        return 'Tiết kiệm';
      case WalletType.other:
        return 'Khác';
    }
  }

  static String transactionTypeText(TransactionType type) {
    return type == TransactionType.income ? 'Thu nhập' : 'Chi tiêu';
  }
}
