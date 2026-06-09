/// Entity representing an uploaded file returned by the backend
class UploadedFile {
  const UploadedFile({
    required this.serverFile,
    required this.url,
    required this.location,
    required this.size,
    required this.type,
    required this.bucket,
    required this.etag,
  });

  final String serverFile;
  final String url;
  final String location;
  final int size;
  final String type;
  final String bucket;
  final String etag;
}


