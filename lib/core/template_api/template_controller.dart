import 'package:flutter/foundation.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/core/template_api/template_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';

class TemplateController extends ChangeNotifier {
  final TemplateService service = TemplateService();

  List<TemplateModel> _templates = <TemplateModel>[];

  List<TemplateModel> get templates => _templates;

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  int currentUserId = 0; // 🔥 NEW

  TemplateController() {
    _initUser(); // 🔥 NEW
    fetchTemplates("Saved");
  }

  /// 🔥 GET CURRENT USER ID (NO IMPACT)
  Future<void> _initUser() async {
    try {
      final savedUserId = await TokenStorage.getUserId(); // String

      currentUserId = int.tryParse(savedUserId ?? "") ?? 0;

      print("👤 CURRENT USER ID: $currentUserId");
    } catch (e) {
      print("❌ USER ID ERROR: $e");
    }
  }

  Future<void> fetchTemplates(String category) async {
    try {
      print("📡 FETCH TEMPLATE: $category");

      _isLoading = true;
      notifyListeners();

      final data = await service.getTemplates(category);

      print("✅ TOTAL DATA: ${data.length}");

      _templates = data;
      notifyListeners();

      if (_templates.isEmpty) {
        print("⚠️ NO DATA FOUND");
      }
    } catch (e) {
      print("❌ FETCH ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// ✅ FIXED SAVE / UNSAVE (USER SPECIFIC)
  Future<void> toggleSave(TemplateModel model) async {
    try {
      final token = await TokenStorage.getAccessToken();

      print("🔖 TOGGLE SAVE ID: ${model.templateId}");

      final success = await service.toggleSave(model.templateId, token);

      print("✅ API RESPONSE: $success");

      if (success) {
        int index = _templates.indexWhere(
          (e) => e.templateId == model.templateId,
        );

        if (index != -1) {
          final updatedModel = _templates[index];

          /// 🔥 USER BASED LOGIC (MAIN FIX)
          if (updatedModel.userIds.contains(currentUserId)) {
            updatedModel.userIds.remove(currentUserId);
            print("❌ UNSAVED UI (USER: $currentUserId)");
          } else {
            updatedModel.userIds.add(currentUserId);
            print("✅ SAVED UI (USER: $currentUserId)");
          }

          /// 🔥 FORCE UPDATE (same as your logic)
          _templates[index] = updatedModel;
          notifyListeners();
        }
      }
    } catch (e) {
      print("❌ SAVE ERROR: $e");
    }
  }

  /// USE TEMPLATE (NO CHANGE)
  Future<void> useTemplate(int id) async {
    try {
      final token = await TokenStorage.getAccessToken();

      print("🚀 USE TEMPLATE ID: $id");

      await service.useTemplate(id, token);

      print("✅ TEMPLATE USED SUCCESS");
    } catch (e) {
      print("❌ USE TEMPLATE ERROR: $e");
    }
  }

  /// FETCH SAVED (NO CHANGE)
  Future<void> fetchSavedTemplates() async {
    try {
      print("📡 FETCH SAVED TEMPLATES");

      _isLoading = true;
      notifyListeners();

      final token = await TokenStorage.getAccessToken();

      final data = await service.getSavedTemplates(token);

      print("✅ SAVED COUNT: ${data.length}");

      _templates = data;
      notifyListeners();

      if (_templates.isEmpty) {
        print("⚠️ NO SAVED DATA FOUND");
      }
    } catch (e) {
      print("❌ ERROR SAVED: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
