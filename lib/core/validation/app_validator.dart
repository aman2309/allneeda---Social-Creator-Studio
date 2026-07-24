class AppValidator {
  const AppValidator._();

  static String? required(String value, String message) {
    if (value.trim().isEmpty) {
      return message;
    }

    return null;
  }

  static String? requiredImage(String image, String message) {
    if (image.trim().isEmpty) {
      return message;
    }

    return null;
  }

  static String? requiredBool(bool value, String message) {
    if (!value) {
      return message;
    }

    return null;
  }

  static String? minimumOptions(int count, {int minimum = 2, String? message}) {
    if (count < minimum) {
      return message ?? "Minimum $minimum options required";
    }

    return null;
  }

  static String? maxLength(
      String? value,
      int max,
      String field,
      ) {
    if ((value ?? "").trim().length > max) {
      return "$field cannot exceed $max characters";
    }
    return null;
  }
}
