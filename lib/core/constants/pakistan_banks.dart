/// List of all major banks in Pakistan for dropdown selection
class PakistanBanks {
  static const List<String> all = [
    'Allied Bank Limited (ABL)',
    'Askari Bank Limited',
    'Bank Alfalah Limited',
    'Bank Al-Habib Limited',
    'Bank of Punjab (BOP)',
    'Dubai Islamic Bank Pakistan',
    'Faysal Bank Limited',
    'Habib Bank Limited (HBL)',
    'Habib Metropolitan Bank',
    'JS Bank Limited',
    'MCB Bank Limited',
    'Meezan Bank Limited',
    'National Bank of Pakistan (NBP)',
    'Samba Bank Limited',
    'Silk Bank Limited',
    'Soneri Bank Limited',
    'Standard Chartered Pakistan',
    'Summit Bank Limited',
    'United Bank Limited (UBL)',
    'JazzCash (Mobilink Microfinance)',
    'Easypaisa (Telenor Microfinance)',
    'SadaPay',
    'NayaPay',
    'Other',
  ];

  /// Validate Pakistan IBAN format (PK + 2 check digits + 4 bank code + 16 account)
  static bool isValidIban(String iban) {
    final cleaned = iban.replaceAll(' ', '').toUpperCase();
    // Pakistan IBAN: PK + 2 digits + 4 chars + 16 digits = 24 chars
    if (cleaned.length != 24) return false;
    if (!cleaned.startsWith('PK')) return false;
    // Check if remaining characters are alphanumeric
    return RegExp(r'^PK\d{2}[A-Z]{4}\d{16}$').hasMatch(cleaned);
  }

  /// Validate account number (11-16 digits typically)
  static bool isValidAccountNumber(String accountNumber) {
    final cleaned = accountNumber.replaceAll(' ', '').replaceAll('-', '');
    if (cleaned.length < 10 || cleaned.length > 20) return false;
    return RegExp(r'^\d+$').hasMatch(cleaned);
  }

  /// Format IBAN for display (groups of 4)
  static String formatIban(String iban) {
    final cleaned = iban.replaceAll(' ', '').toUpperCase();
    final buffer = StringBuffer();
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(cleaned[i]);
    }
    return buffer.toString();
  }
}
