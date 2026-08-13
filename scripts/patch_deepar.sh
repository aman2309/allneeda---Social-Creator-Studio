#!/bin/bash
# Patches the deepar_flutter_plus pub package to fix a crash-on-destroy NPE.
#
# DeepArPlugin.onDetachedFromEngine() unconditionally calls
# channel.setMethodCallHandler(null) / cameraXChannel.setMethodCallHandler(null),
# but those fields are only assigned once the activity attaches / DeepAR
# initializes. If the Flutter engine is torn down before that (e.g. an
# activity relaunch on a config change), it throws a NullPointerException
# and crashes the app. See upstream: https://github.com/Its-Ravi-Shah/deepar_flutter_plus
#
# Run this after `flutter pub get` (pub cache resets the file on every fetch).
# Usage: ./scripts/patch_deepar.sh

set -euo pipefail

PLUGIN_GLOB="$HOME/.pub-cache/hosted/pub.dev/deepar_flutter_plus-*"
PLUGIN_DIR=$(ls -d $PLUGIN_GLOB 2>/dev/null | sort -V | tail -n 1 || true)

if [ -z "$PLUGIN_DIR" ]; then
  echo "patch_deepar: deepar_flutter_plus not found in pub cache, run 'flutter pub get' first" >&2
  exit 1
fi

TARGET="$PLUGIN_DIR/android/src/main/java/com/deepar/ai/DeepArPlugin.java"

if [ ! -f "$TARGET" ]; then
  echo "patch_deepar: $TARGET not found" >&2
  exit 1
fi

if grep -q "channel != null" "$TARGET"; then
  echo "patch_deepar: already patched ($TARGET)"
  exit 0
fi

perl -0777 -pi -e 's/channel\.setMethodCallHandler\(null\);\s*\n\s*cameraXChannel\.setMethodCallHandler\(null\);/if (channel != null) {\n            channel.setMethodCallHandler(null);\n        }\n        if (cameraXChannel != null) {\n            cameraXChannel.setMethodCallHandler(null);\n        }/' "$TARGET"

if grep -q "channel != null" "$TARGET"; then
  echo "patch_deepar: patched $TARGET"
else
  echo "patch_deepar: patch failed, DeepArPlugin.java source may have changed upstream" >&2
  exit 1
fi
