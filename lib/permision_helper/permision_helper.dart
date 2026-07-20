import 'package:permission_handler/permission_handler.dart';

class PermissionHelper {
  static Future<bool> request(Permission permission) async {
    final status = await permission.request();

    if (status.isGranted || status.isLimited) {
      return true;
    }

    if (status.isPermanentlyDenied) {
      await openAppSettings();
    }

    return false;
  }
}

///use like this
//final granted = await PermissionHelper.request(Permission.camera);
//
// if (granted) {
//   // proceed
// }
