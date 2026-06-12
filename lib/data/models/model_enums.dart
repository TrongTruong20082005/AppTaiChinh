enum WalletType {
  cash,
  bank,
  eWallet,
  saving,
  other,
}

enum TransactionType {
  income,
  expense,
}

String walletTypeToString(WalletType type) {
  switch (type) {
    case WalletType.cash:
      return 'cash';
    case WalletType.bank:
      return 'bank';
    case WalletType.eWallet:
      return 'e_wallet';
    case WalletType.saving:
      return 'saving';
    case WalletType.other:
      return 'other';
  }
}

WalletType walletTypeFromString(String value) {
  switch (value) {
    case 'cash':
      return WalletType.cash;
    case 'bank':
      return WalletType.bank;
    case 'e_wallet':
      return WalletType.eWallet;
    case 'saving':
      return WalletType.saving;
    case 'other':
      return WalletType.other;
    default:
      return WalletType.other;
  }
}

String transactionTypeToString(TransactionType type) {
  switch (type) {
    case TransactionType.income:
      return 'income';
    case TransactionType.expense:
      return 'expense';
  }
}

TransactionType transactionTypeFromString(String value) {
  switch (value) {
    case 'income':
      return TransactionType.income;
    case 'expense':
      return TransactionType.expense;
    default:
      return TransactionType.expense;
  }
}
