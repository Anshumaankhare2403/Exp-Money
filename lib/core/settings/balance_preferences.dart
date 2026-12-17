/// Persistence contract for user-configured starting wallet/bank balance.
abstract interface class BalancePreferences {
  Future<int> loadOpeningBalanceCents({String? userId});

  Future<void> saveOpeningBalanceCents(int amountCents, {String? userId});
}
