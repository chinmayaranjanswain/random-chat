# Flutter ProGuard rules for release builds
# Keep Flutter wrappers
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Bluetooth classes for flutter_blue_plus
-keep class com.pauldemarco.flutter_blue.** { *; }
-keep class com.boskokg.flutter_blue_plus.** { *; }

# Keep permission_handler classes
-keep class com.baseflow.permissionhandler.** { *; }
