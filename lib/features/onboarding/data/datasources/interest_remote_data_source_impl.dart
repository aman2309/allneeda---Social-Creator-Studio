import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/interest_model.dart';
import 'interest_remote_data_source.dart';

/// Interest remote data source implementation
class InterestRemoteDataSourceImpl implements InterestRemoteDataSource {
  static const String _url =
      'https://api-dev.allneeda.com/social/api/v2/Interest/getAll';

  @override
  Future<List<InterestModel>> getAllInterests() async {
    final response = await http.get(Uri.parse(_url));
    final data = jsonDecode(response.body);

    if (data['success'] == true) {
      final list = data['data'] as List<dynamic>;
      return list
          .map((e) => InterestModel.fromJson(e as Map<String, dynamic>))
          .toList();
    }

    return [];
  }
}
