import 'package:dio/dio.dart';
import 'package:mr_amani_customer_app/core/template_api/tempalate_constant.dart';
import 'package:mr_amani_customer_app/core/template_api/template_model.dart';

class TemplateService {
  final Dio dio = Dio();

  /// GET TEMPLATES
  Future<List<TemplateModel>> getTemplates(String? category) async {
    final res = await dio.get(
      "${TemplateApiConstants.baseUrl}${TemplateApiConstants.getTemplates}",
      // queryParameters: {"category": category},
    );

    final List list = res.data['data'];
    return list.map((e) => TemplateModel.fromJson(e)).toList();
  }

  /// SAVE / UNSAVE
  Future<bool> toggleSave(int templateId, String? token) async {
    final res = await dio.post(
      "${TemplateApiConstants.baseUrl}${TemplateApiConstants.saveTemplate}$templateId",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );

    return res.data['success'] == true;
  }

  /// USE TEMPLATE
  Future<void> useTemplate(int templateId, String? token) async {
    await dio.post(
      "${TemplateApiConstants.baseUrl}${TemplateApiConstants.useTemplate}$templateId",
      options: Options(headers: {"Authorization": "Bearer $token"}),
    );
  }

  Future<List<TemplateModel>> getSavedTemplates(String? token) async {
    try {
      print("📡 CALLING SAVED TEMPLATE API");

      final res = await dio.get(
        "${TemplateApiConstants.baseUrl}${TemplateApiConstants.getSavedTemplates}",
        options: Options(
          headers: {"Authorization": "Bearer $token"},
        ),
      );

      print("✅ SAVED TEMPLATE RESPONSE: ${res.data}");

      final List list = res.data['data'];

      return list.map((e) => TemplateModel.fromJson(e)).toList();
    } catch (e) {
      print("❌ SAVED TEMPLATE ERROR: $e");
      return [];
    }
  }
}