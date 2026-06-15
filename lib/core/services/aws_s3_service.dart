// import 'dart:io';
// import 'package:aws_s3_upload_lite/aws_s3_upload_lite.dart';
//
// /// Service for uploading files directly to AWS S3
// class AwsS3Service {
//   static const String _region = 'ap-south-1';
//   static const String _bucketName = 'triaxxss';
//   static const String _accessKeyId = 'AKIAQT46LI6Y37VKWJ5I';
//   static const String _secretAccessKey = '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';
//
//   /// Uploads a file to S3 and returns the public URL.
//   /// [onProgress] receives (sentBytes, totalBytes) for progress updates.
//   static Future<String> uploadFile(
//     String filePath, {
//     void Function(int sentBytes, int totalBytes)? onProgress,
//   }) async {
//     try {
//       final file = File(filePath);
//       if (!await file.exists()) {
//         throw Exception('File does not exist: $filePath');
//       }
//
//       // Generate a unique filename with timestamp
//       final fileName = filePath.split('/').last;
//       final timestamp = DateTime.now().millisecondsSinceEpoch;
//       final extension = fileName.split('.').last;
//       final uniqueFileName = '${timestamp}_$fileName';
//
//       // Determine content type based on file extension
//       final contentType = _getContentType(extension);
//
//       // Upload to S3
//       final fileUrl = await AwsS3.uploadFile(
//         accessKey: _accessKeyId,
//         secretKey: _secretAccessKey,
//         bucket: _bucketName,
//         file: file,
//         region: _region,
//         destDir: 'uploads',
//         filename: uniqueFileName,
//         contentType: contentType,
//         onUploadProgress: onProgress,
//       );
//
//       return fileUrl;
//     } on AwsS3UploadException catch (e) {
//       throw Exception('AWS S3 upload failed: ${e.message}');
//     } catch (e) {
//       throw Exception('Failed to upload file: $e');
//     }
//   }
//
//   /// Determines the content type based on file extension
//   static String _getContentType(String extension) {
//     final ext = extension.toLowerCase();
//     switch (ext) {
//       case 'jpg':
//       case 'jpeg':
//         return 'image/jpeg';
//       case 'png':
//         return 'image/png';
//       case 'gif':
//         return 'image/gif';
//       case 'webp':
//         return 'image/webp';
//       case 'mp4':
//         return 'video/mp4';
//       case 'mov':
//         return 'video/quicktime';
//       case 'avi':
//         return 'video/x-msvideo';
//       case 'pdf':
//         return 'application/pdf';
//       case 'doc':
//         return 'application/msword';
//       case 'docx':
//         return 'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
//       default:
//         return 'application/octet-stream';
//     }
//   }
// }
