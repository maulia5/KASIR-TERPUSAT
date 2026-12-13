import 'dart:convert';

export 'produk_model.dart';
export 'transaksi_model.dart';
export 'user_model.dart';

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.minStock = 5,
    this.imageUrl,
    this.userId,
    this.category,
    this.description,
  });

  final String id;
  final String name;
  final int price;
  final int stock;
  final int minStock;
  final String? imageUrl;
  final int? userId;
  final String? category;
  final String? description;

  bool get isLowStock => stock <= minStock;
  bool get isOutOfStock => stock <= 0;
  double get stockRatio => minStock > 0 ? (stock / (minStock * 2)).clamp(0.0, 1.0) : 1.0;

  Product copyWith({
    String? name,
    int? price,
    int? stock,
    int? minStock,
    String? imageUrl,
    int? userId,
    String? category,
    String? description,
  }) {
    return Product(
      id: id,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      minStock: minStock ?? this.minStock,
      imageUrl: imageUrl ?? this.imageUrl,
      userId: userId ?? this.userId,
      category: category ?? this.category,
      description: description ?? this.description,
    );
  }
}

enum OrderStatus { draft, sent, paid, failed }

class OrderItem {
  const OrderItem({
    required this.id,
    required this.token,
    required this.customerName,
    required this.productName,
    required this.quantity,
    required this.unitPrice,
    required this.notes,
    required this.createdAt,
    this.status = OrderStatus.draft,
    this.userId = 0,
    this.items,
    this.totalVal,
    this.paymentMethod = 'cash',
    this.paymentStatus = 'pending',
    this.paymentReference,
    this.paidAt,
  });

  final String id;
  final String token;
  final String customerName;
  final String productName;
  final int quantity;
  final int unitPrice;
  final String notes;
  final DateTime createdAt;
  final OrderStatus status;
  final int userId;
  final List<dynamic>? items;
  final int? totalVal;
  final String paymentMethod;
  final String paymentStatus;
  final String? paymentReference;
  final DateTime? paidAt;

  int get total {
    if (totalVal != null && totalVal! > 0) {
      return totalVal!;
    }
    if (items != null && items!.isNotEmpty) {
      return items!.fold<num>(0, (sum, it) => sum + ((it['unit_price'] ?? it['price'] ?? 0) * (it['quantity'] ?? it['qty'] ?? 1))).toInt();
    }
    return quantity * unitPrice;
  }

