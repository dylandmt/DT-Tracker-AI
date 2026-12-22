import '../photos/private_photo.dart';

/// Evicts active image providers from memory so a manual refresh fetches them again.
Future<void> refreshCachedImages(Iterable<String?> imageUrls) async {
  await Future.wait(
    imageUrls.whereType<String>().map(
      (path) => PrivatePhotoProvider(path).evict(),
    ),
  );
}
