# Keep PulseTap JNI entry points
-keep class online.prinako.pulsetap.app.vision.VisionNative { *; }

# Keep Android services, receivers, and shortcut activity
-keep class online.prinako.pulsetap.app.service.** { *; }
-keep class online.prinako.pulsetap.app.schedule.** { *; }
-keep class online.prinako.pulsetap.app.shortcut.** { *; }
-keep class online.prinako.pulsetap.app.MainActivity { *; }
