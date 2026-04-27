# 🔥 خطوات تثبيت Firebase - دليل خطوة بخطوة

## ✅ ما تم إنجازه حتى الآن:

- ✅ تم إنشاء `firebase_service.dart` - خدمة Firebase الرئيسية
- ✅ تم تحديث `main.dart` مع Firebase initialization
- ✅ تم إضافة FirebaseService في Dependency Injection
- ✅ تم تثبيت جميع مكتبات Firebase

---

## 🚀 الخطوات المتبقية:

### الخطوة 1: اختر مشروع Firebase

تم العثور على 3 مشاريع Firebase:
```
1. fir-c7bdb (firebase)
2. gen-lang-client-0469191485 (Default Gemini Project)
3. native-90879 (Native) ✅ هذا الخيار الأفضل
```

### الخطوة 2: حدد المنصات المطلوبة

```
✔ Android
✔ iOS
✔ Web
✔ Windows (اختياري)
```

### الخطوة 3: شغل الأمر كاملاً

افتح Terminal وشغل:

```bash
# الطريقة الكاملة:
dart pub global run flutterfire_cli:flutterfire configure

# اختر المشروع: native-90879
# اختر المنصات: android, ios, web
```

---

## 📋 ما سيحدث تلقائياً:

1. **سيتم تحديث** `lib/core/firebase/firebase_options.dart` بالبيانات الصحيحة
2. **سيتم إنشاء** `android/app/google-services.json` 
3. **سيتم إنشاء** `ios/Runner/GoogleService-Info.plist`
4. **سيتم إنشاء** `web/firebase-config.js` (للويب)

---

## ❌ إذا حدثت مشكلة في التفاعل التفاعلي:

جرب هذه الأوامر:

```bash
# 1. امسح الملفات القديمة (إن وجدت)
rm -r lib/core/firebase

# 2. أعد التثبيت
dart pub global deactivate flutterfire_cli
dart pub global activate flutterfire_cli

# 3. جرب مرة أخرى
dart pub global run flutterfire_cli:flutterfire configure
```

---

## ✨ بعد الانتهاء:

```bash
# 1. تحديث المكتبات
flutter pub get

# 2. التحقق من الأخطاء
flutter analyze

# 3. تشغيل التطبيق
flutter run
```

---

## 📚 معلومات المشروع:

```
Project Name: nativ
Package: com.example.nativ (تقريباً)
Firebase Project: native-90879
Platforms: Android, iOS, Web
```

---

## 🆘 الدعم:

إذا واجهت مشاكل:

1. تأكد من تسجيل الدخول: `firebase login`
2. تحقق من الاتصال بالإنترنت
3. جرب في PowerShell كـ Administrator
4. احذف `.dart_tool` و `pubspec.lock` وأعد `flutter pub get`

---

**تم الإعداد! ⚠️ تحتاج فقط إلى تشغيل `dart pub global run flutterfire_cli:flutterfire configure`**


