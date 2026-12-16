/// Summary of a completed offline-first SQLite <-> Firestore sync run.
class SyncSummary {
  const SyncSummary({
    required this.pushedExpenses,
    required this.pushedBudgets,
    required this.pulledExpenses,
    required this.pulledBudgets,
    required this.syncedAtMs,
  });

  final int pushedExpenses;
  final int pushedBudgets;
  final int pulledExpenses;
  final int pulledBudgets;
  final int syncedAtMs;

  int get totalSynced =>
      pushedExpenses + pushedBudgets + pulledExpenses + pulledBudgets;
}
