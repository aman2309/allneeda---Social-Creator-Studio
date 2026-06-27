import 'package:flutter/material.dart';

import '../../../../core/presentation/models/live/live_gift_model.dart';
import '../../../../core/presentation/models/live/live_goal_model.dart';
import '../../../../core/presentation/models/live/live_goal_request.dart';

import '../../domain/repositories/live_gift_repository.dart';
class LiveGoalProvider extends ChangeNotifier {
LiveGoalProvider(
this._repository,
);

final LiveGiftRepository _repository;

bool isLoading = false;

bool isSaving = false;

bool isDeleting = false;

bool autoAdd = true;

bool giftsLoaded = false;

List<LiveGiftModel> gifts = [];

LiveGiftModel? selectedGift;

LiveGoalModel? currentGoal;

final TextEditingController descriptionController =
TextEditingController();

int selectedQuantity = 10;

final List<int> quantities = const [
10,
20,
30,
40,
60,
100,
];



void selectGift(
    LiveGiftModel gift,
    ) {
  selectedGift = gift;
  notifyListeners();
}

void selectQuantity(
    int quantity,
    ) {
  selectedQuantity = quantity;

  notifyListeners();
}
void toggleAutoAdd(
    bool value,
    ) {
  autoAdd = value;

  notifyListeners();
}
void clear() {
  selectedGift = null;

  currentGoal = null;

  descriptionController.clear();

  selectedQuantity = 10;

  autoAdd = true;

  notifyListeners();
}


Future<void> loadGifts() async {
  if (giftsLoaded) return;

  isLoading = true;

  notifyListeners();

  final result = await _repository.getAllGifts(
    const GetAllLiveGiftsParams(),
  );

  result.fold(
        (l) {},
        (r) {
      gifts = r;

      giftsLoaded = true;
    },
  );

  isLoading = false;

  notifyListeners();
}

Future<void> loadGoal(
    String liveId,
    ) async {
  final result = await _repository.getGoal(
    liveId,
  );

  result.fold(
        (l) {},
        (goal) {
      currentGoal = goal;

      if (goal == null) return;

      descriptionController.text =
          goal.description;

      selectedQuantity =
          goal.targetQuantity;

      autoAdd =
          goal.autoAddToFutureLives;

      try {
        selectedGift = gifts.firstWhere(
              (e) =>
          e.id ==
              goal.giftId,
        );
      } catch (_) {}
    },
  );

  notifyListeners();
}

Future<bool> createGoal(
    String liveId,
    ) async {
  if (selectedGift == null) return false;

  isSaving = true;

  notifyListeners();

  final result =
  await _repository.createGoal(
    CreateLiveGoalParams(
      liveId: liveId,
      request: LiveGoalRequest(
        giftId: selectedGift!.id,
        description:
        descriptionController.text.trim(),
        targetQuantity:
        selectedQuantity,
        autoAddToFutureLives:
        autoAdd,
      ),
    ),
  );

  bool success = false;

  result.fold(
        (l) {},
        (goal) {
      currentGoal = goal;

      success = true;
    },
  );

  isSaving = false;

  notifyListeners();

  return success;
}



Future<bool> updateGoal(
    String liveId,
    ) async {
  if (selectedGift == null) return false;

  isSaving = true;

  notifyListeners();

  final result =
  await _repository.updateGoal(
    UpdateLiveGoalParams(
      liveId: liveId,
      request: LiveGoalRequest(
        giftId: selectedGift!.id,
        description:
        descriptionController.text.trim(),
        targetQuantity:
        selectedQuantity,
        autoAddToFutureLives:
        autoAdd,
      ),
    ),
  );

  bool success = false;

  result.fold(
        (l) {},
        (goal) {
      currentGoal = goal;

      success = true;
    },
  );

  isSaving = false;

  notifyListeners();

  return success;
}

Future<bool> deleteGoal(
    String liveId,
    ) async {
  isDeleting = true;

  notifyListeners();

  final result =
  await _repository.deleteGoal(
    liveId,
  );

  bool success = false;

  result.fold(
        (l) {},
        (_) {
      clear();

      success = true;
    },
  );

  isDeleting = false;

  notifyListeners();

  return success;
}

@override
void dispose() {
  descriptionController.dispose();

  super.dispose();
}
}