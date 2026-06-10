import 'package:flutter/foundation.dart';

import '../../../../core/error/failures.dart';
import '../../domain/entities/about_app.dart';
import '../../domain/entities/contact_us.dart';
import '../../domain/entities/faq.dart';
import '../../domain/entities/privacy_policy.dart';
import '../../domain/entities/report_issue.dart';
import '../../domain/usecases/get_about_apps.dart';
import '../../domain/usecases/get_contact_us.dart';
import '../../domain/usecases/get_faqs.dart';
import '../../domain/usecases/get_privacy_policies.dart';
import '../../domain/usecases/report_issue.dart';

/// Provider for help-related content (privacy policy, FAQs, about app, contact us, report issue, terms & conditions, etc.)
class HelpProvider extends ChangeNotifier {
  HelpProvider(
    this._getPrivacyPolicies,
    this._getFaqs,
    this._getContactUs,
    this._getAboutApps,
    this._reportIssue,
  );

  final GetPrivacyPolicies _getPrivacyPolicies;
  final GetFaqs _getFaqs;
  final GetContactUs _getContactUs;
  final GetAboutApps _getAboutApps;
  final ReportIssue _reportIssue;

  bool _isLoading = false;
  bool _isLoadingFaqs = false;
  bool _isLoadingContactUs = false;
  bool _isLoadingAboutApps = false;
  bool _isSubmittingIssue = false;
  Failure? _error;
  Failure? _faqError;
  Failure? _contactUsError;
  Failure? _aboutAppsError;
  Failure? _reportIssueError;
  List<PrivacyPolicy> _privacyPolicies = [];
  List<Faq> _faqs = [];
  List<ContactUs> _contactUs = [];
  List<AboutApp> _aboutApps = [];
  ReportIssueResponse? _reportIssueResponse;

  bool get isLoading => _isLoading;
  bool get isLoadingFaqs => _isLoadingFaqs;
  bool get isLoadingContactUs => _isLoadingContactUs;
  bool get isLoadingAboutApps => _isLoadingAboutApps;
  bool get isSubmittingIssue => _isSubmittingIssue;
  Failure? get error => _error;
  Failure? get faqError => _faqError;
  Failure? get contactUsError => _contactUsError;
  Failure? get aboutAppsError => _aboutAppsError;
  Failure? get reportIssueError => _reportIssueError;
  List<PrivacyPolicy> get privacyPolicies => _privacyPolicies;
  List<Faq> get faqs => _faqs;
  List<ContactUs> get contactUs => _contactUs;
  List<AboutApp> get aboutApps => _aboutApps;
  ReportIssueResponse? get reportIssueResponse => _reportIssueResponse;

  /// Load privacy policies
  Future<void> loadPrivacyPolicies({int page = 1, int limit = 10}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    final result = await _getPrivacyPolicies(page: page, limit: limit);

    result.fold(
      (failure) {
        _error = failure;
        _isLoading = false;
      },
      (policies) {
        _privacyPolicies = policies;
        _isLoading = false;
      },
    );

    notifyListeners();
  }

  /// Load FAQs
  Future<void> loadFaqs({int page = 1, int limit = 10}) async {
    _isLoadingFaqs = true;
    _faqError = null;
    notifyListeners();

    final result = await _getFaqs(page: page, limit: limit);

    result.fold(
      (failure) {
        _faqError = failure;
        _isLoadingFaqs = false;
      },
      (faqs) {
        _faqs = faqs;
        _isLoadingFaqs = false;
      },
    );

    notifyListeners();
  }

  /// Load Contact Us information
  Future<void> loadContactUs({int page = 1, int limit = 10}) async {
    _isLoadingContactUs = true;
    _contactUsError = null;
    notifyListeners();

    final result = await _getContactUs(page: page, limit: limit);

    result.fold(
      (failure) {
        _contactUsError = failure;
        _isLoadingContactUs = false;
      },
      (contactUs) {
        _contactUs = contactUs;
        _isLoadingContactUs = false;
      },
    );

    notifyListeners();
  }

  /// Load About App information
  Future<void> loadAboutApps({int page = 1, int limit = 10}) async {
    _isLoadingAboutApps = true;
    _aboutAppsError = null;
    notifyListeners();

    final result = await _getAboutApps(page: page, limit: limit);

    result.fold(
      (failure) {
        _aboutAppsError = failure;
        _isLoadingAboutApps = false;
      },
      (aboutApps) {
        _aboutApps = aboutApps;
        _isLoadingAboutApps = false;
      },
    );

    notifyListeners();
  }

  /// Report an issue
  Future<void> submitReportIssue({
    required int branchId,
    required String typeIssue,
    required String description,
    String screenShot = '',
    bool status = true,
  }) async {
    _isSubmittingIssue = true;
    _reportIssueError = null;
    _reportIssueResponse = null;
    notifyListeners();

    final reportIssue = ReportIssueEntity(
      branchId: branchId,
      typeIssue: typeIssue,
      description: description,
      screenShot: screenShot,
      status: status,
    );

    final result = await _reportIssue(reportIssue);

    result.fold(
      (failure) {
        _reportIssueError = failure;
        _isSubmittingIssue = false;
      },
      (response) {
        _reportIssueResponse = response;
        _isSubmittingIssue = false;
      },
    );

    notifyListeners();
  }

  // TODO: Add more help-related API methods here
  // Example:
  // Future<void> loadTermsAndConditions() async { ... }
  // Future<void> loadSupportArticles() async { ... }
}
