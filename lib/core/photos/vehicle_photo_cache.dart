import 'dart:async';
import 'dart:ui' as ui;

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'photo_api.dart';

/// Flutter's bounded ImageCache owns the pixels and coalesces pending reads.
/// Keep only the provider identities here, never files or download URLs.
class VehiclePhotoCache extends ChangeNotifier {
  VehiclePhotoCache(this._api) {
    _viewer = _identity(_api.auth.currentUser);
    _subscription = _api.auth.authStateChanges().listen(_onAuthChanged);
  }

  final PhotoApi _api;
  final _providers = <String, _VehicleImage>{};
  final _deleted = <String>{};
  late final StreamSubscription<User?> _subscription;
  (String?, String)? _viewer;

  static (String?, String)? _identity(User? user) =>
      user == null ? null : (user.tenantId, user.uid);

  void _onAuthChanged(User? user) {
    final next = _identity(user);
    if (_viewer == next) return;
    _viewer = next;
    _clear();
    notifyListeners();
  }

  ImageProvider? providerFor(String source) {
    if (_viewer == null || _viewer != _identity(_api.auth.currentUser)) {
      return null;
    }
    final path = photoPath(source);
    if (_deleted.contains(path)) return null;
    return _providers.putIfAbsent(path, () => _VehicleImage(this, path));
  }

  // Firestore can still reference a just-deleted image until its next snapshot.
  void evictVehicle(String owner, String vehicleId) {
    if (_viewer?.$2 != owner || _viewer != _identity(_api.auth.currentUser)) {
      return;
    }
    final prefix = 'users/$owner/vehicles/$vehicleId/';
    final paths = _providers.keys
        .where((path) => path.startsWith(prefix))
        .toList();
    for (final path in paths) {
      _deleted.add(path);
      PaintingBinding.instance.imageCache.evict(_providers.remove(path)!);
    }
    if (paths.isNotEmpty) notifyListeners();
  }

  void markDeleted(String source) {
    final path = photoPath(source);
    _deleted.add(path);
    final provider = _providers.remove(path);
    if (provider != null) PaintingBinding.instance.imageCache.evict(provider);
    notifyListeners();
  }

  void invalidate(Iterable<String> sources) {
    var changed = false;
    for (final source in sources) {
      try {
        final path = photoPath(source);
        if (_deleted.remove(path)) changed = true;
        final provider = _providers.remove(path);
        if (provider == null) continue;
        PaintingBinding.instance.imageCache.evict(provider);
        changed = true;
      } on FormatException {
        // A malformed legacy reference must not prevent refreshing the list.
      }
    }
    if (changed) notifyListeners();
  }

  void _clear() {
    for (final provider in _providers.values) {
      PaintingBinding.instance.imageCache.evict(provider);
    }
    _providers.clear();
    _deleted.clear();
  }

  @override
  void dispose() {
    _subscription.cancel();
    _clear();
    super.dispose();
  }
}

/// A new instance after invalidation gives mounted Image widgets a new key.
class _VehicleImage extends ImageProvider<_VehicleImage> {
  const _VehicleImage(this.cache, this.path);
  final VehiclePhotoCache cache;
  final String path;

  @override
  Future<_VehicleImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    _VehicleImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(codec: _load(decode), scale: 1);

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    void checkCurrent() {
      if (cache._providers[path] != this ||
          cache._viewer !=
              VehiclePhotoCache._identity(cache._api.auth.currentUser)) {
        throw StateError('Photo is no longer current');
      }
    }

    checkCurrent();
    final bytes = await cache._api.read(path);
    checkCurrent();
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }
}
