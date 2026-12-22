import '../../../../core/photos/photo_api.dart';
import '../../../../core/utils/image_compressor.dart';

abstract class VehicleImageDataSource {
  Future<String> uploadImage({
    required String userId,
    required String vehicleId,
    required String filePath,
  });

  Future<void> deleteImage(String imageUrl);
}

class VehicleImageDataSourceImpl implements VehicleImageDataSource {
  final PhotoApi api;
  final ImageCompressor imageCompressor;
  VehicleImageDataSourceImpl({
    required this.api,
    required this.imageCompressor,
  });
  @override
  Future<String> uploadImage({
    required String userId,
    required String filePath,
    required String vehicleId,
  }) => api.upload(imageCompressor, filePath, userId, vehicleId: vehicleId);
  @override
  Future<void> deleteImage(String imageUrl) => api.remove(imageUrl);
}
