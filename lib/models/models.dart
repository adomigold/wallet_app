class User {
  final String id;
  final String email;
  final String fullName;
  final String role;

  User(
      {required this.id,
      required this.email,
      required this.fullName,
      required this.role});

  factory User.fromJson(Map<String, dynamic> j) => User(
        id: j['id'],
        email: j['email'],
        fullName: j['fullName'],
        role: j['role'],
      );
}

class Wallet {
  final String walletId;
  final double balance;
  final String currency;

  Wallet(
      {required this.walletId, required this.balance, required this.currency});

  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
        walletId: j['walletId'],
        balance: (j['balance'] as num).toDouble(),
        currency: j['currency'],
      );
}

class Transaction {
  final String id;
  final String type;
  final double amount;
  final String currency;
  final String? description;
  final String? senderWalletId;
  final String receiverWalletId;
  final DateTime createdAt;

  Transaction({
    required this.id,
    required this.type,
    required this.amount,
    required this.currency,
    this.description,
    this.senderWalletId,
    required this.receiverWalletId,
    required this.createdAt,
  });

  factory Transaction.fromJson(Map<String, dynamic> j) => Transaction(
        id: j['id'],
        type: j['type'],
        amount: double.parse(j['amount'].toString()),
        currency: j['currency'],
        description: j['description'],
        senderWalletId: j['sender_wallet_id'],
        receiverWalletId: j['receiver_wallet_id'],
        createdAt: DateTime.parse(j['created_at']),
      );
}

class TopupRequest {
  final String id;
  final double amount;
  final String currency;
  final String status;
  final String? notes;
  final DateTime createdAt;

  TopupRequest({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    this.notes,
    required this.createdAt,
  });

  factory TopupRequest.fromJson(Map<String, dynamic> j) => TopupRequest(
        id: j['id'],
        amount: double.parse(j['amount'].toString()),
        currency: j['currency'],
        status: j['status'],
        notes: j['notes'],
        createdAt: DateTime.parse(j['created_at']),
      );
}
