import '../../../../core/photos/photo_api.dart';
import '../../../../core/utils/image_compressor.dart';

abstract class ProfileImageDataSource {
  Future<String> uploadImage({
    required String userId,
    required String filePath,
  });

  Future<void> deleteImage(String imageUrl);
}

class ProfileImageDataSourceImpl implements ProfileImageDataSource {
  final PhotoApi api;
  final ImageCompressor imageCompressor;
  ProfileImageDataSourceImpl({
    required this.api,
    required this.imageCompressor,
  });
  @override
  Future<String> uploadImage({
    required String userId,
    required String filePath,
  }) => api.upload(imageCompressor, filePath, userId);
  @override
  Future<void> deleteImage(String imageUrl) => api.remove(imageUrl);
}
