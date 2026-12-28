import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;

import '../../../core/config/appwrite_config.dart';

class SubscriptionRepository {
  SubscriptionRepository({
    required TablesDB tablesDb,
    required Account account,
  }) : _tablesDb = tablesDb,
       _account = account;

  final TablesDB _tablesDb;
  final Account _account;

  Future<models.Row> saveSubscription({
    required String provider,
    required String planName,
    required double? amount,
    required String currency,
    required String billingCycle,
    required DateTime? nextRenewalDate,
    required String eventType,
    required String status,
  }) async {
    final user = await _account.get();
    final userId = user.$id;

    return _tablesDb.createRow(
      databaseId: AppwriteConfig.databaseId,
      tableId: AppwriteConfig.subscriptionsTableId,
      rowId: ID.unique(),
      data: {
        'userId': userId,
        'provider': provider.trim(),
        'planName': planName.trim().isEmpty ? null : planName.trim(),
        'amount': amount,
        'currency': currency.trim().isEmpty ? null : currency.trim(),
        'billingCycle': billingCycle,
        'nextRenewalDate': nextRenewalDate?.toUtc().toIso8601String(),
        'eventType': eventType,
        'status': status,
        'source': 'manual_email_import',
      },
      permissions: [
        Permission.read(Role.user(userId)),
        Permission.update(Role.user(userId)),
        Permission.delete(Role.user(userId)),
      ],
    );
  }
}
