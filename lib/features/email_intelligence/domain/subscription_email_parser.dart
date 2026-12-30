enum EmailEventType {
  subscriptionStarted,
  trialStarted,
  renewal,
  paymentFailed,
  refund,
  cancellation,
  planChanged,
  priceChanged,
  unknown,
}

enum BillingCycle { weekly, monthly, quarterly, yearly, unknown }

class ParsedEmailIntelligence {
  const ParsedEmailIntelligence({
    required this.eventType,
    required this.billingCycle,
    required this.confidence,
    required this.requiresReview,
    this.provider,
    this.planName,
    this.amount,
    this.currency,
    this.nextRenewalDate,
  });
  final EmailEventType eventType;
  final BillingCycle billingCycle;
  final double confidence;
  final bool requiresReview;
  final String? provider, planName, currency;
  final double? amount;
  final DateTime? nextRenewalDate;
}

class SubscriptionEmailParser {
  const SubscriptionEmailParser();

  ParsedEmailIntelligence parse({
    required String subject,
    required String body,
    String? sender,
  }) {
    final text = '$subject\n$body';
    final lower = text.toLowerCase();
    final provider = _provider(sender) ?? _knownProvider(text);
    final money = RegExp(
      r'(?:(R|ZAR|USD|EUR|GBP|[$€£])\s*)(\d[\d,]*(?:\.\d{1,2})?)|(\d[\d,]*(?:\.\d{1,2})?)\s*(ZAR|USD|EUR|GBP)',
      caseSensitive: false,
    ).firstMatch(text);
    final rawAmount = money?.group(2) ?? money?.group(3);
    final amount = rawAmount == null
        ? null
        : double.tryParse(rawAmount.replaceAll(',', ''));
    final rawCurrency = money?.group(1) ?? money?.group(4);
    final currency = switch (rawCurrency?.toUpperCase()) {
      'R' || 'ZAR' => 'ZAR',
      r'$' || 'USD' => 'USD',
      '€' || 'EUR' => 'EUR',
      '£' || 'GBP' => 'GBP',
      _ => null,
    };
    final cycle = _cycle(lower);
    final date = _date(text);
    final event = _event(lower);
    var confidence =
        (provider == null ? 0.0 : 0.30) +
        (amount == null || currency == null ? 0.0 : 0.25) +
        (cycle == BillingCycle.unknown ? 0.0 : 0.15) +
        (date == null ? 0.0 : 0.15) +
        (event == EmailEventType.unknown ? 0.0 : 0.15);
    if (confidence > 1) confidence = 1;
    final label = subject.trim().isEmpty
        ? null
        : subject.trim().substring(
            0,
            subject.trim().length > 80 ? 80 : subject.trim().length,
          );
    return ParsedEmailIntelligence(
      provider: provider,
      planName: label,
      amount: amount,
      currency: currency,
      billingCycle: cycle,
      nextRenewalDate: date,
      eventType: event,
      confidence: confidence,
      requiresReview: confidence < 0.70 || provider == null || amount == null,
    );
  }

  String? _provider(String? sender) {
    if (sender == null) return null;
    final domain = RegExp(
      r'@([a-z0-9.-]+)',
      caseSensitive: false,
    ).firstMatch(sender)?.group(1)?.toLowerCase();
    if (domain == null) return null;
    const providers = {
      'netflix.com': 'Netflix',
      'spotify.com': 'Spotify',
      'apple.com': 'Apple',
      'google.com': 'Google',
      'youtube.com': 'YouTube',
      'amazon.com': 'Amazon',
      'adobe.com': 'Adobe',
      'microsoft.com': 'Microsoft',
      'openai.com': 'OpenAI',
      'disneyplus.com': 'Disney+',
    };
    for (final item in providers.entries) {
      if (domain == item.key || domain.endsWith('.${item.key}')) {
        return item.value;
      }
    }
    return null;
  }

