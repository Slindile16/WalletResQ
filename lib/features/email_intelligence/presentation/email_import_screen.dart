import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../domain/subscription_email_parser.dart';

class EmailImportScreen extends StatefulWidget {
  const EmailImportScreen({super.key});

  @override
  State<EmailImportScreen> createState() => _EmailImportScreenState();
}

class _EmailImportScreenState extends State<EmailImportScreen> {
  final _senderController = TextEditingController();
  final _subjectController = TextEditingController();
  final _bodyController = TextEditingController();
  final _parser = const SubscriptionEmailParser();
  ParsedEmailIntelligence? _result;

  @override
  void dispose() {
    _senderController.dispose();
    _subjectController.dispose();
    _bodyController.dispose();
    super.dispose();
  }

  void _analyseEmail() {
    if (_subjectController.text.trim().isEmpty &&
        _bodyController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Paste an email subject or message first.')),
      );
      return;
    }
    setState(() {
      _result = _parser.parse(
        sender: _senderController.text.trim().isEmpty
            ? null
            : _senderController.text.trim(),
        subject: _subjectController.text,
        body: _bodyController.text,
      );
    });
  }

  String _eventLabel(EmailEventType event) => switch (event) {
    EmailEventType.subscriptionStarted => 'Subscription started',
    EmailEventType.trialStarted => 'Free trial started',
    EmailEventType.renewal => 'Renewal',
    EmailEventType.paymentFailed => 'Payment failed',
    EmailEventType.refund => 'Refund',
    EmailEventType.cancellation => 'Cancellation',
    EmailEventType.planChanged => 'Plan changed',
    EmailEventType.priceChanged => 'Price changed',
    EmailEventType.unknown => 'Not identified',
  };

  String _cycleLabel(BillingCycle cycle) => switch (cycle) {
    BillingCycle.weekly => 'Weekly',
    BillingCycle.monthly => 'Monthly',
    BillingCycle.quarterly => 'Quarterly',
    BillingCycle.yearly => 'Yearly',
    BillingCycle.unknown => 'Not identified',
  };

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
                  'WalletResQ will look for the provider, price, billing cycle, renewal date and email event. You stay in control of what happens next.',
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
                  decoration: const InputDecoration(
                    labelText: 'Email subject',
                    hintText: 'Your subscription is renewing',
                  ),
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
                  Text('Extraction preview', style: theme.textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'Check these details carefully. The parser can make mistakes.',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detail(context, 'Provider', result.provider ?? 'Not identified'),
                          _detail(context, 'Email subject', result.planName ?? 'Not identified'),
                          _detail(
                            context,
                            'Amount',
                            result.amount == null
                                ? 'Not identified'
                                : '${result.currency ?? ''} ${result.amount!.toStringAsFixed(2)}',
                          ),
                          _detail(context, 'Billing cycle', _cycleLabel(result.billingCycle)),
                          _detail(
                            context,
                            'Next renewal',
                            result.nextRenewalDate == null
                                ? 'Not identified'
                                : MaterialLocalizations.of(context).formatMediumDate(result.nextRenewalDate!),
                          ),
                          _detail(context, 'Email event', _eventLabel(result.eventType)),
                          _detail(context, 'Confidence', '${(result.confidence * 100).round()}%'),
                          const SizedBox(height: AppSpacing.sm),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.sm),
                            decoration: BoxDecoration(
                              color: result.requiresReview
                                  ? theme.colorScheme.errorContainer
                                  : theme.colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              result.requiresReview
                                  ? 'Manual review required: some details are missing or uncertain.'
                                  : 'Extraction looks reasonably complete. Please verify every detail.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: result.requiresReview
                                    ? theme.colorScheme.onErrorContainer
                                    : theme.colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  OutlinedButton.icon(
                    onPressed: () => setState(() => _result = null),
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Edit email and analyse again'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'Nothing has been saved. Subscription review and secure saving will be added in the next step.',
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

  Widget _detail(BuildContext context, String label, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
