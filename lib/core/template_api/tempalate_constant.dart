import '../constants/app_constants.dart';

class TemplateApiConstants {
  static String get baseUrl => AppConstants.socialApiBaseUrl;

  static const String getTemplates = "/v2/Template/getAll";
  static const String saveTemplate = "/v2/Template/unSavedAndSavedTemplate/";
  static const String useTemplate = "/v2/Template/usedByTemplate/";

  static const String getSavedTemplates = "/v2/Template/getSavedTemplate";
}
