# 📱 إدراج بيانات Firebase يدويًا

إذا واجهت مشاكل مع `flutterfire configure`، يمكنك إدراج البيانات يدويًا.

## الخطوة 1: احصل على بيانات مشروعك

### من Firebase Console:

1. اذهب إلى: https://console.firebase.google.com/
2. اختر المشروع **native-90879**
3. اذهب إلى **Project Settings** (⚙️)
4. انسخ المعلومات التالية:

```
- Project ID: _______________
- API Key: _______________
- Messaging Sender ID: _______________
```

---

## الخطوة 2: للـ Android

### احصل على google-services.json:

1. في Firebase Console → Project Settings
2. انسخ القسم **Android** → **Download google-services.json**
3. ضعه في: `android/app/google-services.json`

### ثم عدّل firebase_options.dart:

```dart
static const FirebaseOptions android = FirebaseOptions(
  apiKey: 'YOUR_ANDROID_API_KEY',           // from google-services.json
  appId: '1:YOUR_SENDER_ID:android:YOUR_ID', // from google-services.json
  messagingSenderId: 'YOUR_SENDER_ID',      // copy from above
  projectId: 'native-90879',                // your project id
  storageBucket: 'native-90879.appspot.com', // your-project.appspot.com
);
```

---

## الخطوة 3: للـ iOS

### احصل على GoogleService-Info.plist:

1. في Firebase Console → Project Settings
2. انسخ القسم **iOS** → **Download GoogleService-Info.plist**
3. ضعه في: `ios/Runner/GoogleService-Info.plist`

### في Xcode:
1. افتح `ios/Runner.xcworkspace`
2. اسحب الملف `GoogleService-Info.plist` إلى Xcode
3. اختر "Copy if needed"

### ثم عدّل firebase_options.dart:

```dart
static const FirebaseOptions ios = FirebaseOptions(
  apiKey: 'YOUR_IOS_API_KEY',
  appId: '1:YOUR_SENDER_ID:ios:YOUR_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'native-90879',
  storageBucket: 'native-90879.appspot.com',
  iosBundleId: 'com.example.nativ',
);
```

---

## الخطوة 4: للـ Web (اختياري)

### احصل على Firebase Config:

1. في Firebase Console → Project Settings
2. اختر Web App (إذا لم توجد، أضفها)
3. انسخ الـ config

### في index.html:

```html
<!-- حول -->
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-app.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-auth.js"></script>
<script src="https://www.gstatic.com/firebasejs/10.0.0/firebase-firestore.js"></script>

<!-- أضف هذا قبل </head> -->
<script>
  const firebaseConfig = {
    apiKey: "YOUR_WEB_API_KEY",
    authDomain: "native-90879.firebaseapp.com",
    projectId: "native-90879",
    storageBucket: "native-90879.appspot.com",
    messagingSenderId: "YOUR_SENDER_ID",
    appId: "1:YOUR_SENDER_ID:web:YOUR_ID"
  };
  firebase.initializeApp(firebaseConfig);
</script>
```

### في firebase_options.dart:

```dart
static const FirebaseOptions web = FirebaseOptions(
  apiKey: 'YOUR_WEB_API_KEY',
  appId: '1:YOUR_SENDER_ID:web:YOUR_ID',
  messagingSenderId: 'YOUR_SENDER_ID',
  projectId: 'native-90879',
  authDomain: 'native-90879.firebaseapp.com',
  storageBucket: 'native-90879.appspot.com',
);
```

---

## ملف firebase_options.dart النهائي:

```dart
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'YOUR_WEB_API_KEY',
    appId: '1:YOUR_SENDER_ID:web:YOUR_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'native-90879',
    authDomain: 'native-90879.firebaseapp.com',
    storageBucket: 'native-90879.appspot.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'YOUR_ANDROID_API_KEY',
    appId: '1:YOUR_SENDER_ID:android:YOUR_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'native-90879',
    storageBucket: 'native-90879.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: '1:YOUR_SENDER_ID:ios:YOUR_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'native-90879',
    storageBucket: 'native-90879.appspot.com',
    iosBundleId: 'com.example.nativ',
  );
}
```

---

## ✅ بعد الإدراج اليدوي:

```bash
# 1. تحديث المكتبات
flutter pub get

# 2. تنظيف البناء
flutter clean

# 3. تشغيل التطبيق
flutter run
```

---

## 📖 موارد إضافية:

- [Firebase Console](https://console.firebase.google.com/)
- [FlutterFire Docs](https://firebase.flutter.dev/)
- [Cloud Firestore](https://firebase.google.com/docs/firestore)


