import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_application_2/core/data/offline_sync_repository.dart';
import 'package:flutter_application_2/core/data/synced_remote_table.dart';
import 'package:flutter_application_2/core/db/synced_local_table.dart';
import 'package:flutter_application_2/core/providers/core_providers.dart';
import 'package:flutter_application_2/core/providers/synced_list_notifier.dart';
import 'package:flutter_application_2/core/services/notification_service.dart';
import 'package:flutter_application_2/features/subscriptions/domain/subscription.dart';

final subscriptionsRepositoryProvider =
    Provider<OfflineSyncRepository<Subscription>>((ref) {
  return OfflineSyncRepository<Subscription>(
    local: SyncedLocalTable<Subscription>(
      database: ref.watch(appDatabaseProvider),
      tableName: 'subscriptions',
      toMap: (s) => s.toMap(),
      fromMap: Subscription.fromMap,
      orderBy: 'next_payment_date ASC',
    ),
    remote: SyncedRemoteTable<Subscription>(
      client: ref.watch(supabaseClientProvider),
      tableName: 'subscriptions',
      toRemoteMap: (s, userId) => s.toRemoteMap(userId),
      fromRemoteMap: Subscription.fromRemoteMap,
    ),
  );
});

class SubscriptionsNotifier extends SyncedListNotifier<Subscription> {
  @override
  OfflineSyncRepository<Subscription> get repository =>
      ref.read(subscriptionsRepositoryProvider);

  @override
  Future<void> onChanged(List<Subscription> items) async {
    // Reschedule renewal reminders for active subscriptions.
    for (final s in items) {
      final id = NotificationService.idFrom('sub_${s.id}');
      if (!s.isActive) {
        await NotificationService.instance.cancel(id);
        continue;
      }
      await NotificationService.instance.schedule(
        id: id,
        title: '${s.name} renews soon',
        body: '${s.cycle.label} subscription payment is due.',
        when: DateTime(s.nextPaymentDate.year, s.nextPaymentDate.month,
            s.nextPaymentDate.day, 9),
      );
    }
  }
}

final subscriptionsNotifierProvider =
    AsyncNotifierProvider<SubscriptionsNotifier, List<Subscription>>(
  SubscriptionsNotifier.new,
);

final subscriptionsListProvider = Provider<List<Subscription>>((ref) {
  return ref.watch(subscriptionsNotifierProvider).valueOrNull ?? const [];
});

/// Total normalised monthly cost of active subscriptions.
final monthlySubscriptionCostProvider = Provider<double>((ref) {
  return ref
      .watch(subscriptionsListProvider)
      .where((s) => s.isActive)
      .fold(0.0, (sum, s) => sum + s.monthlyCost);
});

final annualSubscriptionCostProvider = Provider<double>((ref) {
  return ref
      .watch(subscriptionsListProvider)
      .where((s) => s.isActive)
      .fold(0.0, (sum, s) => sum + s.annualCost);
});

/// Active subscriptions renewing within the next 14 days (soonest first).
final upcomingSubscriptionsProvider = Provider<List<Subscription>>((ref) {
  final now = DateTime.now();
  final horizon = now.add(const Duration(days: 14));
  final list = ref
      .watch(subscriptionsListProvider)
      .where((s) => s.isActive && s.nextPaymentDate.isBefore(horizon))
      .toList()
    ..sort((a, b) => a.nextPaymentDate.compareTo(b.nextPaymentDate));
  return list;
});
