/// Tracks whether ARCore object mode failed (emulator / missing ARCore APK).
class ArSessionSupport {
  ArSessionSupport._();

  static bool _arObjectModeUnavailable = false;

  static bool get canTryArObjectMode => !_arObjectModeUnavailable;

  static void markUnavailable() {
    _arObjectModeUnavailable = true;
  }
}
