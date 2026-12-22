import 'dart:io' show Platform;

import 'package:dt_tracker_ai/core/photos/private_photo.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/design/dt_design_tokens.dart';
import '../../../../core/permissions/permission_handler.dart';
import '../../../../core/permissions/permission_status.dart';
import '../../../../core/utils/extensions.dart';
import '../../../../injection_container.dart';
import '../../domain/entities/vehicle.dart';

/// Widget for picking and displaying vehicle images
class VehicleImagePicker extends StatefulWidget {
  final VehicleEntity? vehicle;
  final List<String> imageUrls;
  final bool isUploading;
  final int? uploadingIndex;
  final ValueChanged<String>? onImageAdded;
  final ValueChanged<String>? onImageRemoved;
  final bool enabled;

  const VehicleImagePicker({
    super.key,
    this.vehicle,
    this.imageUrls = const [],
    this.isUploading = false,
    this.uploadingIndex,
    this.onImageAdded,
    this.onImageRemoved,
    this.enabled = true,
  });

  @override
  State<VehicleImagePicker> createState() => _VehicleImagePickerState();
}

class _VehicleImagePickerState extends State<VehicleImagePicker> {
  final ImagePicker _picker = ImagePicker();
  final AppPermissionHandler _permissionHandler = sl<AppPermissionHandler>();

  int get _currentCount => widget.imageUrls.length;
  int get _remainingSlots => VehicleEntity.maxImages - _currentCount;
  bool get _canAddMore => _remainingSlots > 0 && widget.enabled;
  bool get _showAddSlot => widget.vehicle != null;

  Future<void> _pickImage(ImageSource source) async {
    if (!_canAddMore) return;

    // Permission strategy
    // - Camera: always request camera permission
    // - Gallery: iOS -> photos permission; Android -> attempt directly and handle errors
    if (source == ImageSource.camera) {
      final hasPermission = await _permissionHandler.ensurePermission(
        AppPermission.camera,
      );
      if (!hasPermission) {
        if (mounted) {
          final requiresSettings = await _permissionHandler.requiresSettings(
            AppPermission.camera,
          );
          if (!mounted) return;
          if (requiresSettings) {
            _showSettingsDialog(AppPermission.camera);
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.cameraPermissionDenied)),
            );
          }
        }
        return;
      }
    } else {
      // Gallery
      if (Platform.isIOS) {
        final hasPermission = await _permissionHandler.ensurePermission(
          AppPermission.photos,
        );
        if (!hasPermission) {
          if (mounted) {
            final requiresSettings = await _permissionHandler.requiresSettings(
              AppPermission.photos,
            );
            if (!mounted) return;
            if (requiresSettings) {
              _showSettingsDialog(AppPermission.photos);
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(context.l10n.photosPermissionDenied)),
              );
            }
          }
          return;
        }
      }
      // On Android, try directly; modern Android may not require pre-permission for gallery
    }

    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        widget.onImageAdded?.call(image.path);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.failedToPickImage(e.toString()))),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(context.l10n.takePhotoTitle),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(context.l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showSettingsDialog(AppPermission permission) {
    final permissionName = permission == AppPermission.camera
        ? context.l10n.takePhoto
        : context.l10n.photoLibrary;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          permission == AppPermission.camera
              ? context.l10n.cameraAccessRequired
              : context.l10n.photoLibraryAccessRequired,
        ),
        content: Text(context.l10n.enablePhotoPermission(permissionName)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              _permissionHandler.openSettings();
            },
            child: Text(context.l10n.openSettings),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header
        Row(
          children: [
            Text(
              context.l10n.photos,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '($_currentCount/${VehicleEntity.maxImages})',
              style: textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_currentCount == 0) ...[
          Text(
            context.l10n.noPhotosYet,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
        ],
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _currentCount + (_showAddSlot ? 1 : 0),
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              // Add button
              if (index == _currentCount) {
                return _buildAddButton(colorScheme);
              }

              // Image item
              final imageUrl = widget.imageUrls[index];
              final isUploading =
                  widget.isUploading && widget.uploadingIndex == index;

              return _buildImageItem(imageUrl, index, isUploading, colorScheme);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildAddButton(ColorScheme colorScheme) {
    return InkWell(
      onTap: _canAddMore ? _showImageSourceDialog : null,
      borderRadius: const BorderRadius.all(DTRadius.md),
      child: Container(
        width: 100,
        height: 100,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.all(DTRadius.md),
          border: Border.all(
            color: colorScheme.outline.withValues(alpha: 0.5),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 32,
              color: widget.enabled
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 4),
            Text(
              context.l10n.addPhoto,
              style: TextStyle(
                fontSize: 12,
                color: widget.enabled
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageItem(
    String imageUrl,
    int index,
    bool isUploading,
    ColorScheme colorScheme,
  ) {
    return Stack(
      children: [
        // Image
        ClipRRect(
          borderRadius: const BorderRadius.all(DTRadius.md),
          child: SizedBox(
            width: 100,
            height: 100,
            child:
                imageUrl.startsWith('https://') || imageUrl.startsWith('users/')
                ? PrivatePhoto(
                    imageUrl: imageUrl,
                    fit: BoxFit.cover,
                    placeholder: (_, __) => Container(
                      color: colorScheme.surfaceContainerHighest,
                      child: const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      color: colorScheme.errorContainer,
                      child: Icon(
                        Icons.error_outline,
                        color: colorScheme.onErrorContainer,
                      ),
                    ),
                  )
                : Container(
                    color: colorScheme.surfaceContainerHighest,
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
          ),
        ),
        // Loading overlay
        if (isUploading)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.5),
                borderRadius: const BorderRadius.all(DTRadius.md),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        // Remove button
        if (!isUploading && widget.enabled)
          Positioned(
            top: 4,
            right: 4,
            child: InkWell(
              onTap: () => widget.onImageRemoved?.call(imageUrl),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: colorScheme.error,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.close, size: 14, color: colorScheme.onError),
              ),
            ),
          ),
      ],
    );
  }
}
