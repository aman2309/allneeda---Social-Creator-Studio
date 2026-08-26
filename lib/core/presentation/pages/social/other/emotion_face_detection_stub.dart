// Stub for google_mlkit_face_detection when package is not resolved (e.g. IDE).
// On mobile, the real package is used via conditional import.

/// Stub InputImage - use real package on iOS/Android.
class InputImage {
  InputImage._(this.path);
  final String path;
  static InputImage fromFilePath(String path) => InputImage._(path);
}

/// Stub options - use real package on iOS/Android.
class FaceDetectorOptions {
  FaceDetectorOptions({
    this.enableClassification = false,
    this.minFaceSize = 0.15,
    this.performanceMode = FaceDetectorMode.fast,
  });
  final bool enableClassification;
  final double minFaceSize;
  final FaceDetectorMode performanceMode;
}

enum FaceDetectorMode { fast, accurate }

/// Stub Face - use real package on iOS/Android.
class Face {
  double? get smilingProbability => null;
}

/// Stub FaceDetector - use real package on iOS/Android.
// class FaceDetector {
//   FaceDetector({required FaceDetectorOptions options}) {
//     // Keep the same constructor API as the platform implementation.
//     options;
//   }
//
//   Future<List<Face>> processImage(InputImage image) async => [];
//
//   Future<void> close() async {}
// }
class FaceDetector {
  FaceDetector({required this.options});

  final FaceDetectorOptions options;

  Future<List<Face>> processImage(InputImage image) async => [];

  Future<void> close() async {}
}