  String? _knownProvider(String text) {
    for (final name in [
      'Netflix',
      'Spotify',
      'Apple',
      'Google',
      'YouTube',
      'Amazon',
      'Adobe',
      'Microsoft',
      'OpenAI',
      'Disney+',
    ]) {
      if (text.toLowerCase().contains(name.toLowerCase())) return name;
    }
    return null;
  }

  BillingCycle _cycle(String text) {
    if (RegExp(r'weekly|every week|per week').hasMatch(text)) {
      return BillingCycle.weekly;
    }
    if (RegExp(r'quarterly|every 3 months|every three months').hasMatch(text)) {
      return BillingCycle.quarterly;
    }
    if (RegExp(r'annual|annually|yearly|per year|every year').hasMatch(text)) {
      return BillingCycle.yearly;
    }
    if (RegExp(r'monthly|per month|each month|every month').hasMatch(text)) {
      return BillingCycle.monthly;
    }
    return BillingCycle.unknown;
  }

  EmailEventType _event(String text) {
    if (RegExp(r'payment failed|could not process|payment unsuccessful')
        .hasMatch(text)) {
      return EmailEventType.paymentFailed;
    }
    if (RegExp(r'refunded|refund issued|your refund').hasMatch(text)) {
      return EmailEventType.refund;
    }
    if (RegExp(r'cancelled|canceled|cancellation confirmed').hasMatch(text)) {
      return EmailEventType.cancellation;
    }
    if (RegExp(r'price increase|price has changed|new price').hasMatch(text)) {
      return EmailEventType.priceChanged;
    }
    if (RegExp(r'upgraded|downgraded|plan has changed|new plan')
        .hasMatch(text)) {
      return EmailEventType.planChanged;
    }
    if (RegExp(r'free trial|trial starts|trial confirmation').hasMatch(text)) {
      return EmailEventType.trialStarted;
    }
    if (RegExp(r'renewal|renews|will renew|next billing').hasMatch(text)) {
      return EmailEventType.renewal;
    }
    if (RegExp(r'thanks for subscribing|subscription confirmed|welcome to')
        .hasMatch(text)) {
      return EmailEventType.subscriptionStarted;
    }
    return EmailEventType.unknown;
  }

  DateTime? _date(String text) {
    final iso = RegExp(r'\b(20\d{2})-(\d{1,2})-(\d{1,2})\b').firstMatch(text);
    if (iso != null) {
      return _valid(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }
    final numeric = RegExp(r'\b(\d{1,2})/(\d{1,2})/(20\d{2})\b')
        .firstMatch(text);
    if (numeric != null) {
      return _valid(
        int.parse(numeric.group(3)!),
        int.parse(numeric.group(2)!),
        int.parse(numeric.group(1)!),
      );
    }
    const months = {
      'jan': 1,
      'january': 1,
      'feb': 2,
      'february': 2,
      'mar': 3,
      'march': 3,
      'apr': 4,
      'april': 4,
      'may': 5,
      'jun': 6,
      'june': 6,
      'jul': 7,
      'july': 7,
      'aug': 8,
      'august': 8,
      'sep': 9,
      'sept': 9,
      'september': 9,
      'oct': 10,
      'october': 10,
      'nov': 11,
      'november': 11,
      'dec': 12,
      'december': 12,
    };
    final named = RegExp(
      r'\b(\d{1,2})\s+(Jan(?:uary)?|Feb(?:ruary)?|Mar(?:ch)?|Apr(?:il)?|May|Jun(?:e)?|Jul(?:y)?|Aug(?:ust)?|Sep(?:t|tember)?|Oct(?:ober)?|Nov(?:ember)?|Dec(?:ember)?)\s+(20\d{2})\b',
      caseSensitive: false,
    ).firstMatch(text);
    if (named != null) {
      final month = months[named.group(2)!.toLowerCase()];
      if (month != null) {
        return _valid(
          int.parse(named.group(3)!),
          month,
          int.parse(named.group(1)!),
        );
      }
    }
    return null;
  }

  DateTime? _valid(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final value = DateTime(year, month, day);
    if (value.year != year || value.month != month || value.day != day) {
      return null;
    }
    return DateTime.utc(year, month, day);
  }
}