  OrderItem copyWith({
    OrderStatus? status,
    int? userId,
    List<dynamic>? items,
    String? paymentMethod,
    String? paymentStatus,
    String? paymentReference,
    DateTime? paidAt,
  }) {
    return OrderItem(
      id: id,
      token: token,
      customerName: customerName,
      productName: productName,
      quantity: quantity,
      unitPrice: unitPrice,
      notes: notes,
      createdAt: createdAt,
      status: status ?? this.status,
      userId: userId ?? this.userId,
      items: items ?? this.items,
      totalVal: totalVal,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      paymentReference: paymentReference ?? this.paymentReference,
      paidAt: paidAt ?? this.paidAt,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    String statusRaw = (json['status'] ?? json['order_status'] ?? json['status_text'] ?? '').toString();
    OrderStatus parsedStatus = OrderStatus.draft;
    if (statusRaw.isNotEmpty) {
      final s = statusRaw.toLowerCase();
      if (s.contains('paid') || s.contains('success')) {
        parsedStatus = OrderStatus.paid;
      } else if (s.contains('sent') || s.contains('pending')) {
        parsedStatus = OrderStatus.sent;
      } else if (s.contains('failed') || s.contains('cancel')) {
        parsedStatus = OrderStatus.failed;
      } else {
        parsedStatus = OrderStatus.draft;
      }
    } else if (json['status'] is int) {
      final i = json['status'] as int;
      if (i == 2) {
        parsedStatus = OrderStatus.paid;
      } else if (i == 1) {
        parsedStatus = OrderStatus.sent;
      } else if (i == 3) {
        parsedStatus = OrderStatus.failed;
      } else {
        parsedStatus = OrderStatus.draft;
      }
    }

    DateTime created;
    try {
      created = DateTime.parse((json['createdAt'] ?? json['created_at'] ?? json['date'] ?? DateTime.now().toIso8601String()).toString());
    } catch (_) {
      created = DateTime.now();
    }

    DateTime? paidDate;
    if (json['paid_at'] != null && json['paid_at'].toString().isNotEmpty) {
      try {
        paidDate = DateTime.parse(json['paid_at'].toString());
      } catch (_) {}
    }

    final int uid = (json['user_id'] as num?)?.toInt() ?? int.tryParse((json['userId'] ?? '').toString()) ?? 0;

    List<dynamic>? parsedItems;
    if (json['items'] != null && json['items'] is List) {
      parsedItems = json['items'] as List<dynamic>;
    } else if (json['items_json'] != null) {
      try {
        if (json['items_json'] is String) {
          parsedItems = jsonDecode(json['items_json'] as String) as List<dynamic>;
        } else if (json['items_json'] is List) {
          parsedItems = json['items_json'] as List<dynamic>;
        }
      } catch (_) {
        // ignore
      }
    }

    final method = (json['payment_method'] ?? json['metode_pembayaran'] ?? 'cash').toString();
    final payStatus = (json['payment_status'] ?? (parsedStatus == OrderStatus.paid ? 'settlement' : 'pending')).toString();
    final payRef = json['payment_reference']?.toString();

    return OrderItem(
      id: (json['id'] ?? json['order_id'] ?? '').toString(),
      token: (json['token'] ?? json['no_token'] ?? json['token_number'] ?? json['transaction_number'] ?? '').toString(),
      customerName: (json['customerName'] ?? json['customer_name'] ?? json['name'] ?? '').toString(),
      productName: (json['productName'] ?? json['product_name'] ?? json['product'] ?? '').toString(),
      quantity: int.tryParse((json['quantity'] ?? json['qty'] ?? '0').toString()) ?? 0,
      unitPrice: int.tryParse((json['unitPrice'] ?? json['unit_price'] ?? json['price'] ?? '0').toString()) ?? 0,
      notes: (json['notes'] ?? json['note'] ?? '').toString(),
      createdAt: created,
      status: parsedStatus,
      userId: uid,
      items: parsedItems,
      totalVal: int.tryParse((json['total'] ?? '0').toString()) ?? 0,
      paymentMethod: method,
      paymentStatus: payStatus,
      paymentReference: payRef,
      paidAt: paidDate,
    );
  }
}

class TransactionRecord {
  const TransactionRecord({
    required this.id,
    required this.tokens,
    required this.total,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final List<String> tokens;
  final int total;
  final OrderStatus status;
  final DateTime createdAt;
}

class DisbursementAccount {
  final int id;
  final int userId;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final double commissionRate;

  DisbursementAccount({
    required this.id,
    required this.userId,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    this.commissionRate = 5.0,
  });

  factory DisbursementAccount.fromJson(Map<String, dynamic> json) {
    return DisbursementAccount(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      bankName: (json['bank_name'] ?? 'BCA').toString(),
      accountNumber: (json['account_number'] ?? '-').toString(),
      accountName: (json['account_name'] ?? '-').toString(),
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 5.0,
    );
  }
}

class DisbursementRecord {
  final int id;
  final String code;
  final int stanId;
  final String stanName;
  final int grossAmount;
  final double commissionRate;
  final int commissionAmount;
  final int netAmount;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final String status;
  final String? paymentReference;
  final String transferMethod;
  final String? notes;
  final DateTime? disbursedAt;

  DisbursementRecord({
    required this.id,
    required this.code,
    required this.stanId,
    required this.stanName,
    required this.grossAmount,
    required this.commissionRate,
    required this.commissionAmount,
    required this.netAmount,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    required this.status,
    this.paymentReference,
    this.transferMethod = 'transfer_bank',
    this.notes,
    this.disbursedAt,
  });

  factory DisbursementRecord.fromJson(Map<String, dynamic> json) {
    DateTime? dt;
    if (json['disbursed_at'] != null) {
      dt = DateTime.tryParse(json['disbursed_at'].toString());
    }
    return DisbursementRecord(
      id: (json['id'] as num?)?.toInt() ?? 0,
      code: (json['disbursement_code'] ?? json['code'] ?? '').toString(),
      stanId: (json['stan_id'] as num?)?.toInt() ?? 0,
      stanName: (json['stan_name'] ?? '').toString(),
      grossAmount: ((json['gross_amount'] as num?)?.toDouble() ?? 0.0).round(),
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 5.0,
      commissionAmount: ((json['commission_amount'] as num?)?.toDouble() ?? 0.0).round(),
      netAmount: ((json['net_amount'] as num?)?.toDouble() ?? 0.0).round(),
      bankName: (json['bank_name'] ?? 'BCA').toString(),
      accountNumber: (json['account_number'] ?? '-').toString(),
      accountName: (json['account_name'] ?? '-').toString(),
      status: (json['status'] ?? 'completed').toString(),
      paymentReference: json['payment_reference']?.toString(),
      transferMethod: (json['transfer_method'] ?? 'transfer_bank').toString(),
      notes: json['notes']?.toString(),
      disbursedAt: dt,
    );
  }
}

class StanSettlementItem {
  final int stanId;
  final String stanName;
  final String stanEmail;
  final String bankName;
  final String accountNumber;
  final String accountName;
  final double commissionRate;
  final int grossOmzet;
  final int commissionAmount;
  final int netAmount;
  final int unsettledGross;
  final int unsettledCommission;
  final int unsettledNet;
  final int disbursedGross;
  final int disbursedNet;
  final bool canDisburse;

  StanSettlementItem({
    required this.stanId,
    required this.stanName,
    required this.stanEmail,
    required this.bankName,
    required this.accountNumber,
    required this.accountName,
    required this.commissionRate,
    required this.grossOmzet,
    required this.commissionAmount,
    required this.netAmount,
    required this.unsettledGross,
    required this.unsettledCommission,
    required this.unsettledNet,
    required this.disbursedGross,
    required this.disbursedNet,
    required this.canDisburse,
  });

  factory StanSettlementItem.fromJson(Map<String, dynamic> json) {
    return StanSettlementItem(
      stanId: (json['stan_id'] as num?)?.toInt() ?? 0,
      stanName: (json['stan_name'] ?? '').toString(),
      stanEmail: (json['stan_email'] ?? '').toString(),
      bankName: (json['bank_name'] ?? 'BCA').toString(),
      accountNumber: (json['account_number'] ?? '-').toString(),
      accountName: (json['account_name'] ?? '-').toString(),
      commissionRate: (json['commission_rate'] as num?)?.toDouble() ?? 5.0,
      grossOmzet: ((json['gross_omzet'] as num?)?.toDouble() ?? 0.0).round(),
      commissionAmount: ((json['commission_amount'] as num?)?.toDouble() ?? 0.0).round(),
      netAmount: ((json['net_amount'] as num?)?.toDouble() ?? 0.0).round(),
      unsettledGross: ((json['unsettled_gross'] as num?)?.toDouble() ?? 0.0).round(),
      unsettledCommission: ((json['unsettled_commission'] as num?)?.toDouble() ?? 0.0).round(),
      unsettledNet: ((json['unsettled_net'] as num?)?.toDouble() ?? 0.0).round(),
      disbursedGross: ((json['disbursed_gross'] as num?)?.toDouble() ?? 0.0).round(),
      disbursedNet: ((json['disbursed_net'] as num?)?.toDouble() ?? 0.0).round(),
      canDisburse: json['can_disburse'] == true,
    );
  }
}

class ReconciliationSummary {
  final int totalCashierIn;
  final int totalPaidTransactions;
  final int totalStanGross;
  final int totalCommission;
  final int totalNetDue;
  final int totalPendingSettlement;
  final int totalDisbursed;
  final double discrepancy;
  final bool isBalanced;
  final String gatewayMode;
  final String holdingAccountName;
  final int holdingBalance;
  final int? xenditBalance;
  final List<StanSettlementItem> stans;

  ReconciliationSummary({
    required this.totalCashierIn,
    required this.totalPaidTransactions,
    required this.totalStanGross,
    required this.totalCommission,
    required this.totalNetDue,
    required this.totalPendingSettlement,
    required this.totalDisbursed,
    required this.discrepancy,
    required this.isBalanced,
    this.gatewayMode = 'simulator',
    this.holdingAccountName = 'Penampung Kasir Pusat',
    this.holdingBalance = 0,
    this.xenditBalance,
    required this.stans,
  });

  factory ReconciliationSummary.fromJson(Map<String, dynamic> json) {
    final rawStans = json['stans'] as List<dynamic>? ?? [];
    final gateway = json['gateway_info'] as Map<String, dynamic>? ?? {};
    final totalIn = ((json['total_cashier_in'] as num?)?.toDouble() ?? 0.0).round();
    final totalDisb = ((json['total_disbursed'] as num?)?.toDouble() ?? 0.0).round();

    return ReconciliationSummary(
      totalCashierIn: totalIn,
      totalPaidTransactions: (json['total_paid_transactions'] as num?)?.toInt() ?? 0,
      totalStanGross: ((json['total_stan_gross'] as num?)?.toDouble() ?? 0.0).round(),
      totalCommission: ((json['total_commission'] as num?)?.toDouble() ?? 0.0).round(),
      totalNetDue: ((json['total_net_due'] as num?)?.toDouble() ?? 0.0).round(),
      totalPendingSettlement: ((json['total_pending_settlement'] as num?)?.toDouble() ?? 0.0).round(),
      totalDisbursed: totalDisb,
      discrepancy: (json['discrepancy'] as num?)?.toDouble() ?? 0.0,
      isBalanced: json['is_balanced'] == true,
      gatewayMode: (gateway['mode'] ?? 'simulator').toString(),
      holdingAccountName: (gateway['holding_account_name'] ?? 'Penampung Kasir Pusat').toString(),
      holdingBalance: ((gateway['holding_balance'] as num?)?.toDouble() ??
              (totalIn - totalDisb).clamp(0, totalIn).toDouble())
          .round(),
      xenditBalance: gateway['xendit_balance'] != null
          ? ((gateway['xendit_balance'] as num).toDouble()).round()
          : null,
      stans: rawStans.map((s) => StanSettlementItem.fromJson(s as Map<String, dynamic>)).toList(),
    );
  }
}
