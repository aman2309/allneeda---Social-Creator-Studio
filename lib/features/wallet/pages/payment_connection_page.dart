import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mr_amani_customer_app/core/themes/app_typography.dart';
import 'package:mr_amani_customer_app/features/wallet/controller/wallet_controller.dart';
import 'package:provider/provider.dart';


class PaymentConnectionPage extends StatefulWidget {
  const PaymentConnectionPage({
    super.key,
    required this.method,
    this.email,
  });

  /// Supported values:
  /// paypal
  /// apple_pay
  /// google_pay
  final String method;

  /// Optional email when opening the page.
  final String? email;

  @override
  State<PaymentConnectionPage> createState() =>
      _PaymentConnectionPageState();
}

class _PaymentConnectionPageState
    extends State<PaymentConnectionPage> {
  late final TextEditingController _emailController;

  late final FocusNode _emailFocusNode;

  bool _isEnabled = false;

  bool _isInitialLoading = true;

  String get _method => widget.method;

  // =========================================================
  // PAGE TITLE
  // =========================================================

  String get _pageTitle {
    switch (_method) {
      case 'paypal':
        return 'Connect Paypal';

      case 'apple_pay':
        return 'Connect Apple pay';

      case 'google_pay':
        return 'Connect Google pay';

      default:
        return 'Connect payment';
    }
  }

  // =========================================================
  // METHOD NAME
  // =========================================================

  String get _methodName {
    switch (_method) {
      case 'paypal':
        return 'PayPal';

      case 'apple_pay':
        return 'Apple Pay';

      case 'google_pay':
        return 'Google Pay';

      default:
        return 'payment';
    }
  }

  // =========================================================
  // DESCRIPTION
  // =========================================================

  String get _connectDescription {
    switch (_method) {
      case 'paypal':
        return 'Connect your PayPal account to receive & transfer money through it.';

      case 'apple_pay':
        return 'Connect your Apple Pay account to receive & transfer money through it.';

      case 'google_pay':
        return 'Connect your Google Pay account to receive & transfer money through it.';

      default:
        return 'Connect your payment account.';
    }
  }

  // =========================================================
  // IMAGE
  // =========================================================

  String get _methodImage {
    switch (_method) {
      case 'paypal':
        return 'assets/images/paypal.png';

      case 'apple_pay':
        return 'assets/images/apple_pay.png';

      case 'google_pay':
        return 'assets/images/google_pay.png';

      default:
        return 'assets/images/paypal.png';
    }
  }

  @override
  void initState() {
    super.initState();

    _emailController = TextEditingController(
      text: widget.email ?? '',
    );

    _emailFocusNode = FocusNode();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadConnectionState();
    });
  }

  // =========================================================
  // LOAD CURRENT CONNECTION
  // =========================================================

  Future<void> _loadConnectionState() async {
    if (!mounted) return;

    final controller =
    context.read<WalletController>();

    try {
      // Refresh summary so connected state is always current.
      await controller.loadPaymentMethodSummary();

      if (!mounted) return;

      final connected =
      controller.isPaymentMethodConnected(
        _method,
      );

      setState(() {
        _isEnabled = connected;
        _isInitialLoading = false;
      });
    } catch (e) {
      debugPrint(
        'Payment connection state error: $e',
      );

      if (!mounted) return;

      setState(() {
        _isInitialLoading = false;
      });
    }
  }

  // =========================================================
  // EMAIL VALIDATION
  // =========================================================

  bool _isValidEmail(String value) {
    final email = value.trim();

    if (email.isEmpty) {
      return false;
    }

    return RegExp(
      r'^[\w\.-]+@[\w\.-]+\.\w+$',
    ).hasMatch(email);
  }

  // =========================================================
  // SAVE / CONNECT
  // =========================================================

  Future<void> _onSaveChanges() async {
    FocusScope.of(context).unfocus();

    final email = _emailController.text.trim();

    if (!_isValidEmail(email)) {
      _showMessage(
        'Please enter a valid email address.',
      );
      return;
    }

    final controller =
    context.read<WalletController>();

    bool success = false;

    switch (_method) {
      case 'paypal':
        success =
        await controller.connectPaypal(
          email: email,
        );
        break;

      case 'apple_pay':
        success =
        await controller.connectApplePay(
          email: email,
        );
        break;

      case 'google_pay':
        success =
        await controller.connectGooglePay(
          email: email,
        );
        break;
    }

    if (!mounted) return;

    if (success) {
      setState(() {
        _isEnabled = true;
      });

      _showMessage(
        '$_methodName connected successfully.',
        success: true,
      );

      return;
    }

    _showMessage(
      controller.paymentConnectionError ??
          'Unable to connect $_methodName.',
    );
  }

  // =========================================================
  // TOGGLE
  // =========================================================

  Future<void> _onToggle(bool value) async {
    // -------------------------------------------------------
    // Turning ON
    // -------------------------------------------------------

    if (value) {
      setState(() {
        _isEnabled = true;
      });

      return;
    }

    // -------------------------------------------------------
    // Turning OFF
    // -------------------------------------------------------

    if (!_isEnabled) {
      return;
    }

    // Keep switch ON until user confirms.
    setState(() {
      _isEnabled = true;
    });

    await _showDisconnectDialog();
  }

  // =========================================================
  // DISCONNECT DIALOG
  // =========================================================

  Future<void> _showDisconnectDialog() async {
    final bool? confirmed =
    await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding:
          EdgeInsets.symmetric(
            horizontal: 30.w,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.fromLTRB(
              18.w,
              22.h,
              18.w,
              18.h,
            ),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius:
              BorderRadius.circular(18.r),
              border: Border.all(
                color:
                const Color(0xff242424),
              ),
            ),
            child: Column(
              mainAxisSize:
              MainAxisSize.min,
              children: [
                // ------------------------------------------------
                // DISCONNECT ICON
                // ------------------------------------------------

                Container(
                  width: 58.w,
                  height: 58.w,
                  decoration:
                  BoxDecoration(
                    color:
                    const Color(0xff321717),
                    shape: BoxShape.circle,
                  ),
                  alignment:
                  Alignment.center,
                  child: Icon(
                    Icons.link_off_rounded,
                    color:
                    const Color(0xffff3f3f),
                    size: 30.w,
                  ),
                ),

                SizedBox(height: 18.h),

                // ------------------------------------------------
                // TITLE
                // ------------------------------------------------

                Text(
                  'Disconnect Allneeda from your '
                      '$_methodName account ?',
                  textAlign:
                  TextAlign.center,
                  style:
                  AppTypography.bodyMedium
                      .copyWith(
                    color: Colors.white,
                    fontSize: 16.sp,
                    fontWeight:
                    FontWeight.w700,
                    height: 1.25,
                  ),
                ),

                SizedBox(height: 10.h),

                // ------------------------------------------------
                // DESCRIPTION
                // ------------------------------------------------

                Text(
                  'You won’t be able to transfer or '
                      'receive money through $_methodName anymore.',
                  textAlign:
                  TextAlign.center,
                  style:
                  AppTypography.bodyMedium
                      .copyWith(
                    color:
                    Colors.white54,
                    fontSize: 12.sp,
                    fontWeight:
                    FontWeight.w400,
                    height: 1.35,
                  ),
                ),

                SizedBox(height: 22.h),

                // ------------------------------------------------
                // BUTTONS
                // ------------------------------------------------

                Row(
                  children: [
                    Expanded(
                      child:
                      _dialogButton(
                        title: 'Cancel',
                        backgroundColor:
                        const Color(
                          0xff151515,
                        ),
                        borderColor:
                        const Color(
                          0xff303030,
                        ),
                        onTap: () {
                          Navigator.of(
                            dialogContext,
                          ).pop(false);
                        },
                      ),
                    ),

                    SizedBox(width: 10.w),

                    Expanded(
                      child:
                      _dialogButton(
                        title: 'Disconnect',
                        backgroundColor:
                        const Color(
                          0xffff403b,
                        ),
                        borderColor:
                        const Color(
                          0xffff403b,
                        ),
                        onTap: () {
                          Navigator.of(
                            dialogContext,
                          ).pop(true);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted) return;

    if (confirmed != true) {
      setState(() {
        _isEnabled = true;
      });

      return;
    }

    await _disconnectPayment();
  }

  // =========================================================
  // DISCONNECT API
  // =========================================================

  Future<void> _disconnectPayment() async {
    final email =
    _emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        _isEnabled = false;
      });

      return;
    }

    final controller =
    context.read<WalletController>();

    bool success = false;

    switch (_method) {
      case 'paypal':
        success =
        await controller.disconnectPaypal(
          email: email,
        );
        break;

      case 'apple_pay':
        success =
        await controller.disconnectApplePay(
          email: email,
        );
        break;

      case 'google_pay':
        success =
        await controller.disconnectGooglePay(
          email: email,
        );
        break;
    }

    if (!mounted) return;

    if (success) {
      setState(() {
        _isEnabled = false;
      });

      _showMessage(
        '$_methodName disconnected.',
        success: true,
      );

      return;
    }

    setState(() {
      _isEnabled = true;
    });

    _showMessage(
      controller.paymentConnectionError ??
          'Unable to disconnect $_methodName.',
    );
  }

  // =========================================================
  // DIALOG BUTTON
  // =========================================================

  Widget _dialogButton({
    required String title,
    required Color backgroundColor,
    required Color borderColor,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      height: 46.h,
      child: Material(
        color: backgroundColor,
        borderRadius:
        BorderRadius.circular(10.r),
        child: InkWell(
          onTap: onTap,
          borderRadius:
          BorderRadius.circular(10.r),
          child: Container(
            alignment:
            Alignment.center,
            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(10.r),
              border: Border.all(
                color: borderColor,
                width: 1,
              ),
            ),
            child: Text(
              title,
              style:
              AppTypography.bodyMedium
                  .copyWith(
                color: Colors.white,
                fontSize: 13.sp,
                fontWeight:
                FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // TOP ILLUSTRATION
  // =========================================================

  Widget _buildTopIllustration() {
    return SizedBox(
      height: 165.h,
      width: double.infinity,
      child: Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // =================================================
            // TOP LEFT STAR
            // =================================================

            Positioned(
              left: 54.w,
              top: 45.h,
              child: _star(
                color:
                const Color(0xffffd600),
                size: 14.w,
              ),
            ),

            // =================================================
            // TOP CENTER LEFT
            // =================================================

            Positioned(
              left: 84.w,
              top: 24.h,
              child: _star(
                color:
                const Color(0xffff1d73),
                size: 11.w,
              ),
            ),

            // =================================================
            // TOP RIGHT
            // =================================================

            Positioned(
              right: 62.w,
              top: 28.h,
              child: _star(
                color:
                const Color(0xff00c2e8),
                size: 12.w,
              ),
            ),

            // =================================================
            // RIGHT ORANGE STAR
            // =================================================

            Positioned(
              right: 38.w,
              top: 50.h,
              child: _star(
                color:
                const Color(0xffff8a00),
                size: 13.w,
              ),
            ),

            // =================================================
            // LEFT PURPLE STAR
            // =================================================

            Positioned(
              left: 76.w,
              top: 75.h,
              child: _star(
                color:
                const Color(0xffa847ff),
                size: 16.w,
              ),
            ),

            // =================================================
            // RIGHT GREEN STAR
            // =================================================

            Positioned(
              right: 66.w,
              top: 76.h,
              child: _star(
                color:
                const Color(0xff39b54a),
                size: 16.w,
              ),
            ),

            // =================================================
            // METHOD LOGO
            // =================================================

            Container(
              width: 92.w,
              height: 92.w,
              alignment:
              Alignment.center,
              child: Image.asset(
                _methodImage,
                width: 88.w,
                height: 88.w,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =========================================================
  // STAR
  // =========================================================

  Widget _star({
    required Color color,
    required double size,
  }) {
    return Icon(
      Icons.star,
      color: color,
      size: size,
    );
  }

  // =========================================================
  // STATUS
  // =========================================================

  Widget _buildStatus() {
    return Container(
      padding:
      EdgeInsets.symmetric(
        horizontal: 14.w,
        vertical: 7.h,
      ),
      decoration: BoxDecoration(
        borderRadius:
        BorderRadius.circular(30.r),
        border: Border.all(
          color:
          const Color(0xff1e9b45),
          width: 1,
        ),
      ),
      child: Text(
        'Connected',
        style:
        AppTypography.bodyMedium
            .copyWith(
          color:
          const Color(0xff36c759),
          fontSize: 12.sp,
          fontWeight:
          FontWeight.w500,
        ),
      ),
    );
  }

  // =========================================================
  // EMAIL SECTION
  // =========================================================

  Widget _buildEmailSection() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Email address',
                style:
                AppTypography.bodyMedium
                    .copyWith(
                  color: Colors.white,
                  fontSize: 15.sp,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),

            // =================================================
            // FIGMA SWITCH
            // =================================================

            Switch.adaptive(
              value: _isEnabled,
              onChanged:
              _isInitialLoading
                  ? null
                  : _onToggle,
              activeColor:
              Colors.white,
              activeTrackColor:
              const Color(
                0xff32d74b,
              ),
              inactiveThumbColor:
              Colors.white,
              inactiveTrackColor:
              const Color(
                0xff4a4a4a,
              ),
              materialTapTargetSize:
              MaterialTapTargetSize
                  .shrinkWrap,
            ),
          ],
        ),

        SizedBox(height: 5.h),

        Text(
          'Enter the email address associated with your '
              '$_methodName account.',
          style:
          AppTypography.bodyMedium
              .copyWith(
            color: Colors.white54,
            fontSize: 11.sp,
            fontWeight:
            FontWeight.w400,
            height: 1.3,
          ),
        ),

        SizedBox(height: 13.h),

        // =====================================================
        // EMAIL FIELD
        // =====================================================

        Container(
          height: 48.h,
          decoration: BoxDecoration(
            color:
            const Color(0xff171717),
            borderRadius:
            BorderRadius.circular(
              11.r,
            ),
            border: Border.all(
              color:
              const Color(0xff2a2a2a),
              width: 1,
            ),
          ),
          child: TextField(
            controller:
            _emailController,
            focusNode:
            _emailFocusNode,
            keyboardType:
            TextInputType.emailAddress,
            textInputAction:
            TextInputAction.done,
            autocorrect: false,
            enableSuggestions:
            false,
            style:
            AppTypography.bodyMedium
                .copyWith(
              color: Colors.white,
              fontSize: 13.sp,
              fontWeight:
              FontWeight.w400,
            ),
            cursorColor:
            const Color(0xffff1d73),
            inputFormatters: [
              FilteringTextInputFormatter
                  .deny(
                RegExp(r'\s'),
              ),
            ],
            decoration:
            InputDecoration(
              hintText:
              'example@gmail.com',
              hintStyle:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color:
                Colors.white54,
                fontSize: 13.sp,
              ),
              border:
              InputBorder.none,
              enabledBorder:
              InputBorder.none,
              focusedBorder:
              InputBorder.none,
              contentPadding:
              EdgeInsets.symmetric(
                horizontal: 14.w,
                vertical: 13.h,
              ),
            ),
            onSubmitted: (_) {
              _onSaveChanges();
            },
          ),
        ),
      ],
    );
  }

  // =========================================================
  // SAVE BUTTON
  // =========================================================

  Widget _buildSaveButton(
      WalletController controller,
      ) {
    final loading =
    controller.isConnectingPaymentMethod(
      _method,
    );

    return SizedBox(
      width: double.infinity,
      height: 48.h,
      child: Material(
        color: const Color(
          0xffff1d73,
        ),
        borderRadius:
        BorderRadius.circular(10.r),
        child: InkWell(
          onTap: loading
              ? null
              : _onSaveChanges,
          borderRadius:
          BorderRadius.circular(
            10.r,
          ),
          child: Center(
            child: loading
                ? SizedBox(
              width: 20.w,
              height: 20.w,
              child:
              const CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            )
                : Text(
              'Save changes',
              style:
              AppTypography
                  .bodyMedium
                  .copyWith(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight:
                FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // DISCONNECT CARD
  // =========================================================

  Widget _buildDisconnectCard(
      WalletController controller,
      ) {
    final loading =
    controller.isConnectingPaymentMethod(
      _method,
    );

    return Material(
      color: Colors.transparent,
      borderRadius:
      BorderRadius.circular(16.r),
      child: InkWell(
        onTap: loading
            ? null
            : _showDisconnectDialog,
        borderRadius:
        BorderRadius.circular(16.r),
        child: Container(
          width: double.infinity,
          padding:
          EdgeInsets.symmetric(
            horizontal: 13.w,
            vertical: 13.h,
          ),
          decoration: BoxDecoration(
            color:
            const Color(0xff171717),
            borderRadius:
            BorderRadius.circular(
              16.r,
            ),
          ),
          child: Row(
            children: [
              // =================================================
              // ICON
              // =================================================

              Container(
                width: 50.w,
                height: 50.w,
                decoration:
                BoxDecoration(
                  color:
                  const Color(
                    0xff301717,
                  ),
                  shape: BoxShape.circle,
                ),
                alignment:
                Alignment.center,
                child: loading
                    ? SizedBox(
                  width: 19.w,
                  height: 19.w,
                  child:
                  const CircularProgressIndicator(
                    strokeWidth: 2,
                    color:
                    Color(
                      0xffff403b,
                    ),
                  ),
                )
                    : Icon(
                  Icons
                      .link_off_rounded,
                  color:
                  const Color(
                    0xffff403b,
                  ),
                  size: 22.w,
                ),
              ),

              SizedBox(width: 14.w),

              // =================================================
              // TEXT
              // =================================================

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    Text(
                      'Disconnect',
                      style:
                      AppTypography
                          .bodyMedium
                          .copyWith(
                        color:
                        const Color(
                          0xffff403b,
                        ),
                        fontSize: 14.sp,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),
                    SizedBox(
                      height: 4.h,
                    ),
                    Text(
                      'Remove $_methodName connection',
                      style:
                      AppTypography
                          .bodyMedium
                          .copyWith(
                        color:
                        Colors.white54,
                        fontSize: 11.sp,
                        fontWeight:
                        FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================================================
  // MESSAGE
  // =========================================================

  void _showMessage(
      String message, {
        bool success = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          backgroundColor: success
              ? const Color(0xff1d8f42)
              : const Color(0xffd93636),
          behavior:
          SnackBarBehavior.floating,
          margin:
          EdgeInsets.all(16.w),
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              10.r,
            ),
          ),
        ),
      );
  }

  // =========================================================
  // BUILD
  // =========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // =====================================================
      // APP BAR
      // =====================================================

      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 17.w,
          ),
        ),
        title: Text(
          _pageTitle,
          style:
          AppTypography.bodyMedium
              .copyWith(
            color: Colors.white,
            fontSize: 14.sp,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ),

      // =====================================================
      // BODY
      // =====================================================

      body: Consumer<WalletController>(
        builder: (
            context,
            controller,
            child,
            ) {
          if (_isInitialLoading) {
            return const Center(
              child:
              CircularProgressIndicator(
                color:
                Color(0xffff1d73),
                strokeWidth: 2,
              ),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              physics:
              const BouncingScrollPhysics(),
              padding:
              EdgeInsets.fromLTRB(
                20.w,
                0,
                20.w,
                30.h,
              ),
              child: Column(
                children: [
                  // =================================================
                  // TOP ILLUSTRATION
                  // =================================================

                  _buildTopIllustration(),

                  // =================================================
                  // CONNECTED STATUS
                  // =================================================

                  if (_isEnabled) ...[
                    _buildStatus(),
                    SizedBox(height: 28.h),
                  ] else
                    SizedBox(height: 4.h),

                  // =================================================
                  // EMAIL
                  // =================================================

                  _buildEmailSection(),

                  SizedBox(height: 18.h),

                  // =================================================
                  // SAVE
                  // =================================================

                  _buildSaveButton(
                    controller,
                  ),

                  // =================================================
                  // DISCONNECT
                  // =================================================

                  if (_isEnabled) ...[
                    SizedBox(height: 14.h),
                    _buildDisconnectCard(
                      controller,
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }
}