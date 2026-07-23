import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/debt_entry.dart';

class DebtNotifier extends StateNotifier<List<DebtEntry>> {
  DebtNotifier() : super([]);

  void addEntry(DebtEntry entry) {
    state = [entry, ...state];
  }

  void markPaid(String id, double amount) {
    state = state.map((e) {
      if (e.id != id) return e;
      final newPaid = (e.paidAmount + amount).clamp(0, e.amount);
      final newStatus =
          newPaid >= e.amount ? DebtStatus.paid : DebtStatus.partial;
      return e.copyWith(paidAmount: newPaid.toDouble(), status: newStatus);
    }).toList();
  }

  void deleteEntry(String id) {
    state = state.where((e) => e.id != id).toList();
  }

  List<DebtEntry> get receivables =>
      state.where((e) => e.type == DebtType.receivable).toList();

  List<DebtEntry> get payables =>
      state.where((e) => e.type == DebtType.payable).toList();

  double get totalReceivable => receivables
      .where((e) => e.status != DebtStatus.paid)
      .fold(0, (sum, e) => sum + e.remaining);

  double get totalPayable => payables
      .where((e) => e.status != DebtStatus.paid)
      .fold(0, (sum, e) => sum + e.remaining);

  double get netBalance => totalReceivable - totalPayable;
}

final debtProvider =
    StateNotifierProvider<DebtNotifier, List<DebtEntry>>((ref) {
  return DebtNotifier();
});

// Convenience providers
final receivablesProvider = Provider<List<DebtEntry>>((ref) {
  return ref.watch(debtProvider.notifier).receivables;
});

final payablesProvider = Provider<List<DebtEntry>>((ref) {
  return ref.watch(debtProvider.notifier).payables;
});
