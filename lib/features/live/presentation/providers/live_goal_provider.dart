import 'package:flutter/material.dart';
import '../../domain/entities/live_gift.dart';
import '../../domain/entities/live_goal.dart';
import '../../domain/repositories/live_gift_repository.dart';

class LiveGoalProvider extends ChangeNotifier {
  LiveGoalProvider(this._repository);

  final LiveGiftRepository _repository;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _error;
  String? get error => _error;

  List<LiveGift> _gifts = [];
  List<LiveGift> get gifts => _gifts;

  LiveGoal? _currentGoal;
  LiveGoal? get currentGoal => _currentGoal;
  set currentGoal(LiveGoal? value) {
    _currentGoal = value;
    notifyListeners();
  }

  LiveGift? _selectedGift;
  LiveGift? get selectedGift => _selectedGift;
  set selectedGift(LiveGift? value) {
    _selectedGift = value;
    notifyListeners();
  }

  final List<int> _quantities = [10, 50, 100, 200, 500, 1000];
  List<int> get quantities => _quantities;

  int _selectedQuantity = 100;
  int get selectedQuantity => _selectedQuantity;
  set selectedQuantity(int value) {
    _selectedQuantity = value;
    notifyListeners();
  }

  final TextEditingController descriptionController = TextEditingController();

  bool _autoAdd = false;
  bool get autoAdd => _autoAdd;
  void toggleAutoAdd(bool value) {
    _autoAdd = value;
    notifyListeners();
  }

  void selectGift(LiveGift gift) {
    _selectedGift = gift;
    notifyListeners();
  }

  void selectQuantity(int quantity) {
    _selectedQuantity = quantity;
    notifyListeners();
  }

  Future<void> loadGifts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _repository.getAllGifts(const GetAllLiveGiftsParams());

    result.fold(
      (failure) {
        _error = failure.message;
        _isLoading = false;
        notifyListeners();
      },
      (gifts) {
        _gifts = gifts;
        if (_gifts.isNotEmpty && _selectedGift == null) {
          _selectedGift = _gifts.first;
        }
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<void> loadGoal(String liveId) async {
    _isLoading = true;
    notifyListeners();

    final result = await _repository.getGoal(liveId);

    result.fold(
      (failure) {
        _error = failure.message;
        _isLoading = false;
        notifyListeners();
      },
      (goal) {
        _currentGoal = goal;
        if (goal != null) {
          descriptionController.text = goal.description;
          _selectedQuantity = goal.targetQuantity;
          _autoAdd = goal.autoAddToFutureLives;
          // Note: we don't set _selectedGift here as we might not have the full list yet
        }
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  Future<bool> createGoal(String liveId) async {
    if (_selectedGift == null) return false;

    _isSaving = true;
    notifyListeners();

    final result = await _repository.createGoal(
      CreateLiveGoalParams(
        liveId: liveId,
        giftId: _selectedGift!.id,
        description: descriptionController.text,
        targetQuantity: _selectedQuantity,
        autoAddToFutureLives: _autoAdd,
      ),
    );

    return result.fold(
      (failure) {
        _error = failure.message;
        _isSaving = false;
        notifyListeners();
        return false;
      },
      (goal) {
        _currentGoal = goal;
        _isSaving = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> updateGoal(String liveId) async {
    if (_selectedGift == null) return false;

    _isSaving = true;
    notifyListeners();

    final result = await _repository.updateGoal(
      UpdateLiveGoalParams(
        liveId: liveId,
        giftId: _selectedGift!.id,
        description: descriptionController.text,
        targetQuantity: _selectedQuantity,
        autoAddToFutureLives: _autoAdd,
      ),
    );

    return result.fold(
      (failure) {
        _error = failure.message;
        _isSaving = false;
        notifyListeners();
        return false;
      },
      (goal) {
        _currentGoal = goal;
        _isSaving = false;
        notifyListeners();
        return true;
      },
    );
  }

  Future<bool> deleteGoal(String liveId) async {
    _isLoading = true;
    notifyListeners();

    final result = await _repository.deleteGoal(liveId);

    return result.fold(
      (failure) {
        _error = failure.message;
        _isLoading = false;
        notifyListeners();
        return false;
      },
      (_) {
        _currentGoal = null;
        _isLoading = false;
        notifyListeners();
        return true;
      },
    );
  }

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }
}
