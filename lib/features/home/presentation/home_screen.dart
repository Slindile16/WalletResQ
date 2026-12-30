import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../email_intelligence/data/subscription_repository.dart';
import '../domain/dashboard_financial_summary.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptions = ref.watch(userSubscriptionsProvider);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('WalletResQ'),
        actions: [
          IconButton(
            tooltip: 'Refresh subscriptions',
            onPressed: () => ref.invalidate(userSubscriptionsProvider),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: subscriptions.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _LoadError(
                onRetry: () => ref.invalidate(userSubscriptionsProvider),
              ),
              data: (rows) => _DashboardContent(rows: rows, isDark: isDark),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  const _DashboardContent({required this.rows, required this.isDark});

  final List<models.Row> rows;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final subscriptions = rows.map(_Subscription.fromRow).toList()
      ..sort((a, b) {
        if (a.nextRenewalDate == null) return 1;
        if (b.nextRenewalDate == null) return -1;
        return a.nextRenewalDate!.compareTo(b.nextRenewalDate!);
      });

    final active = subscriptions
        .where(
          (item) =>
              item.status.toLowerCase() == 'active' ||
              item.status.toLowerCase() == 'trial',
        )
        .toList();
    final financialSummary = DashboardFinancialSummary.calculate(
      active.map(
        (item) => SubscriptionFinancialRecord(
          currency: item.currency,
          amount: item.amount,
          billingCycle: item.billingCycle,
          status: item.status,
          nextRenewalDate: item.nextRenewalDate,
        ),
      ),
      now: now,
    );

    return ListView(
      padding: AppSpacing.screenPaddingAll,
      children: [
        Text(
          'Stay ahead of every payment.',
          style: theme.textTheme.headlineSmall?.copyWith(
            color: isDark ? AppColors.gold : AppColors.deepEmerald,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Your subscriptions, spending commitments and upcoming renewals in one place.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        _CommitmentCard(
          summary: financialSummary,
          isDark: isDark,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text('Upcoming payments', style: theme.textTheme.titleLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            OutlinedButton.icon(
              onPressed: () => context.push(AppRoutes.subscriptions),
              icon: const Icon(Icons.manage_accounts_outlined),
              label: const Text('Manage'),
            ),
            TextButton.icon(
              onPressed: () => context.push(AppRoutes.emailImport),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Add subscription'),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        if (subscriptions.isEmpty)
          _EmptySubscriptions(
            onImport: () => context.push(AppRoutes.emailImport),
          )
        else ...[
          for (final item in subscriptions.take(5))
            _SubscriptionTile(subscription: item),
          if (subscriptions.length > 5)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                '${subscriptions.length - 5} more subscriptions saved',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Connect Gmail'),
            subtitle: const Text(
              'Find subscription emails with read-only access.',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(AppRoutes.gmailConnection),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Card(
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              children: [
                Icon(Icons.shield_outlined, color: AppColors.gold, size: 30),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Wallet Protection',
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.xxs),
                      Text(
                        'Renewal reminders and trial protection are coming next.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CommitmentCard extends StatelessWidget {
  const _CommitmentCard({required this.summary, required this.isDark});

  final DashboardFinancialSummary summary;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = isDark ? AppColors.gold : AppColors.white;
    return Card(
      color: AppColors.deepEmerald,
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'TOTAL MONTHLY COMMITMENT',
              style: theme.textTheme.labelMedium?.copyWith(
                color: AppColors.white.withValues(alpha: 0.78),
                letterSpacing: 1.1,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (var index = 0; index < summary.currencies.length; index++) ...[
              if (index > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                Divider(color: AppColors.white.withValues(alpha: 0.22)),
                const SizedBox(height: AppSpacing.sm),
              ],
              _CurrencyCommitment(
                summary: summary.currencies[index],
                foreground: foreground,
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Divider(color: AppColors.white.withValues(alpha: 0.22)),
            const SizedBox(height: AppSpacing.sm),
            _Metric(
              label: 'Active subscriptions',
              value: '${summary.activeSubscriptionCount}',
              color: foreground,
            ),
            if (summary.incompleteMonthlyCommitmentCount > 0 ||
                summary.incompleteRemainingCount > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                'Some totals are incomplete because ${summary.incompleteMonthlyCommitmentCount} subscription(s) need an amount or supported billing cycle, and ${summary.incompleteRemainingCount} upcoming payment(s) need an amount.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: AppColors.white.withValues(alpha: 0.78),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CurrencyCommitment extends StatelessWidget {
  const _CurrencyCommitment({
    required this.summary,
    required this.foreground,
  });

  final CurrencyFinancialSummary summary;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyLabel = summary.currency == 'UNKNOWN'
        ? 'Currency not set'
        : summary.currency;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currencyLabel,
          style: theme.textTheme.titleSmall?.copyWith(
            color: AppColors.gold,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: _Metric(
                label: 'Monthly commitment',
                value: _money(summary.monthlyCommitment, summary.currency),
                color: foreground,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: _Metric(
                label: 'Remaining this month',
                value: _money(summary.remainingThisMonth, summary.currency),
                color: foreground,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: AppColors.white.withValues(alpha: 0.78),
          ),
        ),
      ],
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  const _SubscriptionTile({required this.subscription});

  final _Subscription subscription;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final date = subscription.nextRenewalDate;
    final dateLabel = date == null
        ? 'Renewal date not set'
        : '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(
            Icons.subscriptions_outlined,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(subscription.provider, style: theme.textTheme.titleMedium),
        subtitle: Text('$dateLabel • ${subscription.billingCycle}'),
        trailing: Text(
          subscription.amount == null
              ? 'Amount n/a'
              : _money(subscription.amount!, subscription.currency),
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _EmptySubscriptions extends StatelessWidget {
  const _EmptySubscriptions({required this.onImport});

  final VoidCallback onImport;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: AppSpacing.cardPadding,
        child: Column(
          children: [
            Icon(
              Icons.mark_email_read_outlined,
              size: 42,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Your subscription list starts here',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Import a billing email and review the details before adding it to WalletResQ.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.icon(
              onPressed: onImport,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Import an email'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  const _LoadError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPaddingAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_outlined, size: 42),
            const SizedBox(height: AppSpacing.md),
            const Text('We could not load your subscriptions.'),
            const SizedBox(height: AppSpacing.sm),
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }
}

class _Subscription {
  const _Subscription({
    required this.provider,
    required this.billingCycle,
    required this.status,
    required this.currency,
    required this.amount,
    required this.nextRenewalDate,
  });

  factory _Subscription.fromRow(models.Row row) {
    final data = row.data;
    final rawAmount = data['amount'];
    final rawDate = data['nextRenewalDate'];
    return _Subscription(
      provider: data['provider'] as String? ?? 'Subscription',
      billingCycle: data['billingCycle'] as String? ?? 'unknown',
      status: data['status'] as String? ?? 'unknown',
      currency: data['currency'] as String? ?? '',
      amount: rawAmount is num ? rawAmount.toDouble() : null,
      nextRenewalDate: rawDate is String
          ? DateTime.tryParse(rawDate)?.toLocal()
          : null,
    );
  }

  final String provider;
  final String billingCycle;
  final String status;
  final String currency;
  final double? amount;
  final DateTime? nextRenewalDate;

  double get monthlyEquivalent {
    final value = amount ?? 0;
    return switch (billingCycle.toLowerCase()) {
      'weekly' => value * 52 / 12,
      'monthly' => value,
      'quarterly' => value / 3,
      'yearly' => value / 12,
      _ => 0,
    };
  }
}

String _money(double amount, String currency) {
  final symbol = switch (currency.toUpperCase()) {
    'ZAR' => 'R',
    'USD' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    'UNKNOWN' || '' => '',
    _ => '$currency ',
  };
  return '$symbol${amount.toStringAsFixed(2)}';
}

String _month(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][month - 1];
