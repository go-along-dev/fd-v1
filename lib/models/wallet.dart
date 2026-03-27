class WalletModel {
  final String id;
  final double balance;
  final DateTime createdAt;

  WalletModel({
    required this.id,
    required this.balance,
    required this.createdAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id']?.toString() ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class TransactionModel {
  final String id;
  final String type;
  final double rawAmount;
  final String status;
  final String? rideId;
  final String? tollProofUrl;
  final String? upiId;
  final String? adminNote;
  final DateTime? processedAt;
  final DateTime createdAt;

  TransactionModel({
    required this.id,
    required this.type,
    required this.rawAmount,
    required this.status,
    this.rideId,
    this.tollProofUrl,
    this.upiId,
    this.adminNote,
    this.processedAt,
    required this.createdAt,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      type: json['type'] ?? '',
      rawAmount: (json['amount'] ?? 0).toDouble(),
      status: json['status'] ?? '',
      rideId: json['ride_id']?.toString(),
      tollProofUrl: json['toll_proof_url'],
      upiId: json['upi_id'],
      adminNote: json['admin_note'],
      processedAt: json['processed_at'] != null ? DateTime.parse(json['processed_at']) : null,
      createdAt: DateTime.parse(json['created_at'] ?? DateTime.now().toIso8601String()),
    );
  }

  bool get isCredit => type.toLowerCase() == 'credit';
  String get amount => "${isCredit ? '+' : '-'} \u20B9${rawAmount.toStringAsFixed(0)}";
  String get title => isCredit ? 'Received Amount' : 'Withdrawal';
  String get date => "${createdAt.day}/${createdAt.month}/${createdAt.year}";
}
