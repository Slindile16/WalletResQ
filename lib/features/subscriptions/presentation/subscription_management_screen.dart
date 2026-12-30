import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../email_intelligence/data/subscription_repository.dart';

class SubscriptionManagementScreen extends ConsumerWidget {
  const SubscriptionManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final subscriptions = ref.watch(userSubscriptionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('My subscriptions')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: subscriptions.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) => _MessageState(
                icon: Icons.cloud_off_outlined,
                message: 'We could not load your subscriptions.',
                actionLabel: 'Try again',
                onAction: () => ref.invalidate(userSubscriptionsProvider),
              ),
              data: (rows) {
                if (rows.isEmpty) {
                  return const _MessageState(
                    icon: Icons.subscriptions_outlined,
                    message: 'You have not saved any subscriptions yet.',
                  );
                }
                final sorted = [...rows]..sort((a, b) {
                    final aDate = DateTime.tryParse(
                      a.data['nextRenewalDate'] as String? ?? '',
                    );
                    final bDate = DateTime.tryParse(
                      b.data['nextRenewalDate'] as String? ?? '',
                    );
                    if (aDate == null) return 1;
                    if (bDate == null) return -1;
                    return aDate.compareTo(bDate);
                  });
                return RefreshIndicator(
                  onRefresh: () async =>
                      ref.invalidate(userSubscriptionsProvider),
                  child: ListView(
                    padding: AppSpacing.screenPaddingAll,
                    children: [
                      Text('Your subscriptions', style: theme.textTheme.headlineSmall),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Review saved billing details and keep your subscription information up to date.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final row in sorted)
                        _SubscriptionCard(
                          row: row,
                          onTap: () => _showDetails(context, ref, row),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showDetails(
    BuildContext context,
    WidgetRef ref,
    models.Row row,
  ) async {
    final data = row.data;
    final date = DateTime.tryParse(
      data['nextRenewalDate'] as String? ?? '',
    )?.toLocal();
    final dateLabel = date == null
        ? 'Not set'
        : '${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            MediaQuery.viewInsetsOf(sheetContext).bottom + AppSpacing.lg,
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  data['provider'] as String? ?? 'Subscription',
                  style: Theme.of(sheetContext).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.md),
                _DetailLine('Plan', _value(data['planName'])),
                _DetailLine(
                  'Amount',
                  data['amount'] == null
                      ? 'Not set'
                      : '${_money(data['amount'], data['currency'])} / ${_value(data['billingCycle'])}',
                ),
                _DetailLine('Currency', _value(data['currency'])),
                _DetailLine('Billing cycle', _value(data['billingCycle'])),
                _DetailLine('Next renewal', dateLabel),
                _DetailLine('Status', _value(data['status'])),
                _DetailLine('Source', _value(data['source'])),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.pop(sheetContext, 'edit'),
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => Navigator.pop(sheetContext, 'delete'),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Delete'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (!context.mounted || result == null) return;
    if (result == 'edit') {
      await _editSubscription(context, ref, row);
    } else if (result == 'delete') {
      await _deleteSubscription(context, ref, row);
    }
  }

  Future<void> _editSubscription(
    BuildContext context,
    WidgetRef ref,
    models.Row row,
  ) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _EditSubscriptionDialog(row: row),
    );
    if (saved == true) {
      ref.invalidate(userSubscriptionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subscription updated.')),
        );
      }
    }
  }

  Future<void> _deleteSubscription(
    BuildContext context,
    WidgetRef ref,
    models.Row row,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete subscription?'),
        content: Text(
          'This will permanently delete ${row.data['provider'] ?? 'this subscription'} from your WalletResQ account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(subscriptionRepositoryProvider).deleteSubscription(row.$id);
      ref.invalidate(userSubscriptionsProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Subscription deleted.')),
        );
      }
    } on AppwriteException catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(error))),
      );
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('We could not delete this subscription.')),
      );
    }
  }
}

class _SubscriptionCard extends StatelessWidget {
  const _SubscriptionCard({required this.row, required this.onTap});

  final models.Row row;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final data = row.data;
    final theme = Theme.of(context);
    final date = DateTime.tryParse(
      data['nextRenewalDate'] as String? ?? '',
    )?.toLocal();
    final dateLabel = date == null
        ? 'Renewal date not set'
        : 'Renews ${date.day.toString().padLeft(2, '0')} ${_month(date.month)} ${date.year}';
    final status = (data['status'] as String? ?? 'unknown').toLowerCase();

    return Card(
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.xs,
        ),
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.secondaryContainer,
          child: Icon(
            Icons.subscriptions_outlined,
            color: theme.colorScheme.onSecondaryContainer,
          ),
        ),
        title: Text(
          data['provider'] as String? ?? 'Subscription',
          style: theme.textTheme.titleMedium,
        ),
        subtitle: Text(
          '${data['planName'] ?? 'Plan not specified'} • $dateLabel\n$status',
        ),
        isThreeLine: true,
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              data['amount'] == null
                  ? 'Amount n/a'
                  : _money(data['amount'], data['currency']),
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _EditSubscriptionDialog extends ConsumerStatefulWidget {
  const _EditSubscriptionDialog({required this.row});

  final models.Row row;

  @override
  ConsumerState<_EditSubscriptionDialog> createState() =>
      _EditSubscriptionDialogState();
}

