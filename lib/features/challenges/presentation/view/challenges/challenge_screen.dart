import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class ChallengeScreen extends StatelessWidget {

  const ChallengeScreen({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: const Color(0xff111111),

      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Challenge"),
      ),

      body: const Center(

        child: Text(
          "Challenge List",
          style: TextStyle(
            color: Colors.white,
          ),
        ),

      ),

    );

  }

}