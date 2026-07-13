import 'package:flutter/material.dart';

enum ChallengeImageSource {
  camera,
  gallery,
}

Future<ChallengeImageSource?> showImageSourceBottomSheet(
    BuildContext context,
    ) {
  return showModalBottomSheet<ChallengeImageSource>(
    context: context,
    backgroundColor: const Color(0xff1B1B1B),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(22),
      ),
    ),

    builder: (_) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                ),

                title: const Text(
                  "Camera",
                  style: TextStyle(color: Colors.white),
                ),

                onTap: () {

                  Navigator.pop(
                    context,
                    ChallengeImageSource.camera,
                  );
                },
              ),

              ListTile(

                leading: const Icon(
                  Icons.photo_library,
                  color: Colors.white,
                ),

                title: const Text(
                  "Gallery",
                  style: TextStyle(color: Colors.white),
                ),

                onTap: () {
                  Navigator.pop(
                    context,
                    ChallengeImageSource.gallery,
                  );
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}