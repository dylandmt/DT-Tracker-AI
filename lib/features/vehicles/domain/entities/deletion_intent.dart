/// A confirmation is tied to the signed-in account and one Firestore revision.
/// It must never be refreshed automatically when retrying a DELETE.
class DeletionIntent {
  const DeletionIntent({
    required this.owner,
    required this.operationId,
    this.exclusive = 0,
    this.shared = 0,
  });
  final String owner;
  final String operationId;
  final int exclusive;
  final int shared;
  bool get affectsGeofences => exclusive + shared > 0;
}
