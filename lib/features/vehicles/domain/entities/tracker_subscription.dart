import 'vehicle.dart';

enum SubscriptionStatus {
  active,
  expiring,
  pending,
  grace,
  suspended,
  blocked,
  expired,
  unknown,
}

class TrackerSubscription {
  const TrackerSubscription._(
    this.plan,
    this.status,
    this.start,
    this.end,
    this.graceEnd,
    this.asOf,
  );

  final VehiclePlan plan;
  final SubscriptionStatus status;
  final DateTime? start;
  final DateTime? end;
  final DateTime? graceEnd;
  final DateTime? asOf;

  static TrackerSubscription? fromResponse(
    Map<String, dynamic> response,
    String trackerId,
  ) {
    final data = response['subscription'];
    if (data is! Map || data['trackerId'] != trackerId) return null;
    final tier = data['tier'];
    final plan = tier is String ? VehiclePlan.fromStorage(tier) : null;
    if (plan == null) return null;
    final status = SubscriptionStatus.values
        .where((s) => s.name == data['status'])
        .firstOrNull;
    if (status == null || status == SubscriptionStatus.unknown) {
      return TrackerSubscription._(
        plan,
        SubscriptionStatus.unknown,
        null,
        null,
        null,
        null,
      );
    }
    DateTime? instant(String key) {
      final ms = data[key];
      if (ms is! int || ms < 0 || ms >= 253402300800000) return null;
      return DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);
    }

    final start = instant('startsAt');
    final end = instant('endsAt');
    final grace = instant('graceEndsAt');
    final now = instant('asOf');
    if (start == null ||
        end == null ||
        now == null ||
        grace == null ||
        !end.isAfter(start) ||
        grace.isBefore(end)) {
      return null;
    }
    return TrackerSubscription._(plan, status, start, end, grace, now);
  }

  Duration? get remaining => switch (status) {
    SubscriptionStatus.active ||
    SubscriptionStatus.expiring => end!.difference(asOf!),
    SubscriptionStatus.grace => graceEnd!.difference(asOf!),
    _ => null,
  };
}
