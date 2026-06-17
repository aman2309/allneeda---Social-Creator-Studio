import 'package:geolocator/geolocator.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/dio_client.dart';
import '../models/business_tag_response_model.dart';
import 'business_tag_remote_data_source.dart';

class BusinessTagRemoteDataSourceImpl implements BusinessTagRemoteDataSource {
  BusinessTagRemoteDataSourceImpl(this._dioClient);

  final DioClient _dioClient;


  Future<Position?> _getCurrentLocation() async {
    try {
      final serviceEnabled =
      await Geolocator.isLocationServiceEnabled();

      if (!serviceEnabled) {
        return null;
      }

      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (_) {
      return null;
    }
  }

  //
  // @override
  // Future<BusinessTagResponseModel> getAllBusinessTags({
  //   int page = 1,
  //   int limit = 20,
  //   bool status = true,
  //   String? search,
  // }) async {
  //
  //   final position = await _getCurrentLocation();
  //
  //   final response = await _dioClient.get(
  //     ApiEndpoints.getAllBusinessTags,
  //     queryParameters: {
  //       'page': page,
  //       'limit': limit,
  //       'status': status,
  //
  //       if ((search ?? '').trim().isNotEmpty)
  //         'search': search!.trim(),
  //
  //       if (position != null) 'lat': position.latitude,
  //       if (position != null) 'lng': position.longitude,
  //       if (position != null) 'radius': 3000,
  //     },
  //   );
  //
  //   if (response.statusCode != 200) {
  //     throw Exception('Failed to fetch business tags');
  //   }
  //
  //   return BusinessTagResponseModel.fromJson(
  //     response.data as Map<String, dynamic>,
  //   );
  // }

  @override
  Future<BusinessTagResponseModel> getAllBusinessTags({
    int page = 1,
    int limit = 20,
    bool status = true,
    String? search,
  }) async {

    Position? position;

    if ((search ?? '').trim().isNotEmpty) {
      position = await _getCurrentLocation();
    }

    final response = await _dioClient.get(
      ApiEndpoints.getAllBusinessTags,
      queryParameters: {
        'page': page,
        'limit': limit,
        'status': status,

        if ((search ?? '').trim().isNotEmpty)
          'search': search!.trim(),

        if ((search ?? '').trim().isNotEmpty && position != null)
          'lat': position.latitude,

        if ((search ?? '').trim().isNotEmpty && position != null)
          'lng': position.longitude,

        if ((search ?? '').trim().isNotEmpty && position != null)
          'radius': 3000,
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch business tags');
    }

    return BusinessTagResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
  }
}
