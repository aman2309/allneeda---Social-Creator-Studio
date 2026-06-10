import 'package:flutter/material.dart';

class CustomGifLoader extends StatelessWidget {
  const CustomGifLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Image.asset(
        'assets/gif/loader.gif',
        width: 80,
        height: 80,
      ),
    );
  }
}