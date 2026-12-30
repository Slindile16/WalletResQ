import 'package:flutter_test/flutter_test.dart';
import 'package:walletresq/features/email_intelligence/domain/subscription_email_parser.dart';

void main() {
  const parser = SubscriptionEmailParser();

  test('extracts provider, ZAR amount, monthly cadence and date', () {
    final result = parser.parse(
      sender: 'billing@spotify.com',
      subject: 'Spotify Premium renewal',
      body: 'Your subscription renews monthly on 15 January 2027. Total: R 69.99.',
    );
    expect(result.provider, 'Spotify');
    expect(result.amount, 69.99);
    expect(result.currency, 'ZAR');
    expect(result.billingCycle, BillingCycle.monthly);
    expect(result.nextRenewalDate, DateTime.utc(2027, 1, 15));
    expect(result.eventType, EmailEventType.renewal);
    expect(result.requiresReview, isFalse);
  });

  test('detects failed payment, refund, cancellation and trial events', () {
    expect(
      parser
          .parse(subject: 'Payment failed', body: 'Could not process payment')
          .eventType,
      EmailEventType.paymentFailed,
    );
    expect(
      parser.parse(subject: 'Your refund has been issued', body: '').eventType,
      EmailEventType.refund,
    );
    expect(
      parser.parse(subject: 'Cancellation confirmed', body: '').eventType,
      EmailEventType.cancellation,
    );
    expect(
      parser.parse(subject: 'Your free trial starts today', body: '').eventType,
      EmailEventType.trialStarted,
    );
  });

  test('marks incomplete messages for manual review', () {
    final result = parser.parse(subject: 'Payment receipt', body: 'Thank you.');
    expect(result.requiresReview, isTrue);
    expect(result.confidence, lessThan(0.70));
  });

  test('rejects impossible dates', () {
    final result = parser.parse(
      subject: 'Renewal',
      body: 'Next renewal 31/02/2027',
    );
    expect(result.nextRenewalDate, isNull);
  });

  test('recognises plan and price change events', () {
    expect(
      parser.parse(subject: 'Your plan has changed', body: '').eventType,
      EmailEventType.planChanged,
    );
    expect(
      parser.parse(subject: 'Price increase notice', body: '').eventType,
      EmailEventType.priceChanged,
    );
  });
}
