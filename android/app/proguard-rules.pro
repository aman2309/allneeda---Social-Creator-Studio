# ============================================
# KEEP EVERYTHING - NO OBFUSCATION
# ============================================

# Keep all classes, methods, and fields
-keep class ** { *; }
-keep interface ** { *; }
-keep enum ** { *; }

# Don't obfuscate anything
-dontobfuscate

# Don't optimize
-dontoptimize

# Don't preverify
-dontpreverify

# Don't shrink (remove unused code)
-dontshrink

# Keep all attributes
-keepattributes *

# Suppress all warnings
-dontwarn **
-dontnote **
