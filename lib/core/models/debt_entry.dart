import 'package:uuid/uuid.dart';

enum DebtType { receivable, payable }

enum DebtStatus { pending, partial, paid }

class DebtEntry {
  final String id;
  final String personName;
  final String personPhone;
  final String? bkashNumber;
  final String? nagadNumber;
  final double amount;
  final double paidAmount;
  final DebtType type;
  final String? reason;
  final DateTime? dueDate;
  final DateTime createdAt;
  final DebtStatus status;

  const DebtEntry({
    required this.id,
    required this.personName,
    required this.personPhone,
    this.bkashNumber,
    this.nagadNumber,
    required this.amount,
    this.paidAmount = 0,
    required this.type,
    this.reason,
    this.dueDate,
    required this.createdAt,
    this.status = DebtStatus.pending,
  });

  double get remaining => amount - paidAmount;

  String get shareToken => 'hisab_${id.replaceAll('-', '').substring(0, 16)}';

  String get shareableLink => 'https://hisab.app/pay/$shareToken';

  DebtEntry copyWith({
    double? paidAmount,
    DebtStatus? status,
  }) {
    return DebtEntry(
      id: id,
      personName: personName,
      personPhone: personPhone,
      bkashNumber: bkashNumber,
      nagadNumber: nagadNumber,
      amount: amount,
      paidAmount: paidAmount ?? this.paidAmount,
      type: type,
      reason: reason,
      dueDate: dueDate,
      createdAt: createdAt,
      status: status ?? this.status,
    );
  }

  static DebtEntry create({
    required String personName,
    required String personPhone,
    String? bkashNumber,
    String? nagadNumber,
    required double amount,
    required DebtType type,
    String? reason,
    DateTime? dueDate,
  }) {
    return DebtEntry(
      id: const Uuid().v4(),
      personName: personName,
      personPhone: personPhone,
      bkashNumber: bkashNumber,
      nagadNumber: nagadNumber,
      amount: amount,
      type: type,
      reason: reason,
      dueDate: dueDate,
      createdAt: DateTime.now(),
    );
  }
}
