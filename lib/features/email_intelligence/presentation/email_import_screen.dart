import 'package:appwrite/appwrite.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../data/subscription_repository.dart';
import '../domain/subscription_email_parser.dart';

class EmailImportScreen extends ConsumerStatefulWidget {
  const EmailImportScreen({super.key});

  @override
  ConsumerState<EmailImportScreen> createState() => _EmailImportScreenState();
}

class _EmailImportScreenState extends ConsumerState<EmailImportScreen> {
  final _senderController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  final _providerController = TextEditingController();
  final _planController = TextEditingController();
  final _amountController = TextEditingController();
  final _currencyController = TextEditingController();
  final _cycleController = TextEditingController();
  final _dateController = TextEditingController();
  final _eventController = TextEditingController();
  final _statusController = TextEditingController();

  final _parser = const SubscriptionEmailParser();
  ParsedEmailIntelligence? _result;
  bool _isSaving = false;
  bool _hasSaved = false;

  @override
  void dispose() {
    _senderController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    _providerController.dispose();
    _planController.dispose();
    _amountController.dispose();
    _currencyController.dispose();
    _cycleController.dispose();
    _dateController.dispose();
    _eventController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _analyseEmail() {
    if (_subjectController.text.trim().isEmpty &&
        _bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Paste an email subject or message first.'),
        ),
      );
      return;
    }

    final parsed = _parser.parse(
      sender: _senderController.text.trim().isEmpty
          ? null
          : _senderController.text.trim(),
      subject: _subjectController.text,
      body: _bodyController.text,
    );

    setState(() {
      _result = parsed;
      _hasSaved = false;
      _providerController.text = parsed.provider ?? '';
      _planController.text = parsed.planName ?? '';
      _amountController.text = parsed.amount?.toStringAsFixed(2) ?? '';
      _currencyController.text = parsed.currency ?? '';
      _cycleController.text = parsed.billingCycle == BillingCycle.unknown
          ? ''
          : parsed.billingCycle.name;
      _dateController.text = parsed.nextRenewalDate == null
          ? ''
          : _dateOnly(parsed.nextRenewalDate!);
      _eventController.text = parsed.eventType.name;
      _statusController.text = _defaultStatus(parsed.eventType);
    });
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  String _defaultStatus(EmailEventType event) => switch (event) {
    EmailEventType.paymentFailed => 'payment_failed',
    EmailEventType.refund => 'refunded',
    EmailEventType.cancellation => 'cancelled',
    _ => 'active',
  };

  Future<void> _confirmAndSave() async {
    if (_isSaving) return;

    final provider = _providerController.text.trim();
    final cycle = _cycleController.text.trim().toLowerCase();
    final event = _eventController.text.trim();
    final status = _statusController.text.trim();
    final amountText = _amountController.text.trim();
    final dateText = _dateController.text.trim();
    final amount = amountText.isEmpty ? null : double.tryParse(amountText);
    final date = dateText.isEmpty ? null : DateTime.tryParse(dateText);

    const cycles = {'weekly', 'monthly', 'quarterly', 'yearly'};
    if (provider.isEmpty ||
        !cycles.contains(cycle) ||
        event.isEmpty ||
        status.isEmpty ||
        (amountText.isNotEmpty &&
            (amount == null || !amount.isFinite || amount < 0)) ||
        (dateText.isNotEmpty && date == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please check the provider, billing cycle, amount and renewal date.',
          ),
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(subscriptionRepositoryProvider)
          .saveSubscription(
            provider: provider,
            planName: _planController.text,
            amount: amount,
            currency: _currencyController.text,
            billingCycle: cycle,
            nextRenewalDate: date,
            eventType: event,
            status: status,
          );
      ref.invalidate(userSubscriptionsProvider);
      if (!mounted) return;
      setState(() {
        _isSaving = false;
        _hasSaved = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Subscription saved securely.')),
      );
    } on AppwriteException catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            error.code == 401 || error.code == 403
                ? 'WalletResQ could not access this subscription. Please sign in again or check table permissions.'
                : 'We could not save this subscription. Please try again.',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'We could not save this subscription. Please try again.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final result = _result;

    return Scaffold(
      appBar: AppBar(title: const Text('Import an email')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: ListView(
              padding: AppSpacing.screenPaddingAll,
              children: [
                Text(
                  'Paste a subscription email',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  'WalletResQ extracts subscription details on your device. Review and correct every field before saving.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                TextField(
                  controller: _senderController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Sender email (optional)',
                    hintText: 'billing@example.com',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _subjectController,
                  decoration: const InputDecoration(labelText: 'Email subject'),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: _bodyController,
                  minLines: 7,
                  maxLines: 12,
                  decoration: const InputDecoration(
                    alignLabelWithHint: true,
                    labelText: 'Email message',
                    hintText: 'Paste the email text here...',
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: _analyseEmail,
                  icon: const Icon(Icons.manage_search_rounded),
                  label: const Text('Analyse email'),
                ),
                if (result != null) ...[
                  const SizedBox(height: AppSpacing.xl),
                  Text('Review & confirm', style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    result.requiresReview
                        ? 'Some details were uncertain. Correct the fields below before saving.'
                        : 'Check that every detail is correct. Nothing is saved until you confirm.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        children: [
                          _field(_providerController, 'Provider *'),
                          _field(_planController, 'Plan name'),
                          _field(
                            _amountController,
                            'Amount',
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                          ),
                          _field(_currencyController, 'Currency (e.g. ZAR)'),
                          _field(
                            _cycleController,
                            'Billing cycle * (weekly/monthly/quarterly/yearly)',
                          ),
                          _field(
                            _dateController,
                            'Next renewal date (YYYY-MM-DD)',
                          ),
                          _field(_eventController, 'Email event *'),
                          _field(_statusController, 'Subscription status *'),
                          const SizedBox(height: AppSpacing.sm),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: Text(
                              'Source: Manual email import',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton.icon(
                    onPressed: _isSaving || _hasSaved ? null : _confirmAndSave,
                    icon: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.check_circle_outline),
                    label: Text(
                      _hasSaved ? 'Saved' : 'Confirm & save subscription',
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  OutlinedButton.icon(
                    onPressed: _isSaving
                        ? null
                        : () => setState(() {
                            _result = null;
                            _hasSaved = false;
                          }),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit email and analyse again'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Only the extracted subscription details are stored. The pasted email body is not uploaded.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _field(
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
