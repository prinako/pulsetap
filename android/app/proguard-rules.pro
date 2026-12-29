# Keep PulseTap JNI entry points
-keep class com.pulsetap.app.vision.VisionNative { *; }

# Keep Android services, receivers, and shortcut activity
-keep class com.pulsetap.app.service.** { *; }
-keep class com.pulsetap.app.schedule.** { *; }
-keep class com.pulsetap.app.shortcut.** { *; }
-keep class com.pulsetap.app.MainActivity { *; }
