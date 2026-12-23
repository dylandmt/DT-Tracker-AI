/// A confirmation is tied to the signed-in account and one Firestore revision.
/// It must never be refreshed automatically when retrying a DELETE.
class DeletionIntent {
  const DeletionIntent({required this.owner, required this.operationId});
  final String owner;
  final String operationId;
}
