# LinguaTomo only bundles the Japanese text recogniser. The Flutter plugin
# contains optional branches for these scripts, so R8 may safely ignore them.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.korean.**

# ML Kit discovers its registrars through manifest metadata and reflection.
# Firebase's bundled consumer rule keeps the classes but not their no-arg
# constructors, which R8 full mode strips; TextRecognition then fails to
# initialise in release builds only (debug builds skip R8). Keep the
# constructor so on-device OCR works in the signed release bundle.
-keep class * implements com.google.firebase.components.ComponentRegistrar { <init>(); }
