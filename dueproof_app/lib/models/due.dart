enum DueStatus { due, paid }

class Due {
  Due({
    this.id,
    required this.partyName,
    required this.phone,
    required this.amount,
    this.paidAmount = 0,
    required this.dueDate,
    required this.status,
    this.billImagePath,
    this.notes,
    required this.createdAt,
    this.paidAt,
  });

  final int? id;
  final String partyName;
  final String phone;
  final double amount;
  final double paidAmount;
  final DateTime dueDate;
  final DueStatus status;
  final String? billImagePath;
  final String? notes;
  final DateTime createdAt;
  final DateTime? paidAt;

  double get remainingAmount =>
      status == DueStatus.paid ? 0 : (amount - paidAmount).clamp(0, amount);

  Due copyWith({
    int? id,
    String? partyName,
    String? phone,
    double? amount,
    double? paidAmount,
    DateTime? dueDate,
    DueStatus? status,
    String? billImagePath,
    String? notes,
    DateTime? createdAt,
    DateTime? paidAt,
  }) {
    return Due(
      id: id ?? this.id,
      partyName: partyName ?? this.partyName,
      phone: phone ?? this.phone,
      amount: amount ?? this.amount,
      paidAmount: paidAmount ?? this.paidAmount,
      dueDate: dueDate ?? this.dueDate,
      status: status ?? this.status,
      billImagePath: billImagePath ?? this.billImagePath,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      paidAt: paidAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'party_name': partyName,
    'phone': phone,
    'amount': amount,
    'paid_amount': paidAmount,
    'due_date': dueDate.toUtc().toIso8601String(),
    'status': status == DueStatus.paid ? 'PAID' : 'DUE',
    'bill_image_path': billImagePath,
    'notes': notes,
    'created_at': createdAt.toUtc().toIso8601String(),
    'paid_at': paidAt?.toUtc().toIso8601String(),
  };

  factory Due.fromMap(Map<String, Object?> map) => Due(
    id: map['id'] as int?,
    partyName: map['party_name'] as String,
    phone: map['phone'] as String,
    amount: (map['amount'] as num).toDouble(),
    paidAmount: (map['paid_amount'] as num?)?.toDouble() ?? 0,
    dueDate: DateTime.parse(map['due_date'] as String),
    status: map['status'] == 'PAID' ? DueStatus.paid : DueStatus.due,
    billImagePath: map['bill_image_path'] as String?,
    notes: map['notes'] as String?,
    createdAt: DateTime.parse(map['created_at'] as String),
    paidAt: map['paid_at'] == null
        ? null
        : DateTime.parse(map['paid_at'] as String),
  );
}
