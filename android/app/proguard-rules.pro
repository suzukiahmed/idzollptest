# Add project specific ProGuard rules here.
# You can control the set of applied configuration files using the
# proguardFiles setting in build.gradle.
#
# For more details, see
#   http://developer.android.com/guide/developing/tools/proguard.html

# If your project uses WebView with JS, uncomment the following
# and specify the fully qualified class name to the JavaScript interface
# class:
#-keepclassmembers class fqcn.of.javascript.interface.for.webview {
#   public *;
#}

# Uncomment this to preserve the line number information for
# debugging stack traces.
#-keepattributes SourceFile,LineNumberTable

# If you keep the line number information, uncomment this to
# hide the original source file name.
#-renamesourcefileattribute SourceFile

# Rules for PDF processing libraries
-dontwarn com.gemalto.jp2.JP2Decoder
-keep class com.gemalto.jp2.JP2Decoder { *; }

# Keep PDF processing related classes (read_pdf_text package)
-keep class com.tom_roush.** { *; }
-dontwarn com.tom_roush.**
-keep class org.apache.pdfbox.** { *; }
-dontwarn org.apache.pdfbox.**

# Keep classes for JPX filter
-keep class com.gemalto.** { *; }
-dontwarn com.gemalto.**

# Keep reflection used classes
-keepattributes Signature
-keepattributes *Annotation*

# Keep Firebase classes
-keep class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**

# Keep Google Services classes
-keep class com.google.android.gms.** { *; }
-dontwarn com.google.android.gms.**
