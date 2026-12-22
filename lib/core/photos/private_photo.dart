import 'dart:ui' as ui;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'photo_api.dart';

/// Never use a Firebase URL as a network destination or a disk cache key.
class PrivatePhotoProvider extends ImageProvider<PrivatePhotoProvider> {
  final String source;
  final User? _viewer;
  PrivatePhotoProvider(this.source)
    : _viewer = FirebaseAuth.instance.currentUser;

  @override
  Future<PrivatePhotoProvider> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    PrivatePhotoProvider key,
    ImageDecoderCallback decode,
  ) {
    final stream = MultiFrameImageStreamCompleter(
      codec: _load(decode),
      scale: 1,
    );
    stream.addOnLastListenerRemovedCallback(() {
      PaintingBinding.instance.imageCache.evict(key);
    });
    return stream;
  }

  Future<ui.Codec> _load(ImageDecoderCallback decode) async {
    final auth = FirebaseAuth.instance;
    if (_viewer == null || auth.currentUser?.uid != _viewer.uid) {
      throw StateError('Session changed');
    }
    final bytes = await PhotoApi(auth).read(source);
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is PrivatePhotoProvider &&
      other.source == source &&
      other._viewer == _viewer;
  @override
  int get hashCode => Object.hash(source, _viewer);
}

class PrivatePhoto extends StatelessWidget {
  const PrivatePhoto({
    super.key,
    required this.imageUrl,
    required this.fit,
    this.placeholder,
    required this.errorWidget,
  });
  final String imageUrl;
  final BoxFit fit;
  final Widget Function(BuildContext, String)? placeholder;
  final Widget Function(BuildContext, String, Object) errorWidget;

  @override
  Widget build(BuildContext context) => Image(
    image: PrivatePhotoProvider(imageUrl),
    fit: fit,
    frameBuilder: (context, child, frame, sync) => frame == null
        ? placeholder?.call(context, imageUrl) ?? const SizedBox.shrink()
        : child,
    errorBuilder: (context, error, stack) =>
        errorWidget(context, imageUrl, error),
  );
}
