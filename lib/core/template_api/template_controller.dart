import 'package:get/get_rx/src/rx_types/rx_types.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/core/template_api/template_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';

// class TemplateController extends GetxController {
//   final TemplateService service = TemplateService();
//
//   RxList<TemplateModel> templates = <TemplateModel>[].obs;
//   RxBool isLoading = false.obs;
//
//   @override
//   void onInit() {
//     super.onInit();
//     fetchTemplates("Saved");
//   }
//
//   Future<void> fetchTemplates(String category) async {
//     try {
//       print("📡 FETCH TEMPLATE: $category");
//
//       isLoading.value = true;
//
//       final data = await service.getTemplates(category);
//
//       print("✅ TOTAL DATA: ${data.length}");
//
//       templates.assignAll(data);
//
//       if (templates.isEmpty) {
//         print("⚠️ NO DATA FOUND");
//       }
//     } catch (e) {
//       print("❌ FETCH ERROR: $e");
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//   /// SAVE / UNSAVE
//   // Future<void> toggleSave(TemplateModel model) async {
//   //   try {
//   //     final token = await TokenStorage.getAccessToken();
//   //
//   //     print("🔖 TOGGLE SAVE ID: ${model.templateId}");
//   //
//   //     final success =
//   //     await service.toggleSave(model.templateId, token);
//   //
//   //     print("✅ API RESPONSE: $success");
//   //
//   //     if (success) {
//   //       if (model.isSaved) {
//   //         model.userIds.clear();
//   //         print("❌ UNSAVED UI");
//   //       } else {
//   //         model.userIds.add(1);
//   //         print("✅ SAVED UI");
//   //       }
//   //       templates.refresh();
//   //     }
//   //   } catch (e) {
//   //     print("❌ SAVE ERROR: $e");
//   //   }
//   // }
//
//   Future<void> toggleSave(TemplateModel model) async {
//     try {
//       final token = await TokenStorage.getAccessToken();
//
//       print("🔖 TOGGLE SAVE ID: ${model.templateId}");
//
//       final success =
//       await service.toggleSave(model.templateId, token);
//
//       print("✅ API RESPONSE: $success");
//
//       if (success) {
//         /// 🔥 IMPORTANT FIX
//         int index =
//         templates.indexWhere((e) => e.templateId == model.templateId);
//
//         if (index != -1) {
//           final updatedModel = templates[index];
//
//           if (updatedModel.isSaved) {
//             updatedModel.userIds.clear();
//             print("❌ UNSAVED UI");
//           } else {
//             updatedModel.userIds.add(1);
//             print("✅ SAVED UI");
//           }
//
//           /// 🔥 FORCE UPDATE
//           templates[index] = updatedModel;
//         }
//       }
//     } catch (e) {
//       print("❌ SAVE ERROR: $e");
//     }
//   }
//   /// USE TEMPLATE
//   Future<void> useTemplate(int id) async {
//     try {
//       final token = await TokenStorage.getAccessToken();
//
//       print("🚀 USE TEMPLATE ID: $id");
//
//       await service.useTemplate(id, token);
//
//       print("✅ TEMPLATE USED SUCCESS");
//     } catch (e) {
//       print("❌ USE TEMPLATE ERROR: $e");
//     }
//   }
//
//
//   Future<void> fetchSavedTemplates() async {
//     try {
//       print("📡 FETCH SAVED TEMPLATES");
//
//       isLoading.value = true;
//
//       final token = await TokenStorage.getAccessToken();
//
//       final data = await service.getSavedTemplates(token);
//
//       print("✅ SAVED COUNT: ${data.length}");
//
//       templates.assignAll(data);
//
//       if (templates.isEmpty) {
//         print("⚠️ NO SAVED DATA FOUND");
//       }
//     } catch (e) {
//       print("❌ ERROR SAVED: $e");
//     } finally {
//       isLoading.value = false;
//     }
//   }
//
//
// }
import 'package:get/get.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';
import 'package:mr_amani_customer_app/core/template_api/template_service.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';

class TemplateController extends GetxController {
  final TemplateService service = TemplateService();

  RxList<TemplateModel> templates = <TemplateModel>[].obs;
  RxBool isLoading = false.obs;

  int currentUserId = 0; // 🔥 NEW

  @override
  void onInit() {
    super.onInit();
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

      isLoading.value = true;

      final data = await service.getTemplates(category);

      print("✅ TOTAL DATA: ${data.length}");

      templates.assignAll(data);

      if (templates.isEmpty) {
        print("⚠️ NO DATA FOUND");
      }
    } catch (e) {
      print("❌ FETCH ERROR: $e");
    } finally {
      isLoading.value = false;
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
        int index = templates.indexWhere(
          (e) => e.templateId == model.templateId,
        );

        if (index != -1) {
          final updatedModel = templates[index];

          /// 🔥 USER BASED LOGIC (MAIN FIX)
          if (updatedModel.userIds.contains(currentUserId)) {
            updatedModel.userIds.remove(currentUserId);
            print("❌ UNSAVED UI (USER: $currentUserId)");
          } else {
            updatedModel.userIds.add(currentUserId);
            print("✅ SAVED UI (USER: $currentUserId)");
          }

          /// 🔥 FORCE UPDATE (same as your logic)
          templates[index] = updatedModel;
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

      isLoading.value = true;

      final token = await TokenStorage.getAccessToken();

      final data = await service.getSavedTemplates(token);

      print("✅ SAVED COUNT: ${data.length}");

      templates.assignAll(data);

      if (templates.isEmpty) {
        print("⚠️ NO SAVED DATA FOUND");
      }
    } catch (e) {
      print("❌ ERROR SAVED: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
