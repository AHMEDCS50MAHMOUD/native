# ربط Firebase - ملخص سريع 🔥

## ✅ ما تم إعداده:

### 📁 الملفات المنشأة:
```
lib/core/firebase/
  ├── firebase_options.dart        → إعدادات Firebase (يتم تعديله تلقائياً)
  ├── firebase_service.dart        → خدمة Firebase الرئيسية
  └── firebase_examples.dart       → أمثلة استخدام Firebase

lib/main.dart                       → تم تحديثه مع Firebase initialization
lib/core/di/injection.dart          → تم تحديثه مع FirebaseService
```

---

## 🚀 الخطوات النهائية:

### 1. تثبيت FlutterFire CLI:
```bash
dart pub global activate flutterfire_cli
```

### 2. ربط المشروع بـ Firebase:
```bash
flutterfire configure
```

**ستُطلب منك:**
- اختيار حساب Google
- اختيار مشروع Firebase (أو إنشاء واحد جديد)
- اختيار المنصات (Android, iOS, Web)

**سيتم إنشاء:**
- `lib/core/firebase/firebase_options.dart` (تلقائياً)
- `google-services.json` في `android/app/`
- `GoogleService-Info.plist` في `ios/Runner/`

### 3. التحقق من الإعدادات:

```bash
# تحقق من أن كل المكتبات تم تحديثها
flutter pub get

# تحقق من عدم وجود أخطاء
flutter analyze
```

---

## 💡 كيفية الاستخدام في التطبيق:

### الوصول إلى Firebase Service:
```dart
import 'package:nativ/core/firebase/firebase_service.dart';

class MyScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // الوصول إلى Firebase Service من Provider
    final firebaseService = context.read<FirebaseService>();
    
    return ElevatedButton(
      onPressed: () async {
        // استخدام Firebase
        await firebaseService.signUp(email, password);
      },
      child: const Text('Sign Up'),
    );
  }
}
```

### أمثلة سريعة:

#### ✅ التحقق من المستخدم:
```dart
final firebaseService = context.read<FirebaseService>();
if (firebaseService.isAuthenticated) {
  print('User logged in: ${firebaseService.currentUser?.email}');
}
```

#### ✅ حفظ البيانات:
```dart
await firebaseService.firestore.collection('products').add({
  'name': 'Product',
  'price': 99.99,
});
```

#### ✅ الاستماع للتغييرات:
```dart
firebaseService.firestore.collection('products').snapshots().listen((snapshot) {
  // تحديث الواجهة في الوقت الفعلي
});
```

---

## 🔐 قواعد الأمان المهمة:

**في Firebase Console → Firestore → Rules:**

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // يجب أن يكون المستخدم مسجل الدخول
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

---

## 📚 ملفات مساعدة:

- **FIREBASE_SETUP.md** - دليل تفصيلي شامل
- **firebase_examples.dart** - أمثلة عملية للاستخدام

---

## ❓ أسئلة شائعة:

### س: كيف أتعامل مع أخطاء Firebase؟
```dart
try {
  await firebaseService.signIn(email, password);
} on FirebaseAuthException catch (e) {
  print('Error: ${e.message}');
} catch (e) {
  print('Unknown error: $e');
}
```

### س: كيف أستخدم Firebase في StatelessWidget؟
```dart
final firebaseService = Provider.of<FirebaseService>(context, listen: false);
```

### س: هل يمكنني استخدام Riverpod بدلاً من Provider؟
نعم! استبدل `MultiProvider` بـ `ProviderScope` في `main.dart`

---

## 🔗 روابط مفيدة:

- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firestore Best Practices](https://firebase.google.com/docs/firestore)

---

**تم الانتهاء! ✨ التطبيق جاهز للعمل مع Firebase**


