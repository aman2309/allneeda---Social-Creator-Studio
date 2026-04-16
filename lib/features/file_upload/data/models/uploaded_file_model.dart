import '../../domain/entities/uploaded_file.dart';

/// Data model for uploaded file response
class UploadedFileModel extends UploadedFile {
  const UploadedFileModel({
    required super.serverFile,
    required super.url,
    required super.location,
    required super.size,
    required super.type,
    required super.bucket,
    required super.etag,
  });

  factory UploadedFileModel.fromJson(Map<String, dynamic> json) {
    final data = json;

    return UploadedFileModel(
      serverFile: data['serverfile'] as String? ?? '',
      url: data['url'] as String? ?? '',
      location: data['location'] as String? ?? '',
      size: (data['size'] as num?)?.toInt() ?? 0,
      type: data['type'] as String? ?? '',
      bucket: data['bucket'] as String? ?? '',
      etag: data['etag'] as String? ?? '',
    );
  }
}