class _EditSubscriptionDialogState
    extends ConsumerState<_EditSubscriptionDialog> {
  late final TextEditingController _provider;
  late final TextEditingController _plan;
  late final TextEditingController _amount;
  late final TextEditingController _currency;
  late final TextEditingController _date;
  late String _cycle;
  late String _status;
  bool _saving = false;

  static const _cycles = ['weekly', 'monthly', 'quarterly', 'yearly'];
  static const _statuses = ['active', 'trial', 'cancelled', 'payment_failed', 'refunded'];

  @override
  void initState() {
    super.initState();
    final data = widget.row.data;
    _provider = TextEditingController(text: data['provider'] as String? ?? '');
    _plan = TextEditingController(text: data['planName'] as String? ?? '');
    _amount = TextEditingController(text: data['amount']?.toString() ?? '');
    _currency = TextEditingController(text: data['currency'] as String? ?? '');
    final date = DateTime.tryParse(
      data['nextRenewalDate'] as String? ?? '',
    )?.toLocal();
    _date = TextEditingController(
      text: date == null
          ? ''
          : '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}',
    );
    final cycle = (data['billingCycle'] as String? ?? 'monthly').toLowerCase();
    _cycle = _cycles.contains(cycle) ? cycle : 'monthly';
    final status = (data['status'] as String? ?? 'active').toLowerCase();
    _status = _statuses.contains(status) ? status : 'active';
  }

  @override
  void dispose() {
    _provider.dispose();
    _plan.dispose();
    _amount.dispose();
    _currency.dispose();
    _date.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final provider = _provider.text.trim();
    final amountText = _amount.text.trim();
    final amount = amountText.isEmpty ? null : double.tryParse(amountText);
    final dateText = _date.text.trim();
    final date = dateText.isEmpty ? null : DateTime.tryParse(dateText);
    if (provider.isEmpty ||
        (amountText.isNotEmpty &&
            (amount == null || !amount.isFinite || amount < 0)) ||
        (dateText.isNotEmpty &&
            (date == null || dateText != _dateOnly(date)))) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Check the provider, amount and date (YYYY-MM-DD).'),
        ),
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref.read(subscriptionRepositoryProvider).updateSubscription(
        rowId: widget.row.$id,
        provider: provider,
        planName: _plan.text.trim(),
        amount: amount,
        currency: _currency.text.trim(),
        billingCycle: _cycle,
        nextRenewalDate: date,
        status: _status,
      );
      if (mounted) Navigator.pop(context, true);
    } on AppwriteException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(_friendlyError(error))),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('We could not update this subscription.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit subscription'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _input(_provider, 'Provider *'),
            _input(_plan, 'Plan name'),
            _input(
              _amount,
              'Amount',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
            _input(_currency, 'Currency (e.g. ZAR)'),
            DropdownButtonFormField<String>(
              initialValue: _cycle,
              decoration: const InputDecoration(labelText: 'Billing cycle'),
              items: _cycles
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value),
                      ))
                  .toList(),
              onChanged: _saving ? null : (value) {
                if (value != null) setState(() => _cycle = value);
              },
            ),
            const SizedBox(height: AppSpacing.sm),
            _input(_date, 'Next renewal (YYYY-MM-DD)'),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: _statuses
                  .map((value) => DropdownMenuItem(
                        value: value,
                        child: Text(value.replaceAll('_', ' ')),
                      ))
                  .toList(),
              onChanged: _saving ? null : (value) {
                if (value != null) setState(() => _status = value);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context, false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('Save changes'),
        ),
      ],
    );
  }

  Widget _input(
    TextEditingController controller,
    String label, {
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(labelText: label),
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 116,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}

class _MessageState extends StatelessWidget {
  const _MessageState({
    required this.icon,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: AppSpacing.screenPaddingAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(message, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.md),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

String _value(Object? value) =>
    value == null || value.toString().trim().isEmpty ? 'Not set' : value.toString();

String _money(Object? amount, Object? currency) {
  final value = amount is num ? amount.toDouble() : double.tryParse('$amount');
  if (value == null) return 'Amount n/a';
  final code = (currency as String? ?? '').trim().toUpperCase();
  final symbol = switch (code) {
    'ZAR' => 'R',
    'USD' => r'$',
    'EUR' => '€',
    'GBP' => '£',
    '' => '',
    _ => '$code ',
  };
  return '$symbol${value.toStringAsFixed(2)}';
}

String _month(int month) => const [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ][month - 1];

String _dateOnly(DateTime date) =>
    '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

String _friendlyError(AppwriteException error) {
  if (error.code == 401 || error.code == 403) {
    return 'WalletResQ could not access this subscription. Check your sign-in and permissions.';
  }
  if (error.code == 404) return 'This subscription may already have been removed.';
  return 'We could not complete that change. Please try again.';
}
