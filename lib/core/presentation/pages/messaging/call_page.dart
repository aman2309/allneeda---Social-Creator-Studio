import 'package:flutter/material.dart';

/// Call page showing active call interface
class CallPage extends StatelessWidget {
  final String contactName;
  final String phoneNumber;
  final String? contactAvatar;

  static const String fullScreenAsset =
      'assets/images/call/call_fullscreen.png';

  const CallPage({
    super.key,
    required this.contactName,
    required this.phoneNumber,
    this.contactAvatar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SizedBox.expand(
        child: GestureDetector(
          onTap: () {
            Navigator.pop(context);
          },
          child: Image.asset(CallPage.fullScreenAsset, fit: BoxFit.cover),
        ),
      ),
    );
  }
}
