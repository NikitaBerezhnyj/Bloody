# flutter_local_notifications keeps what is scheduled as JSON read through Gson;
# without the generic signatures R8 makes that crash ("Missing type parameter").
-keepattributes Signature
-keep,allowobfuscation,allowshrinking class com.google.gson.reflect.TypeToken
-keep,allowobfuscation,allowshrinking class * extends com.google.gson.reflect.TypeToken
-keep class com.dexterous.** { *; }
