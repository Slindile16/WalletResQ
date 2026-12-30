import 'package:appwrite/appwrite.dart';
import 'package:appwrite/models.dart' as models;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/appwrite_config.dart';
import '../../../core/config/appwrite_providers.dart';

final subscriptionRepositoryProvider = Provider<SubscriptionRepository>((ref) {
  return SubscriptionRepository(
    tablesDb: ref.watch(appwriteTablesDbProvider),
    account: ref.watch(appwriteAccountProvider),
  );
});

final userSubscriptionsProvider = FutureProvider<List<models.Row>>((ref) {
  return ref.watch(subscriptionRepositoryProvider).listSubscriptions();
});

class SubscriptionRepository {
  SubscriptionRepository({required this.tablesDb, required this.account});

  final TablesDB tablesDb;
  final Account account;

  Future<List<models.Row>> listSubscriptions() async {
    final user = await account.get();
    final response = await tablesDb.listRows(
      databaseId: AppwriteConfig.databaseId,
      tableId: AppwriteConfig.subscriptionsTableId,
      queries: [
        Query.equal('userId', [user.$id]),
        Query.limit(100),
      ],
    );
    return response.rows;
  }

  Future<models.Row> updateSubscription({
    required String rowId,
    required String provider,
    required String planName,
    required double? amount,
    required String currency,
    required String billingCycle,
    required DateTime? nextRenewalDate,
    required String status,
  }) async {
    // Appwrite row-level permissions ensure only the owning user can update.
    await account.get();
    return tablesDb.updateRow(
      databaseId: AppwriteConfig.databaseId,
      tableId: AppwriteConfig.subscriptionsTableId,
      rowId: rowId,
      data: {
        'provider': provider.trim(),
        'planName': planName.trim().isEmpty ? null : planName.trim(),
        'amount': amount,
        'currency': currency.trim().isEmpty ? null : currency.trim(),
        'billingCycle': billingCycle,
        'nextRenewalDate': nextRenewalDate?.toUtc().toIso8601String(),
        'status': status,
      },
    );
  }

  Future<void> deleteSubscription(String rowId) async {
    // Appwrite row-level permissions ensure only the owning user can delete.
    await account.get();
    await tablesDb.deleteRow(
      databaseId: AppwriteConfig.databaseId,
      tableId: AppwriteConfig.subscriptionsTableId,
      rowId: rowId,
    );
  }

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
    final user = await account.get();
    final userId = user.$id;

    return tablesDb.createRow(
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
