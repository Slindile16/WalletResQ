import 'package:flutter_test/flutter_test.dart';
import 'package:walletresq/features/home/domain/dashboard_financial_summary.dart';

void main() {
  group('DashboardFinancialSummary', () {
    final now = DateTime(2026, 12, 28, 12);

    test('keeps monthly commitments separate by currency', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(currency: 'ZAR', amount: 159, billingCycle: 'monthly'),
          _record(currency: 'USD', amount: 10, billingCycle: 'monthly'),
          _record(currency: 'EUR', amount: 8, billingCycle: 'monthly'),
        ],
        now: now,
      );

      expect(
        summary.currencies.map((item) => item.currency).toList(),
        ['EUR', 'USD', 'ZAR'],
      );
      expect(summary.currencies[0].monthlyCommitment, 8);
      expect(summary.currencies[1].monthlyCommitment, 10);
      expect(summary.currencies[2].monthlyCommitment, 159);
      expect(summary.activeSubscriptionCount, 3);
    });

    test('converts supported billing cycles to monthly equivalents', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(currency: 'ZAR', amount: 120, billingCycle: 'weekly'),
          _record(currency: 'ZAR', amount: 100, billingCycle: 'monthly'),
          _record(currency: 'ZAR', amount: 300, billingCycle: 'quarterly'),
          _record(currency: 'ZAR', amount: 1200, billingCycle: 'yearly'),
        ],
        now: now,
      );

      expect(summary.currencies.single.monthlyCommitment, 120 * 52 / 12 + 100 + 100 + 100);
    });

    test('counts missing amounts and unsupported cycles instead of treating them as zero', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(currency: 'ZAR', amount: null, billingCycle: 'monthly'),
          _record(currency: 'ZAR', amount: 50, billingCycle: 'every two months'),
        ],
        now: now,
      );

      expect(summary.incompleteMonthlyCommitmentCount, 2);
      expect(summary.currencies.single.monthlyCommitment, 0);
    });

    test('calculates remaining payments only for upcoming renewals this month', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(
            currency: 'ZAR',
            amount: 159,
            billingCycle: 'monthly',
            renewal: DateTime(2026, 12, 29),
          ),
          _record(
            currency: 'ZAR',
            amount: 99,
            billingCycle: 'monthly',
            renewal: DateTime(2026, 12, 1),
          ),
          _record(
            currency: 'ZAR',
            amount: 200,
            billingCycle: 'monthly',
            renewal: DateTime(2027, 1, 5),
          ),
        ],
        now: now,
      );

      expect(summary.currencies.single.remainingThisMonth, 159);
    });

    test('tracks missing amount for an upcoming payment', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(
            currency: 'ZAR',
            amount: null,
            billingCycle: 'monthly',
            renewal: DateTime(2026, 12, 30),
          ),
        ],
        now: now,
      );

      expect(summary.incompleteRemainingCount, 1);
    });

    test('does not include cancelled subscriptions in financial totals', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(
            currency: 'ZAR',
            amount: 159,
            billingCycle: 'monthly',
            status: 'cancelled',
          ),
        ],
        now: now,
      );

      expect(summary.activeSubscriptionCount, 0);
      expect(summary.currencies, isEmpty);
    });

    test('places subscriptions without a currency in a separate group', () {
      final summary = DashboardFinancialSummary.calculate(
        [
          _record(currency: '', amount: 25, billingCycle: 'monthly'),
        ],
        now: now,
      );

      expect(summary.currencies.single.currency, 'UNKNOWN');
      expect(summary.currencies.single.monthlyCommitment, 25);
    });
  });
}

SubscriptionFinancialRecord _record({
  required String currency,
  required double? amount,
  required String billingCycle,
  String status = 'active',
  DateTime? renewal,
}) {
  return SubscriptionFinancialRecord(
    currency: currency,
    amount: amount,
    billingCycle: billingCycle,
    status: status,
    nextRenewalDate: renewal,
  );
}
