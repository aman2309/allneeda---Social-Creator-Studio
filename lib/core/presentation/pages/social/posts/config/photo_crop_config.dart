/// Configuration file for photo cropping settings
///
/// You can manually configure crop settings for front and back camera photos here.
/// The crop will be applied after photo capture.
///
/// Example usage:
/// ```dart
/// // To enable cropping for front camera with center crop:
/// static const bool enableCropping = true;
/// static const FrontCameraCrop frontCamera = FrontCameraCrop(
///   enabled: true,
///   cropWidth: 1080,  // Crop to 1080px width
///   cropHeight: 1920, // Crop to 1920px height
///   cropFromCenter: true, // Crop from center
/// );
///
/// // To crop from specific position:
/// static const BackCameraCrop backCamera = BackCameraCrop(
///   enabled: true,
///   cropX: 100,       // Start 100px from left
///   cropY: 200,       // Start 200px from top
///   cropWidth: 800,   // Crop 800px width
///   cropHeight: 1200, // Crop 1200px height
///   cropFromCenter: false, // Use cropX and cropY
/// );
/// ```
class PhotoCropConfig {
  PhotoCropConfig._();

  /// Enable/disable cropping for photos
  /// Set to true to enable cropping based on the configurations below
  static const bool enableCropping = true;

  /// Crop configuration for front camera
  static const FrontCameraCrop frontCamera = FrontCameraCrop();

  /// Crop configuration for back camera
  static const BackCameraCrop backCamera = BackCameraCrop();
}

/// Front camera crop configuration
class FrontCameraCrop {
  const FrontCameraCrop({
    this.enabled = false,
    this.cropX = 100,
    this.cropY = 50,
    this.cropWidth = 0, // 0 means use full width
    this.cropHeight = 0, // 0 means use full height
    this.cropFromCenter =
        true, // If true, cropX and cropY are ignored and crop is centered
  });

  /// Enable cropping for front camera
  final bool enabled;

  /// X position to start crop (pixels from left)
  /// Ignored if cropFromCenter is true
  final int cropX;

  /// Y position to start crop (pixels from top)
  /// Ignored if cropFromCenter is true
  final int cropY;

  /// Width of crop area in pixels
  /// 0 means use full image width
  final int cropWidth;

  /// Height of crop area in pixels
  /// 0 means use full image height
  final int cropHeight;

  /// If true, crop from center of image
  /// If false, use cropX and cropY as starting position
  final bool cropFromCenter;
}

/// Back camera crop configuration
class BackCameraCrop {
  const BackCameraCrop({
    this.enabled = true,
    this.cropX = 100,
    this.cropY = 50,
    this.cropWidth = 0, // 0 means use full width
    this.cropHeight = 0, // 0 means use full height
    this.cropFromCenter =
        true, // If true, cropX and cropY are ignored and crop is centered
  });

  /// Enable cropping for back camera
  final bool enabled;

  /// X position to start crop (pixels from left)
  /// Ignored if cropFromCenter is true
  final int cropX;

  /// Y position to start crop (pixels from top)
  /// Ignored if cropFromCenter is true
  final int cropY;

  /// Width of crop area in pixels
  /// 0 means use full image width
  final int cropWidth;

  /// Height of crop area in pixels
  /// 0 means use full image height
  final int cropHeight;

  /// If true, crop from center of image
  /// If false, use cropX and cropY as starting position
  final bool cropFromCenter;
}
