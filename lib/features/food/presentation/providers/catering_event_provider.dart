import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../data/models/catering_event_model.dart';
import '../../data/models/create_catering_event_request.dart';
import '../../domain/entities/catering_event.dart';
import '../../domain/usecases/create_catering_event.dart';

/// Provider for managing catering events
class CateringEventProvider extends ChangeNotifier {
  CateringEventProvider(this._createCateringEvent);

  final CreateCateringEvent _createCateringEvent;

  List<CateringEvent> _events = [];
  bool _isLoading = false;
  bool _isCreating = false;
  String? _error;
  Failure? _failure;

  List<CateringEvent> get events => _events;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  String? get error => _error;
  Failure? get failure => _failure;

  /// Load catering events from API
  Future<void> loadEvents({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiClient.instance.get(
        ApiEndpoints.cateringEventsByAuth,
        queryParameters: {
          'page': page,
          'limit': limit,
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = response.data;

        if (data is Map<String, dynamic> && data['success'] == true) {
          final eventsData = data['data'] as List<dynamic>?;

          if (eventsData != null) {
            _events = eventsData
                .map((json) => CateringEventModel.fromJson(
                      json as Map<String, dynamic>,
                    ).toEntity())
                .toList();
          } else {
            _events = [];
          }
        } else {
          _error = 'Invalid response format';
          _events = [];
        }
      } else {
        _error = 'Failed to load catering events';
        _events = [];
      }
    } on DioException catch (e) {
      _error = e.response?.data?['message'] as String? ??
          e.message ??
          'Network error occurred';
      _events = [];
    } catch (e) {
      _error = e.toString();
      _events = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Create a new catering event
  Future<bool> createCateringEvent(
    CreateCateringEventRequest request,
  ) async {
    _isCreating = true;
    _error = null;
    _failure = null;
    notifyListeners();

    final result = await _createCateringEvent(request);

    return result.fold(
      (failure) {
        _failure = failure;
        _error = failure.message;
        _isCreating = false;
        notifyListeners();
        return false;
      },
      (event) {
        // Add the new event to the list
        _events.insert(0, event);
        _isCreating = false;
        _error = null;
        _failure = null;
        notifyListeners();
        return true;
      },
    );
  }

  /// Clear events
  void clearEvents() {
    _events = [];
    _error = null;
    _failure = null;
    notifyListeners();
  }
}
