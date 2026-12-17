/// Summary of a completed offline-first SQLite <-> Firestore sync run.
class SyncSummary {
  const SyncSummary({
    required this.pushedExpenses,
    required this.pushedBudgets,
    required this.pulledExpenses,
    required this.pulledBudgets,
    required this.syncedAtMs,
    this.pushedIncomes = 0,
    this.pulledIncomes = 0,
  });

  final int pushedExpenses;
  final int pushedBudgets;
  final int pulledExpenses;
  final int pulledBudgets;
  final int syncedAtMs;
  final int pushedIncomes;
  final int pulledIncomes;

  int get totalSynced =>
      pushedExpenses +
      pushedBudgets +
      pushedIncomes +
      pulledExpenses +
      pulledBudgets +
      pulledIncomes;
}
