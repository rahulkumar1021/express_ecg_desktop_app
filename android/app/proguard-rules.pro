# Add project specific ProGuard rules here.
# By default, the flags in this file are appended to flags specified
# in E:\Softwares\Android\adt-bundle-windows-x86_64-20140702\sdk/tools/proguard/proguard-android.txt
# You can edit the include path and order by changing the proguardFiles
# directive in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# Add any project specific keep options here:

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}
-ignorewarnings
-keep class android.support.v7.widget.** { *; }
# For enumeration classes, see http://proguard.sourceforge.net/manual/examples.html#enumerations
-keepclassmembers enum * {
    public static **[] values();
    public static ** valueOf(java.lang.String);
}
-keep class com.example.flutter_express_ecg_desktop_app.ArtemEcgDeviceBridge { public *; }
-keep class com.example.flutter_express_ecg_desktop_app.ArtemEcgUSBDeviceBridge { public *; }
-keep class com.example.flutter_express_ecg_desktop_app.ArtemEcgBluetoothDeviceBridge { public *; }

-keep class com.artem.artemecgdevice.usbhandshake.** { *; }