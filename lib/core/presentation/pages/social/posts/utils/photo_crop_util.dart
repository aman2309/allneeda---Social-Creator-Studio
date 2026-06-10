import 'dart:io';

import 'package:image/image.dart' as img;
import 'package:mr_amani_customer_app/core/presentation/pages/social/posts/config/photo_crop_config.dart';

/// Utility class to apply cropping to photos based on configuration
class PhotoCropUtil {
  PhotoCropUtil._();

  /// Apply cropping to a captured photo based on camera type and configuration
  /// 
  /// [image] - The image to crop
  /// [isFrontCamera] - Whether the photo was taken with front camera
  /// 
  /// Returns the cropped image, or original if cropping is disabled
  static img.Image applyCrop(
    img.Image image,
    bool isFrontCamera,
  ) {
    if (!PhotoCropConfig.enableCropping) {
      return image;
    }

    if (isFrontCamera) {
      return _applyCropFromConfig(image, PhotoCropConfig.frontCamera);
    } else {
      return _applyCropFromConfig(image, PhotoCropConfig.backCamera);
    }
  }

  /// Apply crop from a crop configuration
  static img.Image _applyCropFromConfig(
    img.Image image,
    dynamic cropConfig,
  ) {
    if (!cropConfig.enabled) {
      return image;
    }

    // Calculate crop dimensions
    int cropWidth = cropConfig.cropWidth;
    int cropHeight = cropConfig.cropHeight;
    int cropX = cropConfig.cropX;
    int cropY = cropConfig.cropY;

    // If width/height is 0, use full image dimension
    if (cropWidth == 0) {
      cropWidth = image.width;
    }
    if (cropHeight == 0) {
      cropHeight = image.height;
    }

    // If cropFromCenter is true, calculate center position
    if (cropConfig.cropFromCenter) {
      cropX = (image.width - cropWidth) ~/ 2;
      cropY = (image.height - cropHeight) ~/ 2;
    }

    // Ensure crop dimensions don't exceed image size
    cropWidth = cropWidth.clamp(1, image.width);
    cropHeight = cropHeight.clamp(1, image.height);
    cropX = cropX.clamp(0, image.width - cropWidth);
    cropY = cropY.clamp(0, image.height - cropHeight);

    // Apply crop
    return img.copyCrop(
      image,
      x: cropX,
      y: cropY,
      width: cropWidth,
      height: cropHeight,
    );
  }

  /// Apply cropping to a photo file and save it
  /// 
  /// [file] - The file to crop
  /// [isFrontCamera] - Whether the photo was taken with front camera
  /// 
  /// Returns the processed file
  static Future<File> applyCropToFile(
    File file,
    bool isFrontCamera,
  ) async {
    if (!PhotoCropConfig.enableCropping) {
      return file;
    }

    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      if (image != null) {
        final croppedImage = applyCrop(image, isFrontCamera);
        final croppedBytes = img.encodeJpg(croppedImage);
        await file.writeAsBytes(croppedBytes, flush: true);
      }
    } catch (e) {
      // If cropping fails, return original file
    }
    return file;
  }
}
