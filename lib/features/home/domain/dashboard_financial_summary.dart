/// Currency-aware financial totals for the WalletResQ home dashboard.
///
/// Values in different currencies are deliberately never added together.
/// Records with missing amounts or unsupported billing cycles are excluded
/// from the affected total and counted so the UI can disclose incomplete data.
class SubscriptionFinancialRecord {
  const SubscriptionFinancialRecord({
    required this.currency,
    required this.amount,
    required this.billingCycle,
    required this.status,
    required this.nextRenewalDate,
  });

  final String? currency;
  final double? amount;
  final String billingCycle;
  final String status;
  final DateTime? nextRenewalDate;
}

class CurrencyFinancialSummary {
  const CurrencyFinancialSummary({
    required this.currency,
    required this.monthlyCommitment,
    required this.remainingThisMonth,
  });

  final String currency;
  final double monthlyCommitment;
  final double remainingThisMonth;
}

class DashboardFinancialSummary {
  const DashboardFinancialSummary({
    required this.currencies,
    required this.activeSubscriptionCount,
    required this.incompleteMonthlyCommitmentCount,
    required this.incompleteRemainingCount,
  });

  final List<CurrencyFinancialSummary> currencies;
  final int activeSubscriptionCount;
  final int incompleteMonthlyCommitmentCount;
  final int incompleteRemainingCount;

  factory DashboardFinancialSummary.calculate(
    Iterable<SubscriptionFinancialRecord> records, {
    required DateTime now,
  }) {
    final today = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month);
    final nextMonthStart = DateTime(now.year, now.month + 1);
    final totals = <String, _MutableCurrencyTotals>{};
    var activeCount = 0;
    var incompleteMonthlyCount = 0;
    var incompleteRemainingCount = 0;

    for (final record in records) {
      final status = record.status.trim().toLowerCase();
      if (status != 'active' && status != 'trial') continue;
      activeCount++;

      final currency = _normaliseCurrency(record.currency);
      final total = totals.putIfAbsent(currency, _MutableCurrencyTotals.new);
      final amount = record.amount;
      final monthlyAmount = _monthlyEquivalent(amount, record.billingCycle);

      if (monthlyAmount == null) {
        incompleteMonthlyCount++;
      } else {
        total.monthlyCommitment += monthlyAmount;
      }

      final renewal = record.nextRenewalDate;
      final renewsThisMonth = renewal != null &&
          !renewal.isBefore(monthStart) &&
          renewal.isBefore(nextMonthStart) &&
          !renewal.isBefore(today);

      if (renewsThisMonth) {
        if (amount == null || !amount.isFinite || amount < 0) {
          incompleteRemainingCount++;
        } else {
          total.remainingThisMonth += amount;
        }
      }
    }

    final currencies = totals.entries
        .map(
          (entry) => CurrencyFinancialSummary(
            currency: entry.key,
            monthlyCommitment: entry.value.monthlyCommitment,
            remainingThisMonth: entry.value.remainingThisMonth,
          ),
        )
        .toList()
      ..sort((a, b) => a.currency.compareTo(b.currency));

    return DashboardFinancialSummary(
      currencies: List.unmodifiable(currencies),
      activeSubscriptionCount: activeCount,
      incompleteMonthlyCommitmentCount: incompleteMonthlyCount,
      incompleteRemainingCount: incompleteRemainingCount,
    );
  }

  static String _normaliseCurrency(String? currency) {
    final value = currency?.trim().toUpperCase() ?? '';
    return value.isEmpty ? 'UNKNOWN' : value;
  }

  static double? _monthlyEquivalent(double? amount, String billingCycle) {
    if (amount == null || !amount.isFinite || amount < 0) return null;
    return switch (billingCycle.trim().toLowerCase()) {
      'weekly' => amount * 52 / 12,
      'monthly' => amount,
      'quarterly' => amount / 3,
      'yearly' => amount / 12,
      _ => null,
    };
  }
}

class _MutableCurrencyTotals {
  double monthlyCommitment = 0;
  double remainingThisMonth = 0;
}
