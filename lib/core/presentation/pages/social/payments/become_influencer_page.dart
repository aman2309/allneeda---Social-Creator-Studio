// import 'dart:async';
// import 'dart:io';
//
// import 'package:flutter/material.dart';
// import 'package:flutter_screenutil/flutter_screenutil.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:mr_amani_customer_app/core/di/injection_container.dart';
// import 'package:mr_amani_customer_app/core/utils/influencer_storage.dart';
// import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
// import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
// import 'package:mr_amani_customer_app/features/influencer/domain/entities/influencer_application.dart';
// import 'package:mr_amani_customer_app/features/influencer/domain/usecases/create_influencer.dart';
//
// import '../../../../localization/app_localizations.dart';
// import '../../../../themes/app_colors.dart';
// import '../../../../themes/app_typography.dart';
// import 'package:mr_amani_customer_app/core/widgets/loaders/themed_loader.dart';
// import '../../../../widgets/inputs/app_text_field.dart';
//
// class BecomeInfluencerPage extends StatefulWidget {
//   const BecomeInfluencerPage({super.key});
//
//   @override
//   State<BecomeInfluencerPage> createState() => _BecomeInfluencerPageState();
// }
//
// class _BecomeInfluencerPageState extends State<BecomeInfluencerPage> {
//   int _currentStep = 0;
//   final TextEditingController _bankNameController = TextEditingController();
//   final TextEditingController _accountNumberController =
//       TextEditingController();
//   final TextEditingController _accountTypeController = TextEditingController();
//   final TextEditingController _accountHolderController =
//       TextEditingController();
//   final TextEditingController _routingNumberController =
//       TextEditingController();
//   String? _selectedDocumentType;
//   String? _selectedTaxDocumentType;
//
//   // Image picker
//   final ImagePicker _imagePicker = ImagePicker();
//
//   // Selected images for each step
//   File? _identityVerificationImage;
//   File? _taxInformationImage;
//   final List<({String name, File file})> _businessDocuments = [];
//
//   // Loading state
//   bool _isSubmitting = false;
//
//   // Validation error messages
//   String? _identityVerificationError;
//   String? _taxInformationError;
//   String? _bankDetailsError;
//   String? _businessDocumentsError;
//
//   // Use cases
//   final CreateInfluencer _createInfluencer = sl<CreateInfluencer>();
//   final UploadFile _uploadFile = sl<UploadFile>();
//
//   @override
//   void initState() {
//     super.initState();
//     // Add listeners to clear validation errors when user types
//     _bankNameController.addListener(() {
//       if (_bankDetailsError != null && _bankNameController.text.isNotEmpty) {
//         setState(() {
//           _bankDetailsError = null;
//         });
//       }
//     });
//     _accountNumberController.addListener(() {
//       if (_bankDetailsError != null &&
//           _accountNumberController.text.isNotEmpty) {
//         setState(() {
//           _bankDetailsError = null;
//         });
//       }
//     });
//     _accountHolderController.addListener(() {
//       if (_bankDetailsError != null &&
//           _accountHolderController.text.isNotEmpty) {
//         setState(() {
//           _bankDetailsError = null;
//         });
//       }
//     });
//     _accountTypeController.addListener(() {
//       if (_bankDetailsError != null && _accountTypeController.text.isNotEmpty) {
//         setState(() {
//           _bankDetailsError = null;
//         });
//       }
//     });
//     _routingNumberController.addListener(() {
//       if (_bankDetailsError != null &&
//           _routingNumberController.text.isNotEmpty) {
//         setState(() {
//           _bankDetailsError = null;
//         });
//       }
//     });
//   }
//
//   @override
//   void dispose() {
//     _bankNameController.dispose();
//     _accountNumberController.dispose();
//     _accountTypeController.dispose();
//     _accountHolderController.dispose();
//     _routingNumberController.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final localizations = AppLocalizations.of(context)!;
//
//     final steps = [
//       _StepData(
//         progressLabel:
//             localizations.translate('socialBecomeCreatorStepIdentity') ??
//             'Identity Verification',
//         title:
//             localizations.translate('socialBecomeCreatorStepIdentity') ??
//             'Identity Verification',
//         subtitle:
//             localizations.translate('socialBecomeCreatorIdentitySubtitle') ??
//             'Upload any of the following documents',
//         contentType: _StepContentType.upload,
//       ),
//       _StepData(
//         progressLabel:
//             localizations.translate('socialBecomeCreatorStepTax') ??
//             'Tax Information',
//         title:
//             localizations.translate('socialBecomeCreatorStepTax') ??
//             'Tax Information',
//         subtitle:
//             localizations.translate('socialBecomeCreatorIdentitySubtitle') ??
//             'Upload any of the following documents',
//         badge:
//             localizations.translate('socialBecomeCreatorTaxBadge') ??
//             '(Required for earning)',
//         contentType: _StepContentType.upload,
//       ),
//       _StepData(
//         progressLabel:
//             localizations.translate('socialBecomeCreatorStepBank') ??
//             'Bank Account Details',
//         title:
//             localizations.translate('socialBecomeCreatorBankSectionTitle') ??
//             'Add Your Bank Account Details',
//         subtitle:
//             localizations.translate('socialBecomeCreatorBankSectionSubtitle') ??
//             'To receive payments, you’ll need to link your bank account.',
//         contentType: _StepContentType.bankForm,
//       ),
//       _StepData(
//         progressLabel:
//             localizations.translate('socialBecomeCreatorStepBusiness') ??
//             'Business Documents',
//         title:
//             localizations.translate('socialBecomeCreatorStepBusiness') ??
//             'Business Documents',
//         subtitle:
//             localizations.translate('socialBecomeCreatorBusinessSubtitle') ??
//             'For brands or agencies managing creators.',
//         badge:
//             localizations.translate('socialBecomeCreatorBusinessBadge') ??
//             '(If applying as a company or agency)',
//         contentType: _StepContentType.businessDocuments,
//       ),
//     ];
//
//     final safeStepIndex = _currentStep.clamp(0, steps.length - 1).toInt();
//     final currentStepData = steps[safeStepIndex];
//
//     final title =
//         localizations.translate('socialBecomeCreatorTitle') ??
//         'Become an influencer';
//     final selectPlaceholder =
//         localizations.translate('socialBecomeCreatorSelectPlaceholder') ??
//         'Select....';
//     final uploadLabel =
//         localizations.translate('socialBecomeCreatorUploadLabel') ?? 'Upload';
//     final nextLabel =
//         localizations.translate('socialBecomeCreatorNext') ??
//         localizations.translate('commonNext') ??
//         'Next';
//     final createLabel =
//         localizations.translate('socialBecomeCreatorCreate') ?? 'Create';
//     final cancelLabel =
//         localizations.translate('socialBecomeCreatorCancel') ?? 'Cancel';
//
//     final isLastStep = safeStepIndex >= steps.length - 1;
//     final primaryButtonLabel = isLastStep ? createLabel : nextLabel;
//
//     final bankFieldConfigs =
//         <
//           ({
//             TextEditingController controller,
//             String hint,
//             TextInputType keyboard,
//           })
//         >[
//           (
//             controller: _bankNameController,
//             hint:
//                 localizations.translate('socialBecomeCreatorFieldBankName') ??
//                 'Bank name',
//             keyboard: TextInputType.text,
//           ),
//           (
//             controller: _accountNumberController,
//             hint:
//                 localizations.translate(
//                   'socialBecomeCreatorFieldAccountNumber',
//                 ) ??
//                 'Account number',
//             keyboard: TextInputType.number,
//           ),
//           (
//             controller: _accountTypeController,
//             hint:
//                 localizations.translate(
//                   'socialBecomeCreatorFieldAccountType',
//                 ) ??
//                 'Account type (e.g., savings, current...)',
//             keyboard: TextInputType.text,
//           ),
//           (
//             controller: _accountHolderController,
//             hint:
//                 localizations.translate(
//                   'socialBecomeCreatorFieldAccountHolder',
//                 ) ??
//                 'Account holder’s name',
//             keyboard: TextInputType.text,
//           ),
//           (
//             controller: _routingNumberController,
//             hint:
//                 localizations.translate(
//                   'socialBecomeCreatorFieldRoutingNumber',
//                 ) ??
//                 'Routing number',
//             keyboard: TextInputType.number,
//           ),
//         ];
//
//     return Scaffold(
//       backgroundColor: Color(0xff111111),
//       body: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _Header(title: title),
//               SizedBox(height: 28.h),
//               _ProgressStepper(
//                 labels: steps.map((step) => step.progressLabel).toList(),
//                 currentStep: safeStepIndex,
//               ),
//               SizedBox(height: 28.h),
//               Expanded(
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _SectionHeader(
//                         title: currentStepData.title,
//                         subtitle: currentStepData.subtitle,
//                         badge: currentStepData.badge,
//                       ),
//                       SizedBox(height: 14.h),
//                       if (currentStepData.contentType ==
//                           _StepContentType.bankForm)
//                         Column(
//                           children: [
//                             ...List.generate(
//                               bankFieldConfigs.length,
//                               (index) => Padding(
//                                 padding: EdgeInsets.only(
//                                   bottom: index == bankFieldConfigs.length - 1
//                                       ? 0
//                                       : 12.h,
//                                 ),
//                                 child: AppTextField(
//                                   controller:
//                                       bankFieldConfigs[index].controller,
//                                   hintText: bankFieldConfigs[index].hint,
//                                   keyboardType:
//                                       bankFieldConfigs[index].keyboard,
//                                   fillColor: const Color(0xFF2A2A2A),
//                                   borderColor: const Color(0xFF3E3E3E),
//                                   focusedBorderColor: AppColors.dashboardPink,
//                                   textColor: Colors.white,
//                                 ),
//                               ),
//                             ),
//                             if (_bankDetailsError != null)
//                               Padding(
//                                 padding: EdgeInsets.only(top: 8.h),
//                                 child: _ValidationErrorText(
//                                   error: _bankDetailsError!,
//                                 ),
//                               ),
//                           ],
//                         )
//                       else if (currentStepData.contentType ==
//                           _StepContentType.businessDocuments)
//                         Column(
//                           children: [
//                             _BusinessDocumentsUpload(
//                               localizations: localizations,
//                               businessDocuments: _businessDocuments,
//                               onDocumentPicked: (name, file) {
//                                 setState(() {
//                                   _businessDocuments.add((
//                                     name: name,
//                                     file: file,
//                                   ));
//                                   _businessDocumentsError = null;
//                                 });
//                               },
//                             ),
//                             if (_businessDocumentsError != null)
//                               Padding(
//                                 padding: EdgeInsets.only(top: 8.h),
//                                 child: _ValidationErrorText(
//                                   error: _businessDocumentsError!,
//                                 ),
//                               ),
//                           ],
//                         )
//                       else ...[
//                         _SelectField(
//                           placeholder: selectPlaceholder,
//                           selectedValue: safeStepIndex == 0
//                               ? _selectedDocumentType
//                               : safeStepIndex == 1
//                               ? _selectedTaxDocumentType
//                               : null,
//                           onChanged: (value) {
//                             setState(() {
//                               if (safeStepIndex == 0) {
//                                 _selectedDocumentType = value;
//                                 _identityVerificationError =
//                                     null; // Clear error when type is selected
//                               } else if (safeStepIndex == 1) {
//                                 _selectedTaxDocumentType = value;
//                                 _taxInformationError =
//                                     null; // Clear error when type is selected
//                               }
//                             });
//                           },
//                           documentTypes: safeStepIndex == 0
//                               ? [
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypePassport',
//                                       ) ??
//                                       'Passport',
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypeDriversLicense',
//                                       ) ??
//                                       'Driver\'s License',
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypeNationalId',
//                                       ) ??
//                                       'National ID',
//                                 ]
//                               : safeStepIndex == 1
//                               ? [
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypeTin',
//                                       ) ??
//                                       'Tax Identification Number (TIN)',
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypeSsn',
//                                       ) ??
//                                       'Social Security Number (SSN)',
//                                   'GST',
//                                 ]
//                               : [
//                                   localizations.translate(
//                                         'socialBecomeCreatorDocTypeBusinessLicense',
//                                       ) ??
//                                       'Business License',
//                                 ],
//                         ),
//                         SizedBox(height: 18.h),
//                         _UploadPlaceholder(
//                           label: uploadLabel,
//                           imageFile: safeStepIndex == 0
//                               ? _identityVerificationImage
//                               : safeStepIndex == 1
//                               ? _taxInformationImage
//                               : null,
//                           onTap: () => _pickImage(safeStepIndex),
//                         ),
//                         if (safeStepIndex == 0 &&
//                             _identityVerificationError != null)
//                           Padding(
//                             padding: EdgeInsets.only(top: 8.h),
//                             child: _ValidationErrorText(
//                               error: _identityVerificationError!,
//                             ),
//                           )
//                         else if (safeStepIndex == 1 &&
//                             _taxInformationError != null)
//                           Padding(
//                             padding: EdgeInsets.only(top: 8.h),
//                             child: _ValidationErrorText(
//                               error: _taxInformationError!,
//                             ),
//                           ),
//                       ],
//                       SizedBox(height: 30.h),
//                     ],
//                   ),
//                 ),
//               ),
//               _PrimaryActionButton(
//                 label: primaryButtonLabel,
//                 isLoading: _isSubmitting,
//                 onTap: () async {
//                   // If on last step, submit the application (call API)
//                   if (safeStepIndex >= steps.length - 1) {
//                     await _submitApplication();
//                     return;
//                   }
//
//                   // Validate current step before proceeding to next step
//                   if (!_validateCurrentStep(safeStepIndex)) {
//                     return;
//                   }
//
//                   setState(() {
//                     _currentStep = safeStepIndex + 1;
//                     // Clear validation errors when moving to next step
//                     // DO NOT clear selected values - they are needed for final submission
//                     _identityVerificationError = null;
//                     _taxInformationError = null;
//                     _bankDetailsError = null;
//                     _businessDocumentsError = null;
//                   });
//                 },
//               ),
//               SizedBox(height: 16.h),
//               _SecondaryActionButton(
//                 label: cancelLabel,
//                 onTap: () => context.pop(),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   bool _validateCurrentStep(int stepIndex) {
//     switch (stepIndex) {
//       case 0: // Identity Verification
//         if (_selectedDocumentType == null) {
//           setState(() {
//             _identityVerificationError = 'Please select a document type';
//           });
//           return false;
//         }
//         if (_identityVerificationImage == null) {
//           setState(() {
//             _identityVerificationError =
//                 'Please upload an identity verification document';
//           });
//           return false;
//         }
//         setState(() {
//           _identityVerificationError = null;
//         });
//         return true;
//
//       case 1: // Tax Information
//         if (_selectedTaxDocumentType == null) {
//           setState(() {
//             _taxInformationError = 'Please select a tax document type';
//           });
//           return false;
//         }
//         if (_taxInformationImage == null) {
//           setState(() {
//             _taxInformationError = 'Please upload a tax information document';
//           });
//           return false;
//         }
//         setState(() {
//           _taxInformationError = null;
//         });
//         return true;
//
//       case 2: // Bank Account Details
//         final errors = <String>[];
//         if (_bankNameController.text.trim().isEmpty) {
//           errors.add('Bank name is required');
//         }
//         if (_accountNumberController.text.trim().isEmpty) {
//           errors.add('Account number is required');
//         }
//         if (_accountHolderController.text.trim().isEmpty) {
//           errors.add('Account holder name is required');
//         }
//         if (_accountTypeController.text.trim().isEmpty) {
//           errors.add('Account type is required');
//         }
//         if (_routingNumberController.text.trim().isEmpty) {
//           errors.add('Routing number is required');
//         }
//
//         if (errors.isNotEmpty) {
//           setState(() {
//             _bankDetailsError = errors.join('\n');
//           });
//           return false;
//         }
//         setState(() {
//           _bankDetailsError = null;
//         });
//         return true;
//
//       case 3: // Business Documents (optional)
//         // Business documents are optional, so always return true
//         setState(() {
//           _businessDocumentsError = null;
//         });
//         return true;
//
//       default:
//         return true;
//     }
//   }
//
//   Future<void> _pickImage(int stepIndex) async {
//     final source = await showModalBottomSheet<ImageSource>(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => const _UploadFromBottomSheet(),
//     );
//
//     if (source != null) {
//       try {
//         final XFile? image = await _imagePicker.pickImage(
//           source: source,
//           imageQuality: 85,
//         );
//
//         if (image != null && mounted) {
//           setState(() {
//             if (stepIndex == 0) {
//               _identityVerificationImage = File(image.path);
//               _identityVerificationError =
//                   null; // Clear error when image is selected
//             } else if (stepIndex == 1) {
//               _taxInformationImage = File(image.path);
//               _taxInformationError = null; // Clear error when image is selected
//             }
//           });
//         }
//       } catch (e) {
//         // Error handled by interceptor
//       }
//     }
//   }
//
//   Future<void> _submitApplication() async {
//     // Validate all steps before submission
//     bool isValid = true;
//     int firstFailedStep = -1;
//
//     // Validate step 0: Identity Verification
//     if (!_validateCurrentStep(0)) {
//       isValid = false;
//       if (firstFailedStep == -1) {
//         firstFailedStep = 0;
//       }
//     }
//
//     // Validate step 1: Tax Information
//     if (isValid && !_validateCurrentStep(1)) {
//       isValid = false;
//       if (firstFailedStep == -1) {
//         firstFailedStep = 1;
//       }
//     }
//
//     // Validate step 2: Bank Details
//     if (isValid && !_validateCurrentStep(2)) {
//       isValid = false;
//       if (firstFailedStep == -1) {
//         firstFailedStep = 2;
//       }
//     }
//
//     // If validation failed, navigate to first failed step
//     if (!isValid && firstFailedStep != -1) {
//       setState(() {
//         _currentStep = firstFailedStep;
//       });
//       return;
//     }
//
//     setState(() {
//       _isSubmitting = true;
//     });
//
//     try {
//       // Get user ID
//       final userIdString = await TokenStorage.getUserId();
//       if (userIdString == null) {
//         if (mounted) {
//           setState(() {
//             _isSubmitting = false;
//           });
//         }
//         return;
//       }
//       final userId = int.tryParse(userIdString) ?? 1;
//
//       // Upload identity verification image
//       final identityUploadResult = await _uploadFile(
//         _identityVerificationImage!.path,
//       );
//       final identityImageUrl = identityUploadResult.fold(
//         (failure) => null,
//         (uploadedFile) => uploadedFile.location.isNotEmpty
//             ? uploadedFile.location
//             : uploadedFile.url,
//       );
//
//       if (identityImageUrl == null) {
//         if (mounted) {
//           setState(() {
//             _isSubmitting = false;
//           });
//         }
//         return;
//       }
//
//       // Upload tax information image
//       final taxUploadResult = await _uploadFile(_taxInformationImage!.path);
//       final taxImageUrl = taxUploadResult.fold(
//         (failure) => null,
//         (uploadedFile) => uploadedFile.location.isNotEmpty
//             ? uploadedFile.location
//             : uploadedFile.url,
//       );
//
//       if (taxImageUrl == null) {
//         if (mounted) {
//           setState(() {
//             _isSubmitting = false;
//           });
//         }
//         return;
//       }
//
//       // Upload business documents
//       final List<BusinessDocument> businessDocs = [];
//       for (final doc in _businessDocuments) {
//         final uploadResult = await _uploadFile(doc.file.path);
//         final docUrl = uploadResult.fold(
//           (failure) => null,
//           (uploadedFile) => uploadedFile.location.isNotEmpty
//               ? uploadedFile.location
//               : uploadedFile.url,
//         );
//
//         if (docUrl != null) {
//           businessDocs.add(BusinessDocument(name: doc.name, image: docUrl));
//         }
//       }
//
//       // Map document types to API format
//       String idVerificationType = _selectedDocumentType!;
//       // Map to API format if needed
//       if (idVerificationType == 'Driver\'s License') {
//         idVerificationType = 'Drivers License';
//       }
//
//       // Use selected tax document type
//       String taxInformationType = _selectedTaxDocumentType!;
//
//       // Create application
//       final application = InfluencerApplication(
//         userId: userId,
//         idVerificationType: idVerificationType,
//         verificationIdImage: identityImageUrl,
//         taxInformationType: taxInformationType,
//         taxImage: taxImageUrl,
//         bankId: 1, // Default, should be created/retrieved from bank API
//         businessDocuments: businessDocs,
//         emozi: '😊',
//         status: true,
//       );
//
//       // Submit application - Call the API
//       final result = await _createInfluencer(application);
//
//       if (mounted) {
//         setState(() {
//           _isSubmitting = false;
//         });
//
//         result.fold(
//           (failure) {
//             // Error is handled by interceptor
//             // The error interceptor will show a snackbar with the error message
//           },
//           (response) {
//             if (response.success) {
//               // Show success dialog
//               _showCompletionDialog();
//             } else {
//               // Show error if response is not successful
//               // Error message should be in response.message
//               // This case should be rare as the interceptor handles most errors
//             }
//           },
//         );
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() {
//           _isSubmitting = false;
//         });
//       }
//     }
//   }
//
//   void _showCompletionDialog() {
//     final localizations = AppLocalizations.of(context)!;
//
//     final message =
//         localizations.translate('socialBecomeCreatorDoneMessage') ??
//         'You has been successfully created your Influencer account.';
//
//     showDialog<void>(
//       context: context,
//       barrierDismissible: true,
//       barrierColor: Colors.black.withOpacity(0.5),
//       builder: (ctx) {
//         // Auto-close after 3 seconds
//         Timer(const Duration(seconds: 3), () {
//           if (ctx.mounted) {
//             Navigator.of(ctx).pop();
//           }
//         });
//
//         return GestureDetector(
//           onTap: () => Navigator.of(ctx).pop(),
//           child: Material(
//             color: Colors.transparent,
//             child: Center(
//               child: GestureDetector(
//                 onTap: () {}, // Prevent closing when tapping the dialog itself
//                 child: Container(
//                   width: 300.w,
//                   height: 250.h,
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(20.r),
//                     gradient: const LinearGradient(
//                       begin: Alignment.topCenter,
//                       end: Alignment.bottomCenter,
//                       colors: [Color(0xFF18C964), Color(0xFF11A85C)],
//                     ),
//                   ),
//                   child: Stack(
//                     alignment: Alignment.topCenter,
//                     children: [
//                       Positioned(
//                         top: 12.h,
//                         child: Image.asset(
//                           'assets/images/dialogs/creator_success_check_3d.png',
//                           width: 150.w,
//                           height: 150.w,
//                           fit: BoxFit.contain,
//                         ),
//                       ),
//                       Positioned(
//                         left: 10.w,
//                         right: 10.w,
//                         bottom: 30.h,
//                         child: Container(
//                           width: double.infinity,
//                           alignment: Alignment.center,
//                           child: Text(
//                             message,
//                             textAlign: TextAlign.center,
//                             maxLines: 3,
//                             overflow: TextOverflow.ellipsis,
//                             style: AppTypography.h4.copyWith(
//                               fontSize: 18.sp,
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                               shadows: [
//                                 Shadow(
//                                   color: Colors.black.withOpacity(0.25),
//                                   offset: Offset(0, 4.h),
//                                   blurRadius: 4.r,
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     ).then((_) async {
//       if (!mounted) return;
//       // Save influencer status when flow is completed
//       await InfluencerStorage.setInfluencerStatus(true);
//       if (!mounted) return;
//       context.pop(true); // Return true to indicate completion
//     });
//   }
// }
//
// class _Header extends StatelessWidget {
//   const _Header({required this.title});
//
//   final String title;
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       children: [
//         GestureDetector(
//           onTap: () => context.pop(),
//           child: Container(
//             height: 40.w,
//             width: 40.w,
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.25),
//               borderRadius: BorderRadius.circular(1000.r),
//             ),
//             child: Icon(
//               Icons.arrow_back_ios_new_rounded,
//               color: Colors.white,
//               size: 18.w,
//             ),
//           ),
//         ),
//         SizedBox(width: 12.w),
//         Expanded(
//           child: Text(
//             title,
//             style: AppTypography.h4.copyWith(
//               fontSize: 18.sp,
//               color: Colors.white,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _ProgressStepper extends StatelessWidget {
//   const _ProgressStepper({required this.labels, required this.currentStep});
//
//   final List<String> labels;
//   final int currentStep;
//
//   @override
//   Widget build(BuildContext context) {
//     final progress = labels.isEmpty
//         ? 0.0
//         : (currentStep + 1).clamp(0, labels.length) / labels.length;
//
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.circular(16.r),
//       ),
//       child: Column(
//         children: [
//           SizedBox(
//             height: 30.h,
//             child: Stack(
//               alignment: Alignment.centerLeft,
//               children: [
//                 Container(
//                   height: 16.h,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFD9D9D9),
//                     borderRadius: BorderRadius.circular(16.r),
//                   ),
//                 ),
//                 FractionallySizedBox(
//                   widthFactor: progress.clamp(0, 1),
//                   child: Container(
//                     height: 16.h,
//                     decoration: BoxDecoration(
//                       gradient: const LinearGradient(
//                         colors: [
//                           AppColors.dashboardPink,
//                           AppColors.dashboardOrange,
//                         ],
//                       ),
//                       borderRadius: BorderRadius.circular(64.r),
//                     ),
//                   ),
//                 ),
//                 Positioned.fill(
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceAround,
//                     children: List.generate(
//                       labels.length,
//                       (index) => Container(
//                         height: 6.w,
//                         width: 6.w,
//                         decoration: BoxDecoration(
//                           color: index <= currentStep
//                               ? Colors.white
//                               : const Color(0xFFFF4A7C),
//                           shape: BoxShape.circle,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           SizedBox(height: 12.h),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: List.generate(
//               labels.length,
//               (index) => SizedBox(
//                 width: 70.w,
//                 child: Text(
//                   labels[index],
//                   textAlign: TextAlign.center,
//                   style: AppTypography.bodySmall.copyWith(
//                     fontSize: 9.sp,
//                     color: index <= currentStep
//                         ? Colors.white
//                         : const Color(0xFFA4A4A4),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SectionHeader extends StatelessWidget {
//   const _SectionHeader({
//     required this.title,
//     required this.subtitle,
//     this.badge,
//   });
//
//   final String title;
//   final String subtitle;
//   final String? badge;
//
//   @override
//   Widget build(BuildContext context) {
//     final titleStyle = AppTypography.bodyLarge.copyWith(
//       fontSize: 14.sp,
//       color: Colors.white,
//       fontWeight: FontWeight.w600,
//     );
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: title,
//             style: titleStyle,
//             children: badge == null
//                 ? null
//                 : [
//                     TextSpan(
//                       text: ' ${badge!}',
//                       style: AppTypography.bodySmall.copyWith(
//                         fontSize: 9.sp,
//                         color: Colors.white,
//                         fontWeight: FontWeight.w400,
//                       ),
//                     ),
//                   ],
//           ),
//         ),
//         SizedBox(height: 4.h),
//         Text(
//           subtitle,
//           style: AppTypography.bodySmall.copyWith(
//             fontSize: 9.sp,
//             color: Colors.white,
//           ),
//         ),
//       ],
//     );
//   }
// }
//
// class _SelectField extends StatefulWidget {
//   const _SelectField({
//     required this.placeholder,
//     this.selectedValue,
//     this.onChanged,
//     this.documentTypes,
//   });
//
//   final String placeholder;
//   final String? selectedValue;
//   final ValueChanged<String>? onChanged;
//   final List<String>? documentTypes;
//
//   @override
//   State<_SelectField> createState() => _SelectFieldState();
// }
//
// class _SelectFieldState extends State<_SelectField> {
//   bool _isOpen = false;
//
//   void _toggleDropdown() {
//     setState(() {
//       _isOpen = !_isOpen;
//     });
//   }
//
//   void _selectOption(String value) {
//     widget.onChanged?.call(value);
//     setState(() {
//       _isOpen = false;
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     if (widget.documentTypes == null || widget.documentTypes!.isEmpty) {
//       return Container(
//         height: 48.h,
//         padding: EdgeInsets.symmetric(horizontal: 16.w),
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(14.r),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 widget.placeholder,
//                 style: AppTypography.bodyMedium.copyWith(
//                   fontSize: 16.sp,
//                   color: const Color(0xFFA4A4A4),
//                 ),
//               ),
//             ),
//             Icon(
//               Icons.keyboard_arrow_down_rounded,
//               color: Colors.white,
//               size: 24.w,
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       mainAxisSize: MainAxisSize.min,
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         // Input field
//         GestureDetector(
//           onTap: _toggleDropdown,
//           child: Container(
//             height: 48.h,
//             padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
//             decoration: BoxDecoration(
//               color: const Color(0xFF2A2A2A),
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(14.r),
//                 topRight: Radius.circular(14.r),
//                 bottomLeft: _isOpen ? Radius.zero : Radius.circular(14.r),
//                 bottomRight: _isOpen ? Radius.zero : Radius.circular(14.r),
//               ),
//             ),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: Text(
//                     widget.selectedValue ?? widget.placeholder,
//                     style: AppTypography.bodyMedium.copyWith(
//                       fontSize: 16.sp,
//                       color: widget.selectedValue != null
//                           ? Colors.white
//                           : const Color(0xFFA4A4A4),
//                     ),
//                   ),
//                 ),
//                 Transform.rotate(
//                   angle: _isOpen ? 3.14159 : 0, // 180 degrees when open
//                   child: Icon(
//                     Icons.keyboard_arrow_down_rounded,
//                     color: Colors.white,
//                     size: 24.w,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//         // Dropdown list
//         if (_isOpen)
//           Container(
//             width: double.infinity,
//             decoration: BoxDecoration(
//               color: const Color(0xFF2A2A2A),
//               borderRadius: BorderRadius.only(
//                 bottomLeft: Radius.circular(14.r),
//                 bottomRight: Radius.circular(14.r),
//               ),
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Separator line
//                 Container(height: 1.w, color: Colors.white.withOpacity(0.1)),
//                 // Options
//                 ...widget.documentTypes!.map(
//                   (type) => GestureDetector(
//                     onTap: () => _selectOption(type),
//                     child: Container(
//                       width: double.infinity,
//                       padding: EdgeInsets.symmetric(
//                         horizontal: 16.w,
//                         vertical: 10.h,
//                       ),
//                       child: Text(
//                         type,
//                         style: AppTypography.bodyMedium.copyWith(
//                           fontSize: 16.sp,
//                           color: const Color(0xFFA4A4A4),
//                           fontWeight: FontWeight.w400,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//       ],
//     );
//   }
// }
//
// class _UploadPlaceholder extends StatelessWidget {
//   const _UploadPlaceholder({required this.label, this.imageFile, this.onTap});
//
//   final String label;
//   final File? imageFile;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         height: 150.h,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(14.r),
//           border: Border.all(color: const Color(0xFF3E3E3E)),
//         ),
//         child: imageFile != null
//             ? ClipRRect(
//                 borderRadius: BorderRadius.circular(14.r),
//                 child: Image.file(
//                   imageFile!,
//                   fit: BoxFit.cover,
//                   width: double.infinity,
//                   height: 150.h,
//                 ),
//               )
//             : Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(
//                     Icons.image_outlined,
//                     color: Colors.white.withOpacity(0.6),
//                     size: 36.w,
//                   ),
//                   SizedBox(height: 8.h),
//                   Text(
//                     label,
//                     style: AppTypography.bodySmall.copyWith(
//                       fontSize: 12.sp,
//                       color: Colors.white.withOpacity(0.6),
//                     ),
//                   ),
//                 ],
//               ),
//       ),
//     );
//   }
// }
//
// class _PrimaryActionButton extends StatelessWidget {
//   const _PrimaryActionButton({
//     required this.label,
//     this.onTap,
//     this.isLoading = false,
//   });
//
//   final String label;
//   final VoidCallback? onTap;
//   final bool isLoading;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: isLoading ? null : onTap,
//       child: Container(
//         height: 50.h,
//         decoration: BoxDecoration(
//           gradient: isLoading
//               ? null
//               : const LinearGradient(
//                   colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
//                 ),
//           color: isLoading ? Colors.grey : null,
//           borderRadius: BorderRadius.circular(14.r),
//         ),
//         alignment: Alignment.center,
//         child: isLoading
//             ? SizedBox(
//                 width: 24.w,
//                 height: 24.w,
//                 child: ThemedLoader(useLightColor: true, strokeWidth: 2),
//               )
//             : Text(
//                 label,
//                 style: AppTypography.h1.copyWith(
//                   fontSize: 18.sp,
//                   fontWeight: FontWeight.bold,
//                   color: Colors.white,
//                 ),
//               ),
//       ),
//     );
//   }
// }
//
// class _SecondaryActionButton extends StatelessWidget {
//   const _SecondaryActionButton({required this.label, this.onTap});
//
//   final String label;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: SizedBox(
//         height: 40.h,
//         child: Center(
//           child: Text(
//             label,
//             style: AppTypography.bodyMedium.copyWith(
//               fontSize: 15.sp,
//               color: Colors.white.withOpacity(0.56),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _BusinessDocumentsUpload extends StatelessWidget {
//   const _BusinessDocumentsUpload({
//     required this.localizations,
//     required this.businessDocuments,
//     required this.onDocumentPicked,
//   });
//
//   final AppLocalizations localizations;
//   final List<({String name, File file})> businessDocuments;
//   final void Function(String name, File file) onDocumentPicked;
//
//   @override
//   Widget build(BuildContext context) {
//     final documents = [
//       localizations.translate('socialBecomeCreatorBusinessDocRegistration') ??
//           'Business registration certificate',
//       localizations.translate('socialBecomeCreatorBusinessDocTax') ??
//           'Tax registration certificate',
//       localizations.translate('socialBecomeCreatorBusinessDocAddress') ??
//           'Proof of business address',
//     ];
//
//     return Column(
//       children: List.generate(documents.length, (index) {
//         final docName = documents[index];
//         final existingDoc = businessDocuments.firstWhere(
//           (doc) => doc.name == docName,
//           orElse: () => (name: '', file: File('')),
//         );
//
//         return Padding(
//           padding: EdgeInsets.only(
//             bottom: index == documents.length - 1 ? 0 : 10.h,
//           ),
//           child: _BusinessDocumentUploadPlaceholder(
//             label: docName,
//             imageFile: existingDoc.name.isNotEmpty ? existingDoc.file : null,
//             onTap: () => _pickBusinessDocument(context, docName),
//           ),
//         );
//       }),
//     );
//   }
//
//   Future<void> _pickBusinessDocument(
//     BuildContext context,
//     String documentName,
//   ) async {
//     final source = await showModalBottomSheet<ImageSource>(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (ctx) => const _UploadFromBottomSheet(),
//     );
//
//     if (source != null) {
//       try {
//         final ImagePicker picker = ImagePicker();
//         final XFile? image = await picker.pickImage(
//           source: source,
//           imageQuality: 85,
//         );
//
//         if (image != null) {
//           onDocumentPicked(documentName, File(image.path));
//         }
//       } catch (e) {
//         // Error handled by interceptor
//       }
//     }
//   }
// }
//
// class _BusinessDocumentUploadPlaceholder extends StatelessWidget {
//   const _BusinessDocumentUploadPlaceholder({
//     required this.label,
//     this.imageFile,
//     this.onTap,
//   });
//
//   final String label;
//   final File? imageFile;
//   final VoidCallback? onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         height: 136.h,
//         width: double.infinity,
//         decoration: BoxDecoration(
//           color: const Color(0xFF2A2A2A),
//           borderRadius: BorderRadius.circular(10.r),
//         ),
//         child: Stack(
//           children: [
//             // Dashed border using CustomPaint
//             if (imageFile == null)
//               CustomPaint(
//                 size: Size(double.infinity, 136.h),
//                 painter: _DashedBorderPainter(
//                   color: const Color(0xFF3E3E3E),
//                   borderRadius: 10.r,
//                 ),
//               ),
//             // Image or content
//             if (imageFile != null)
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(10.r),
//                 child: Image.file(
//                   imageFile!,
//                   fit: BoxFit.cover,
//                   width: double.infinity,
//                   height: 136.h,
//                 ),
//               )
//             else
//               Center(
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     Icon(
//                       Icons.image_outlined,
//                       color: Colors.white.withOpacity(0.6),
//                       size: 36.w,
//                     ),
//                     SizedBox(height: 8.h),
//                     Text(
//                       label,
//                       style: AppTypography.bodySmall.copyWith(
//                         fontSize: 12.sp,
//                         color: const Color(0xFFA4A4A4),
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ],
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
//
// class _DashedBorderPainter extends CustomPainter {
//   _DashedBorderPainter({required this.color, required this.borderRadius});
//
//   final Color color;
//   final double borderRadius;
//   final double dashWidth = 5.w;
//   final double dashSpace = 3.w;
//
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = color
//       ..strokeWidth = 1.w
//       ..style = PaintingStyle.stroke;
//
//     final path = Path()
//       ..addRRect(
//         RRect.fromRectAndRadius(
//           Rect.fromLTWH(0, 0, size.width, size.height),
//           Radius.circular(borderRadius),
//         ),
//       );
//
//     // Draw dashed border
//     final pathMetrics = path.computeMetrics();
//     for (final pathMetric in pathMetrics) {
//       double distance = 0;
//       while (distance < pathMetric.length) {
//         final extractPath = pathMetric.extractPath(
//           distance,
//           (distance + dashWidth).clamp(0, pathMetric.length),
//         );
//         canvas.drawPath(extractPath, paint);
//         distance += dashWidth + dashSpace;
//       }
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
//
// class _StepData {
//   const _StepData({
//     required this.progressLabel,
//     required this.title,
//     required this.subtitle,
//     required this.contentType,
//     this.badge,
//   });
//
//   final String progressLabel;
//   final String title;
//   final String subtitle;
//   final String? badge;
//   final _StepContentType contentType;
// }
//
// enum _StepContentType { upload, bankForm, businessDocuments }
//
// class _ValidationErrorText extends StatelessWidget {
//   const _ValidationErrorText({required this.error});
//
//   final String error;
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
//       decoration: BoxDecoration(
//         color: Colors.red.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8.r),
//         border: Border.all(color: Colors.red.withOpacity(0.3)),
//       ),
//       child: Text(
//         error,
//         style: AppTypography.bodySmall.copyWith(
//           fontSize: 12.sp,
//           color: Colors.red.shade300,
//         ),
//       ),
//     );
//   }
// }
//
// class _UploadFromBottomSheet extends StatelessWidget {
//   const _UploadFromBottomSheet();
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         color: const Color(0xFF2A2A2A),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(20.r),
//           topRight: Radius.circular(20.r),
//         ),
//       ),
//       child: SafeArea(
//         child: Padding(
//           padding: EdgeInsets.symmetric(vertical: 20.h),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _OptionTile(
//                 icon: Icons.photo_library,
//                 title: 'Gallery',
//                 onTap: () => Navigator.of(context).pop(ImageSource.gallery),
//               ),
//               _OptionTile(
//                 icon: Icons.camera_alt,
//                 title: 'Camera',
//                 onTap: () => Navigator.of(context).pop(ImageSource.camera),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class _OptionTile extends StatelessWidget {
//   const _OptionTile({
//     required this.icon,
//     required this.title,
//     required this.onTap,
//   });
//
//   final IconData icon;
//   final String title;
//   final VoidCallback onTap;
//
//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       leading: Icon(icon, color: Colors.white, size: 24.w),
//       title: Text(
//         title,
//         style: AppTypography.bodyMedium.copyWith(
//           fontSize: 16.sp,
//           color: Colors.white,
//         ),
//       ),
//       onTap: onTap,
//     );
//   }
// }

import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mr_amani_customer_app/core/di/injection_container.dart';
import 'package:mr_amani_customer_app/core/utils/influencer_storage.dart';
import 'package:mr_amani_customer_app/core/utils/token_storage.dart';
import 'package:mr_amani_customer_app/features/file_upload/domain/usecases/upload_file.dart';
import 'package:mr_amani_customer_app/features/influencer/domain/entities/influencer_application.dart';
import 'package:mr_amani_customer_app/features/influencer/domain/usecases/create_influencer.dart';

import '../../../../localization/app_localizations.dart';
import '../../../../themes/app_colors.dart';
import '../../../../themes/app_typography.dart';
import '../../../../widgets/inputs/app_text_field.dart';

class BecomeInfluencerPage extends StatefulWidget {
  const BecomeInfluencerPage({super.key});

  @override
  State<BecomeInfluencerPage> createState() => _BecomeInfluencerPageState();
}

class _BecomeInfluencerPageState extends State<BecomeInfluencerPage> {
  int _currentStep = 0;
  final TextEditingController _bankNameController = TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _accountTypeController = TextEditingController();
  final TextEditingController _accountHolderController =
      TextEditingController();
  final TextEditingController _routingNumberController =
      TextEditingController();
  String? _selectedDocumentType;
  String? _selectedTaxDocumentType;

  // Image picker
  final ImagePicker _imagePicker = ImagePicker();

  // Selected images for each step
  File? _identityVerificationImage;
  File? _taxInformationImage;
  final List<({String name, File file})> _businessDocuments = [];

  // Loading state
  bool _isSubmitting = false;

  // Validation error messages
  String? _identityDocumentTypeError;
  String? _identityUploadError;
  String? _taxDocumentTypeError;
  String? _taxUploadError;
  final Map<String, String> _bankFieldErrors = {};
  final Set<String> _businessDocumentValidationErrors = {};

  // Use cases
  final CreateInfluencer _createInfluencer = sl<CreateInfluencer>();
  final UploadFile _uploadFile = sl<UploadFile>();

  @override
  void initState() {
    super.initState();
    _listenBankField('bankName', _bankNameController);
    _listenBankField('accountNumber', _accountNumberController);
    _listenBankField('accountType', _accountTypeController);
    _listenBankField('accountHolder', _accountHolderController);
    _listenBankField('routingNumber', _routingNumberController);
  }

  void _listenBankField(String fieldKey, TextEditingController controller) {
    controller.addListener(() {
      if (_bankFieldErrors.containsKey(fieldKey) &&
          controller.text.trim().isNotEmpty) {
        setState(() {
          _bankFieldErrors.remove(fieldKey);
        });
      }
    });
  }

  @override
  void dispose() {
    _bankNameController.dispose();
    _accountNumberController.dispose();
    _accountTypeController.dispose();
    _accountHolderController.dispose();
    _routingNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    final steps = [
      _StepData(
        progressLabel:
            localizations.translate('socialBecomeCreatorStepIdentity') ??
            'Identity Verification',
        title:
            localizations.translate('socialBecomeCreatorStepIdentity') ??
            'Identity Verification',
        subtitle:
            localizations.translate('socialBecomeCreatorIdentitySubtitle') ??
            'Upload any of the following documents',
        contentType: _StepContentType.upload,
      ),
      _StepData(
        progressLabel:
            localizations.translate('socialBecomeCreatorStepTax') ??
            'Tax Information',
        title:
            localizations.translate('socialBecomeCreatorStepTax') ??
            'Tax Information',
        subtitle:
            localizations.translate('socialBecomeCreatorIdentitySubtitle') ??
            'Upload any of the following documents',
        badge:
            localizations.translate('socialBecomeCreatorTaxBadge') ??
            '(Required for earning)',
        contentType: _StepContentType.upload,
      ),
      _StepData(
        progressLabel:
            localizations.translate('socialBecomeCreatorStepBank') ??
            'Bank Account Details',
        title:
            localizations.translate('socialBecomeCreatorBankSectionTitle') ??
            'Add Your Bank Account Details',
        subtitle:
            localizations.translate('socialBecomeCreatorBankSectionSubtitle') ??
            'To receive payments, you’ll need to link your bank account.',
        contentType: _StepContentType.bankForm,
      ),
      _StepData(
        progressLabel:
            localizations.translate('socialBecomeCreatorStepBusiness') ??
            'Business Documents',
        title:
            localizations.translate('socialBecomeCreatorStepBusiness') ??
            'Business Documents',
        subtitle:
            localizations.translate('socialBecomeCreatorBusinessSubtitle') ??
            'For brands or agencies managing creators.',
        badge:
            localizations.translate('socialBecomeCreatorBusinessBadge') ??
            '(If applying as a company or agency)',
        contentType: _StepContentType.businessDocuments,
      ),
    ];

    final safeStepIndex = _currentStep.clamp(0, steps.length - 1).toInt();
    final currentStepData = steps[safeStepIndex];

    final title =
        localizations.translate('socialBecomeCreatorTitle') ??
        'Become an influencer';
    final selectPlaceholder =
        localizations.translate('socialBecomeCreatorSelectPlaceholder') ??
        'Select....';
    final uploadLabel =
        localizations.translate('socialBecomeCreatorUploadLabel') ?? 'Upload';
    final nextLabel =
        localizations.translate('socialBecomeCreatorNext') ??
        localizations.translate('commonNext') ??
        'Next';
    final createLabel =
        localizations.translate('socialBecomeCreatorCreate') ?? 'Create';
    final cancelLabel =
        localizations.translate('socialBecomeCreatorCancel') ?? 'Cancel';

    final isLastStep = safeStepIndex >= steps.length - 1;
    final primaryButtonLabel = isLastStep ? createLabel : nextLabel;

    final bankFieldConfigs =
        <
          ({
            TextEditingController controller,
            String hint,
            TextInputType keyboard,
            String fieldKey,
          })
        >[
          (
            controller: _bankNameController,
            hint:
                localizations.translate('socialBecomeCreatorFieldBankName') ??
                'Bank name',
            keyboard: TextInputType.text,
            fieldKey: 'bankName',
          ),
          (
            controller: _accountNumberController,
            hint:
                localizations.translate(
                  'socialBecomeCreatorFieldAccountNumber',
                ) ??
                'Account number',
            keyboard: TextInputType.number,
            fieldKey: 'accountNumber',
          ),
          (
            controller: _accountTypeController,
            hint:
                localizations.translate(
                  'socialBecomeCreatorFieldAccountType',
                ) ??
                'Account type (e.g., savings, current...)',
            keyboard: TextInputType.text,
            fieldKey: 'accountType',
          ),
          (
            controller: _accountHolderController,
            hint:
                localizations.translate(
                  'socialBecomeCreatorFieldAccountHolder',
                ) ??
                'Account holder’s name',
            keyboard: TextInputType.text,
            fieldKey: 'accountHolder',
          ),
          (
            controller: _routingNumberController,
            hint:
                localizations.translate(
                  'socialBecomeCreatorFieldRoutingNumber',
                ) ??
                'Routing number',
            keyboard: TextInputType.number,
            fieldKey: 'routingNumber',
          ),
        ];

    return Scaffold(
      backgroundColor: Color(0xff111111),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.w, 20.h, 20.w, 24.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Header(title: title),
              SizedBox(height: 28.h),
              _ProgressStepper(
                labels: steps.map((step) => step.progressLabel).toList(),
                currentStep: safeStepIndex,
              ),
              SizedBox(height: 28.h),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionHeader(
                        title: currentStepData.title,
                        subtitle: currentStepData.subtitle,
                        badge: currentStepData.badge,
                      ),
                      SizedBox(height: 14.h),
                      if (currentStepData.contentType ==
                          _StepContentType.bankForm)
                        Column(
                          children: [
                            ...List.generate(bankFieldConfigs.length, (index) {
                              final field = bankFieldConfigs[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: index == bankFieldConfigs.length - 1
                                      ? 0
                                      : 12.h,
                                ),
                                child: AppTextField(
                                  controller: field.controller,
                                  hintText: field.hint,
                                  keyboardType: field.keyboard,
                                  errorText: _bankFieldErrors[field.fieldKey],
                                  fillColor: const Color(0xFF2A2A2A),
                                  borderColor: const Color(0xFF3E3E3E),
                                  focusedBorderColor: AppColors.dashboardPink,
                                  textColor: Colors.white,
                                ),
                              );
                            }),
                          ],
                        )
                      else if (currentStepData.contentType ==
                          _StepContentType.businessDocuments)
                        Column(
                          children: [
                            _BusinessDocumentsUpload(
                              localizations: localizations,
                              businessDocuments: _businessDocuments,
                              validationErrors:
                                  _businessDocumentValidationErrors,
                              onDocumentPicked: (name, file) {
                                setState(() {
                                  _businessDocuments.removeWhere(
                                    (doc) => doc.name == name,
                                  );
                                  _businessDocuments.add((
                                    name: name,
                                    file: file,
                                  ));
                                  _businessDocumentValidationErrors.remove(
                                    name,
                                  );
                                });
                              },
                            ),
                          ],
                        )
                      else ...[
                        _SelectField(
                          placeholder: selectPlaceholder,
                          selectedValue: safeStepIndex == 0
                              ? _selectedDocumentType
                              : safeStepIndex == 1
                              ? _selectedTaxDocumentType
                              : null,
                          hasError: safeStepIndex == 0
                              ? _identityDocumentTypeError != null
                              : safeStepIndex == 1
                              ? _taxDocumentTypeError != null
                              : false,
                          onChanged: (value) {
                            setState(() {
                              if (safeStepIndex == 0) {
                                _selectedDocumentType = value;
                                _identityDocumentTypeError = null;
                              } else if (safeStepIndex == 1) {
                                _selectedTaxDocumentType = value;
                                _taxDocumentTypeError = null;
                              }
                            });
                          },
                          documentTypes: safeStepIndex == 0
                              ? [
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypePassport',
                                      ) ??
                                      'Passport',
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypeDriversLicense',
                                      ) ??
                                      'Driver\'s License',
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypeNationalId',
                                      ) ??
                                      'National ID',
                                ]
                              : safeStepIndex == 1
                              ? [
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypeTin',
                                      ) ??
                                      'Tax Identification Number (TIN)',
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypeSsn',
                                      ) ??
                                      'Social Security Number (SSN)',
                                  'GST',
                                ]
                              : [
                                  localizations.translate(
                                        'socialBecomeCreatorDocTypeBusinessLicense',
                                      ) ??
                                      'Business License',
                                ],
                        ),
                        if (safeStepIndex == 0 &&
                            _identityDocumentTypeError != null)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h, left: 4.w),
                            child: Text(
                              _identityDocumentTypeError!,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11.sp,
                                color: Colors.red.shade300,
                              ),
                            ),
                          )
                        else if (safeStepIndex == 1 &&
                            _taxDocumentTypeError != null)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h, left: 4.w),
                            child: Text(
                              _taxDocumentTypeError!,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11.sp,
                                color: Colors.red.shade300,
                              ),
                            ),
                          ),
                        SizedBox(height: 18.h),
                        _UploadPlaceholder(
                          label: uploadLabel,
                          imageFile: safeStepIndex == 0
                              ? _identityVerificationImage
                              : safeStepIndex == 1
                              ? _taxInformationImage
                              : null,
                          hasError: safeStepIndex == 0
                              ? _identityUploadError != null
                              : safeStepIndex == 1
                              ? _taxUploadError != null
                              : false,
                          onTap: () => _pickImage(safeStepIndex),
                        ),
                        if (safeStepIndex == 0 && _identityUploadError != null)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h, left: 4.w),
                            child: Text(
                              _identityUploadError!,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11.sp,
                                color: Colors.red.shade300,
                              ),
                            ),
                          )
                        else if (safeStepIndex == 1 && _taxUploadError != null)
                          Padding(
                            padding: EdgeInsets.only(top: 6.h, left: 4.w),
                            child: Text(
                              _taxUploadError!,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 11.sp,
                                color: Colors.red.shade300,
                              ),
                            ),
                          ),
                      ],
                      SizedBox(height: 30.h),
                    ],
                  ),
                ),
              ),
              _PrimaryActionButton(
                label: primaryButtonLabel,
                isLoading: _isSubmitting,
                onTap: () async {
                  // If on last step, submit the application (call API)
                  if (safeStepIndex >= steps.length - 1) {
                    await _submitApplication();
                    return;
                  }

                  // Validate current step before proceeding to next step
                  if (!_validateCurrentStep(safeStepIndex)) {
                    return;
                  }

                  setState(() {
                    _currentStep = safeStepIndex + 1;
                    // Clear validation errors when moving to next step
                    // DO NOT clear selected values - they are needed for final submission
                    _identityDocumentTypeError = null;
                    _identityUploadError = null;
                    _taxDocumentTypeError = null;
                    _taxUploadError = null;
                    _bankFieldErrors.clear();
                    _businessDocumentValidationErrors.clear();
                  });
                },
              ),
              SizedBox(height: 16.h),
              _SecondaryActionButton(
                label: cancelLabel,
                onTap: () => context.pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  bool _validateCurrentStep(int stepIndex) {
    switch (stepIndex) {
      case 0: // Identity Verification
        final identityDocTypeMissing = _selectedDocumentType == null;
        final identityUploadMissing = _identityVerificationImage == null;

        if (identityDocTypeMissing || identityUploadMissing) {
          setState(() {
            _identityDocumentTypeError = identityDocTypeMissing
                ? 'Please select a document type'
                : null;
            _identityUploadError = identityUploadMissing
                ? 'Please upload an identity verification document'
                : null;
          });
          return false;
        }
        setState(() {
          _identityDocumentTypeError = null;
          _identityUploadError = null;
        });
        return true;

      case 1: // Tax Information
        final taxDocTypeMissing = _selectedTaxDocumentType == null;
        final taxUploadMissing = _taxInformationImage == null;

        if (taxDocTypeMissing || taxUploadMissing) {
          setState(() {
            _taxDocumentTypeError = taxDocTypeMissing
                ? 'Please select a tax document type'
                : null;
            _taxUploadError = taxUploadMissing
                ? 'Please upload a tax information document'
                : null;
          });
          return false;
        }
        setState(() {
          _taxDocumentTypeError = null;
          _taxUploadError = null;
        });
        return true;

      case 2: // Bank Account Details
        final fieldErrors = <String, String>{};
        if (_bankNameController.text.trim().isEmpty) {
          fieldErrors['bankName'] = 'Bank name is required';
        }
        if (_accountNumberController.text.trim().isEmpty) {
          fieldErrors['accountNumber'] = 'Account number is required';
        }
        if (_accountTypeController.text.trim().isEmpty) {
          fieldErrors['accountType'] = 'Account type is required';
        }
        if (_accountHolderController.text.trim().isEmpty) {
          fieldErrors['accountHolder'] = 'Account holder name is required';
        }
        if (_routingNumberController.text.trim().isEmpty) {
          fieldErrors['routingNumber'] = 'Routing number is required';
        }

        if (fieldErrors.isNotEmpty) {
          setState(() {
            _bankFieldErrors
              ..clear()
              ..addAll(fieldErrors);
          });
          return false;
        }
        setState(() {
          _bankFieldErrors.clear();
        });
        return true;

      case 3: // Business Documents
        final requiredBusinessDocs = _becomeInfluencerBusinessDocumentLabels(
          AppLocalizations.of(context)!,
        );
        final missingBusinessDocs = requiredBusinessDocs
            .where((name) => !_businessDocuments.any((doc) => doc.name == name))
            .toList();

        if (missingBusinessDocs.isNotEmpty) {
          setState(() {
            _businessDocumentValidationErrors
              ..clear()
              ..addAll(missingBusinessDocs);
          });
          return false;
        }
        setState(() {
          _businessDocumentValidationErrors.clear();
        });
        return true;

      default:
        return true;
    }
  }

  Future<void> _pickImage(int stepIndex) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _UploadFromBottomSheet(),
    );

    if (source != null) {
      try {
        final XFile? image = await _imagePicker.pickImage(
          source: source,
          imageQuality: 85,
        );

        if (image != null && mounted) {
          setState(() {
            if (stepIndex == 0) {
              _identityVerificationImage = File(image.path);
              _identityUploadError = null;
            } else if (stepIndex == 1) {
              _taxInformationImage = File(image.path);
              _taxUploadError = null;
            }
          });
        }
      } catch (e) {
        // Error handled by interceptor
      }
    }
  }

  Future<void> _submitApplication() async {
    // Validate all steps before submission
    bool isValid = true;
    int firstFailedStep = -1;

    if (!_validateCurrentStep(0)) {
      isValid = false;
      firstFailedStep = 0;
    }

    if (isValid && !_validateCurrentStep(1)) {
      isValid = false;
      firstFailedStep = 1;
    }

    if (isValid && !_validateCurrentStep(2)) {
      isValid = false;
      firstFailedStep = 2;
    }

    if (isValid && !_validateCurrentStep(3)) {
      isValid = false;
      firstFailedStep = 3;
    }

    if (!isValid && firstFailedStep != -1) {
      setState(() {
        _currentStep = firstFailedStep;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      /// ---------------- USER ID ----------------
      final userIdString = await TokenStorage.getUserId();

      debugPrint("📦 USER ID FROM STORAGE: $userIdString");
      debugPrint("📦 USER ID TYPE: ${userIdString.runtimeType}");

      if (userIdString == null || userIdString.isEmpty) {
        debugPrint("❌ USER ID NOT FOUND IN STORAGE");

        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
        return;
      }
      final userId = int.tryParse(userIdString) ?? 0;

      debugPrint("🔢 PARSED USER ID: $userId");

      /// ---------------- ID IMAGE UPLOAD ----------------
      final identityUploadResult = await _uploadFile(
        _identityVerificationImage!.path,
      );

      final identityImageUrl = identityUploadResult.fold(
        (failure) => null,
        (uploadedFile) => uploadedFile.location.isNotEmpty
            ? uploadedFile.location
            : uploadedFile.url,
      );

      if (identityImageUrl == null) {
        debugPrint("❌ Identity image upload failed");
        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
        return;
      }

      /// ---------------- TAX IMAGE UPLOAD ----------------
      final taxUploadResult = await _uploadFile(_taxInformationImage!.path);

      final taxImageUrl = taxUploadResult.fold(
        (failure) => null,
        (uploadedFile) => uploadedFile.location.isNotEmpty
            ? uploadedFile.location
            : uploadedFile.url,
      );

      if (taxImageUrl == null) {
        debugPrint("❌ Tax document upload failed");

        if (mounted) {
          setState(() {
            _isSubmitting = false;
          });
        }
        return;
      }

      /// ---------------- BUSINESS DOCUMENTS ----------------
      final List<BusinessDocument> businessDocs = [];
      for (final doc in _businessDocuments) {
        final uploadResult = await _uploadFile(doc.file.path);
        final docUrl = uploadResult.fold(
          (failure) => null,
          (uploadedFile) => uploadedFile.location.isNotEmpty
              ? uploadedFile.location
              : uploadedFile.url,
        );

        if (docUrl != null) {
          businessDocs.add(BusinessDocument(name: doc.name, image: docUrl));
        }
      }

      /// ---------------- DOCUMENT TYPE MAPPING ----------------
      String idVerificationType = _selectedDocumentType!;

      if (idVerificationType == "Driver's License") {
        idVerificationType = "Drivers License";
      }

      final taxInformationType = _selectedTaxDocumentType!;

      /// ---------------- CREATE APPLICATION ----------------
      final application = InfluencerApplication(
        userId: userId,
        idVerificationType: idVerificationType,
        verificationIdImage: identityImageUrl,
        taxInformationType: taxInformationType,
        taxImage: taxImageUrl,
        bankId: 1,
        businessDocuments: businessDocs,
        emozi: '😊',
        status: true,
      );

      /// ---------------- CALL API ----------------
      final result = await _createInfluencer(application);

      if (!mounted) return;

      setState(() {
        _isSubmitting = false;
      });

      result.fold(
        (failure) {
          debugPrint("❌ Influencer API failed: ${failure.message}");
        },
        (response) {
          if (response.success) {
            debugPrint("✅ Influencer application submitted");
            _showCompletionDialog();
          } else {
            debugPrint("❌ Influencer API returned unsuccessful response");
          }
        },
      );
    } catch (e) {
      debugPrint("❌ ERROR SUBMITTING APPLICATION: $e");

      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _showCompletionDialog() {
    final localizations = AppLocalizations.of(context)!;

    final message =
        localizations.translate('socialBecomeCreatorDoneMessage') ??
        'You has been successfully created your Influencer account.';

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (ctx) {
        // Auto-close after 3 seconds
        Timer(const Duration(seconds: 3), () {
          if (ctx.mounted) {
            Navigator.of(ctx).pop();
          }
        });

        return GestureDetector(
          onTap: () => Navigator.of(ctx).pop(),
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: GestureDetector(
                onTap: () {}, // Prevent closing when tapping the dialog itself
                child: Container(
                  width: 300.w,
                  height: 250.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20.r),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF18C964), Color(0xFF11A85C)],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.topCenter,
                    children: [
                      Positioned(
                        top: 12.h,
                        child: Image.asset(
                          'assets/images/dialogs/creator_success_check_3d.png',
                          width: 150.w,
                          height: 150.w,
                          fit: BoxFit.contain,
                        ),
                      ),
                      Positioned(
                        left: 10.w,
                        right: 10.w,
                        bottom: 30.h,
                        child: Container(
                          width: double.infinity,
                          alignment: Alignment.center,
                          child: Text(
                            message,
                            textAlign: TextAlign.center,
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                            style: AppTypography.h4.copyWith(
                              fontSize: 18.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                              shadows: [
                                Shadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  offset: Offset(0, 4.h),
                                  blurRadius: 4.r,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    ).then((_) async {
      if (!mounted) return;
      // Save influencer status when flow is completed
      await InfluencerStorage.setInfluencerStatus(true);
      if (!mounted) return;
      context.pop(true); // Return true to indicate completion
    });
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => context.pop(),
          child: Container(
            height: 40.w,
            width: 40.w,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(1000.r),
            ),
            child: Icon(
              Icons.arrow_back_ios_new_rounded,
              color: Colors.white,
              size: 18.w,
            ),
          ),
        ),
        SizedBox(width: 12.w),
        Expanded(
          child: Text(
            title,
            style: AppTypography.h4.copyWith(
              fontSize: 18.sp,
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProgressStepper extends StatelessWidget {
  const _ProgressStepper({required this.labels, required this.currentStep});

  final List<String> labels;
  final int currentStep;

  @override
  Widget build(BuildContext context) {
    final progress = labels.isEmpty
        ? 0.0
        : (currentStep + 1).clamp(0, labels.length) / labels.length;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 18.h),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          SizedBox(
            height: 30.h,
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: 16.h,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD9D9D9),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: progress.clamp(0, 1),
                  child: Container(
                    height: 16.h,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          AppColors.dashboardPink,
                          AppColors.dashboardOrange,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(64.r),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(
                      labels.length,
                      (index) => Container(
                        height: 6.w,
                        width: 6.w,
                        decoration: BoxDecoration(
                          color: index <= currentStep
                              ? Colors.white
                              : const Color(0xFFFF4A7C),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 12.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(
              labels.length,
              (index) => SizedBox(
                width: 70.w,
                child: Text(
                  labels[index],
                  textAlign: TextAlign.center,
                  style: AppTypography.bodySmall.copyWith(
                    fontSize: 9.sp,
                    color: index <= currentStep
                        ? Colors.white
                        : const Color(0xFFA4A4A4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.badge,
  });

  final String title;
  final String subtitle;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final titleStyle = AppTypography.bodyLarge.copyWith(
      fontSize: 14.sp,
      color: Colors.white,
      fontWeight: FontWeight.w600,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: title,
            style: titleStyle,
            children: badge == null
                ? null
                : [
                    TextSpan(
                      text: ' ${badge!}',
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 9.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
          ),
        ),
        SizedBox(height: 4.h),
        Text(
          subtitle,
          style: AppTypography.bodySmall.copyWith(
            fontSize: 9.sp,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}

class _SelectField extends StatefulWidget {
  const _SelectField({
    required this.placeholder,
    this.selectedValue,
    this.onChanged,
    this.documentTypes,
    this.hasError = false,
  });

  final String placeholder;
  final String? selectedValue;
  final ValueChanged<String>? onChanged;
  final List<String>? documentTypes;
  final bool hasError;

  @override
  State<_SelectField> createState() => _SelectFieldState();
}

class _SelectFieldState extends State<_SelectField> {
  bool _isOpen = false;

  void _toggleDropdown() {
    setState(() {
      _isOpen = !_isOpen;
    });
  }

  void _selectOption(String value) {
    widget.onChanged?.call(value);
    setState(() {
      _isOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.documentTypes == null || widget.documentTypes!.isEmpty) {
      return Container(
        height: 48.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                widget.placeholder,
                style: AppTypography.bodyMedium.copyWith(
                  fontSize: 16.sp,
                  color: const Color(0xFFA4A4A4),
                ),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 24.w,
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Input field
        GestureDetector(
          onTap: _toggleDropdown,
          child: Container(
            height: 48.h,
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(14.r),
                topRight: Radius.circular(14.r),
                bottomLeft: _isOpen ? Radius.zero : Radius.circular(14.r),
                bottomRight: _isOpen ? Radius.zero : Radius.circular(14.r),
              ),
              border: widget.hasError
                  ? Border.all(color: Colors.red.withValues(alpha: 0.7))
                  : null,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selectedValue ?? widget.placeholder,
                    style: AppTypography.bodyMedium.copyWith(
                      fontSize: 16.sp,
                      color: widget.selectedValue != null
                          ? Colors.white
                          : const Color(0xFFA4A4A4),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: _isOpen ? 3.14159 : 0, // 180 degrees when open
                  child: Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              ],
            ),
          ),
        ),
        // Dropdown list
        if (_isOpen)
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF2A2A2A),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(14.r),
                bottomRight: Radius.circular(14.r),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Separator line
                Container(
                  height: 1.w,
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                // Options
                ...widget.documentTypes!.map(
                  (type) => GestureDetector(
                    onTap: () => _selectOption(type),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      child: Text(
                        type,
                        style: AppTypography.bodyMedium.copyWith(
                          fontSize: 16.sp,
                          color: const Color(0xFFA4A4A4),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _UploadPlaceholder extends StatelessWidget {
  const _UploadPlaceholder({
    required this.label,
    this.imageFile,
    this.hasError = false,
    this.onTap,
  });

  final String label;
  final File? imageFile;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 150.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(14.r),
          border: Border.all(
            color: hasError
                ? Colors.red.withValues(alpha: 0.7)
                : const Color(0xFF3E3E3E),
          ),
        ),
        child: imageFile != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(14.r),
                child: Image.file(
                  imageFile!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 150.h,
                ),
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    color: Colors.white.withValues(alpha: 0.6),
                    size: 36.w,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    label,
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 12.sp,
                      color: Colors.white.withValues(alpha: 0.6),
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  const _PrimaryActionButton({
    required this.label,
    this.onTap,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: isLoading ? null : onTap,
      child: Container(
        height: 50.h,
        decoration: BoxDecoration(
          gradient: isLoading
              ? null
              : const LinearGradient(
                  colors: [AppColors.dashboardPink, AppColors.dashboardOrange],
                ),
          color: isLoading ? Colors.grey : null,
          borderRadius: BorderRadius.circular(14.r),
        ),
        alignment: Alignment.center,
        child: isLoading
            ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text(
                label,
                style: AppTypography.h1.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
      ),
    );
  }
}

class _SecondaryActionButton extends StatelessWidget {
  const _SecondaryActionButton({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        height: 40.h,
        child: Center(
          child: Text(
            label,
            style: AppTypography.bodyMedium.copyWith(
              fontSize: 15.sp,
              color: Colors.white.withValues(alpha: 0.56),
            ),
          ),
        ),
      ),
    );
  }
}

class _BusinessDocumentsUpload extends StatelessWidget {
  const _BusinessDocumentsUpload({
    required this.localizations,
    required this.businessDocuments,
    required this.validationErrors,
    required this.onDocumentPicked,
  });

  final AppLocalizations localizations;
  final List<({String name, File file})> businessDocuments;
  final Set<String> validationErrors;
  final void Function(String name, File file) onDocumentPicked;

  @override
  Widget build(BuildContext context) {
    final documents = _becomeInfluencerBusinessDocumentLabels(localizations);

    return Column(
      children: List.generate(documents.length, (index) {
        final docName = documents[index];
        final existingDoc = businessDocuments.firstWhere(
          (doc) => doc.name == docName,
          orElse: () => (name: '', file: File('')),
        );

        final hasError = validationErrors.contains(docName);

        return Padding(
          padding: EdgeInsets.only(
            bottom: index == documents.length - 1 ? 0 : 10.h,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BusinessDocumentUploadPlaceholder(
                label: docName,
                imageFile: existingDoc.name.isNotEmpty
                    ? existingDoc.file
                    : null,
                hasError: hasError,
                onTap: () => _pickBusinessDocument(context, docName),
              ),
              if (hasError)
                Padding(
                  padding: EdgeInsets.only(top: 6.h, left: 4.w),
                  child: Text(
                    'Please upload $docName',
                    style: AppTypography.bodySmall.copyWith(
                      fontSize: 11.sp,
                      color: Colors.red.shade300,
                    ),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Future<void> _pickBusinessDocument(
    BuildContext context,
    String documentName,
  ) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => const _UploadFromBottomSheet(),
    );

    if (source != null) {
      try {
        final ImagePicker picker = ImagePicker();
        final XFile? image = await picker.pickImage(
          source: source,
          imageQuality: 85,
        );

        if (image != null) {
          onDocumentPicked(documentName, File(image.path));
        }
      } catch (e) {
        // Error handled by interceptor
      }
    }
  }
}

class _BusinessDocumentUploadPlaceholder extends StatelessWidget {
  const _BusinessDocumentUploadPlaceholder({
    required this.label,
    this.imageFile,
    this.hasError = false,
    this.onTap,
  });

  final String label;
  final File? imageFile;
  final bool hasError;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 136.h,
        width: double.infinity,
        decoration: BoxDecoration(
          color: const Color(0xFF2A2A2A),
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Stack(
          children: [
            // Dashed border using CustomPaint
            if (imageFile == null)
              CustomPaint(
                size: Size(double.infinity, 136.h),
                painter: _DashedBorderPainter(
                  color: hasError
                      ? Colors.red.withValues(alpha: 0.7)
                      : const Color(0xFF3E3E3E),
                  borderRadius: 10.r,
                ),
              ),
            // Image or content
            if (imageFile != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(10.r),
                child: Image.file(
                  imageFile!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: 136.h,
                ),
              )
            else
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.image_outlined,
                      color: Colors.white.withValues(alpha: 0.6),
                      size: 36.w,
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      label,
                      style: AppTypography.bodySmall.copyWith(
                        fontSize: 12.sp,
                        color: const Color(0xFFA4A4A4),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.borderRadius});

  final Color color;
  final double borderRadius;
  final double dashWidth = 5.w;
  final double dashSpace = 3.w;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.w
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          Radius.circular(borderRadius),
        ),
      );

    // Draw dashed border
    final pathMetrics = path.computeMetrics();
    for (final pathMetric in pathMetrics) {
      double distance = 0;
      while (distance < pathMetric.length) {
        final extractPath = pathMetric.extractPath(
          distance,
          (distance + dashWidth).clamp(0, pathMetric.length),
        );
        canvas.drawPath(extractPath, paint);
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _StepData {
  const _StepData({
    required this.progressLabel,
    required this.title,
    required this.subtitle,
    required this.contentType,
    this.badge,
  });

  final String progressLabel;
  final String title;
  final String subtitle;
  final String? badge;
  final _StepContentType contentType;
}

List<String> _becomeInfluencerBusinessDocumentLabels(
  AppLocalizations localizations,
) {
  return [
    localizations.translate('socialBecomeCreatorBusinessDocRegistration') ??
        'Business registration certificate',
    localizations.translate('socialBecomeCreatorBusinessDocTax') ??
        'Tax registration certificate',
    localizations.translate('socialBecomeCreatorBusinessDocAddress') ??
        'Proof of business address',
  ];
}

enum _StepContentType { upload, bankForm, businessDocuments }

class _UploadFromBottomSheet extends StatelessWidget {
  const _UploadFromBottomSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF2A2A2A),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20.r),
          topRight: Radius.circular(20.r),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 20.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _OptionTile(
                icon: Icons.photo_library,
                title: 'Gallery',
                onTap: () => Navigator.of(context).pop(ImageSource.gallery),
              ),
              _OptionTile(
                icon: Icons.camera_alt,
                title: 'Camera',
                onTap: () => Navigator.of(context).pop(ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: Colors.white, size: 24.w),
      title: Text(
        title,
        style: AppTypography.bodyMedium.copyWith(
          fontSize: 16.sp,
          color: Colors.white,
        ),
      ),
      onTap: onTap,
    );
  }
}
