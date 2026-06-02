import 'package:flutter/foundation.dart';
import '../../../../core/error/failures.dart';
import '../../domain/entities/catering_type.dart';
import '../../domain/usecases/get_catering_types.dart';

/// Provider for catering types
class CateringTypeProvider extends ChangeNotifier {
  CateringTypeProvider(this._getCateringTypes);

  final GetCateringTypes _getCateringTypes;

  bool _isLoading = false;
  Failure? _error;
  List<CateringType> _cateringTypes = [];

  bool get isLoading => _isLoading;
  Failure? get error => _error;
  List<CateringType> get cateringTypes => _cateringTypes;

  Future<void> loadCateringTypes({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getCateringTypes(
      page: page,
      limit: limit,
    );

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (cateringTypes) {
        _cateringTypes = cateringTypes;
        _isLoading = false;
      },
    );

    notifyListeners();
  }
}

