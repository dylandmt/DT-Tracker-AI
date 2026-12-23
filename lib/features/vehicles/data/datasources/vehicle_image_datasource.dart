import '../../../../core/photos/photo_api.dart';
import '../../../../core/photos/vehicle_photo_cache.dart';
import '../../../../core/utils/image_compressor.dart';

abstract class VehicleImageDataSource {
  Future<String> uploadImage({
    required String userId,
    required String vehicleId,
    required String filePath,
  });

  void evictVehicle(String owner, String vehicleId);
  Future<void> deleteImage(String imageUrl);
}

class VehicleImageDataSourceImpl implements VehicleImageDataSource {
  final PhotoApi api;
  final VehiclePhotoCache cache;
  final ImageCompressor imageCompressor;
  VehicleImageDataSourceImpl({
    required this.api,
    required this.cache,
    required this.imageCompressor,
  });
  @override
  Future<String> uploadImage({
    required String userId,
    required String filePath,
    required String vehicleId,
  }) async {
    final path = await api.upload(
      imageCompressor,
      filePath,
      userId,
      vehicleId: vehicleId,
    );
    cache.invalidate([path]);
    return path;
  }

  @override
  void evictVehicle(String owner, String vehicleId) =>
      cache.evictVehicle(owner, vehicleId);

  @override
  Future<void> deleteImage(String imageUrl) async {
    await api.remove(imageUrl);
    cache.markDeleted(imageUrl);
  }
}
