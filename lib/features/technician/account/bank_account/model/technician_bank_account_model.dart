class TechnicianBankAccountModel {
  final int id;
  final String bankCode;
  final String maskedAccountNumber;
  final String accountHolder;
  final bool verified;
  final DateTime? createdAt;

  const TechnicianBankAccountModel({
    required this.id,
    required this.bankCode,
    required this.maskedAccountNumber,
    required this.accountHolder,
    required this.verified,
    this.createdAt,
  });

  factory TechnicianBankAccountModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final bankCode = json['bank_code'];
    final maskedAccountNumber = json['masked_account_number'];
    final accountHolder = json['account_holder'];
    final verified = json['verified'];

    if (id is! num ||
        bankCode is! String ||
        maskedAccountNumber is! String ||
        accountHolder is! String ||
        verified is! bool) {
      throw const FormatException('Invalid bank account response');
    }

    return TechnicianBankAccountModel(
      id: id.toInt(),
      bankCode: bankCode,
      maskedAccountNumber: maskedAccountNumber,
      accountHolder: accountHolder,
      verified: verified,
      createdAt: json['created_at'] == null
          ? null
          : DateTime.tryParse(json['created_at'].toString()),
    );
  }
}

class TechnicianBankOption {
  final String code;
  final String name;

  const TechnicianBankOption(this.code, this.name);

  static const supportedBanks = <TechnicianBankOption>[
    TechnicianBankOption('MB', 'MB Bank'),
    TechnicianBankOption('VCB', 'Vietcombank'),
    TechnicianBankOption('BIDV', 'BIDV'),
    TechnicianBankOption('CTG', 'VietinBank'),
    TechnicianBankOption('TCB', 'Techcombank'),
    TechnicianBankOption('VPB', 'VPBank'),
    TechnicianBankOption('ACB', 'ACB'),
    TechnicianBankOption('TPB', 'TPBank'),
    TechnicianBankOption('STB', 'Sacombank'),
    TechnicianBankOption('HDB', 'HDBank'),
    TechnicianBankOption('VIB', 'VIB'),
    TechnicianBankOption('SHB', 'SHB'),
  ];

  static String displayNameFor(String code) {
    for (final bank in supportedBanks) {
      if (bank.code.toLowerCase() == code.toLowerCase()) return bank.name;
    }
    return code;
  }
}
