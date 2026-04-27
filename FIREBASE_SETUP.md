# دليل ربط Firebase مع تطبيق Nativ

## الخطوة 1: إعداد Firebase Project

### على Firebase Console:
1. اذهب إلى [Firebase Console](https://console.firebase.google.com/)
2. انقر "Create Project" وأدخل اسم المشروع `nativ`
3. اختر البلد والخيارات المفضلة
4. انقر Create Project

---

## الخطوة 2: تثبيت FirebaseCLI

```bash
# تثبيت Firebase CLI
npm install -g firebase-tools

# تسجيل الدخول
firebase login

# تحقق من التثبيت
firebase --version
```

---

## الخطوة 3: ربط المشروع بـ Firebase (FlutterFire CLI)

```bash
# تثبيت FlutterFire CLI
dart pub global activate flutterfire_cli

# ربط المشروع
flutterfire configure
```

اتبع الخطوات:
- اختر المشروع الذي أنشأته
- حدد المنصات: Android, iOS, Web (حسب احتياجك)
- سيتم إنشاء `firebase_options.dart` تلقائياً

---

## الخطوة 4: إضافة Google Services Files

### Android:
1. في Firebase Console اذهب إلى Project Settings
2. انسخ `google-services.json`
3. ضعه في `android/app/`

### iOS:
1. في Firebase Console اذهب إلى Project Settings
2. انسخ `GoogleService-Info.plist`
3. ضعه في `ios/Runner/`

---

## الخطوة 5: تفعيل الخدمات المطلوبة

### في Firebase Console:
1. **Authentication**:
   - Go to Authentication > Sign-in method
   - فعّل Email/Password

2. **Firestore Database**:
   - Go to Firestore Database
   - Create database
   - اختر Production mode
   - اختر الموقع الجغرافي

3. **Storage**:
   - Go to Storage
   - Create bucket

---

## الخطوة 6: استخدام Firebase في التطبيق

### المثال 1: التحقق من المستخدم (Auth)

```dart
import 'package:nativ/core/firebase/firebase_service.dart';

final firebaseService = FirebaseService();

// تسجيل مستخدم جديد
await firebaseService.signUp(email, password);

// تسجيل الدخول
await firebaseService.signIn(email, password);

// الحصول على المستخدم الحالي
final user = firebaseService.currentUser;

// تسجيل الخروج
await firebaseService.signOut();
```

### المثال 2: حفظ البيانات (Firestore)

```dart
final firebaseService = FirebaseService();

// إضافة منتج
await firebaseService.firestore.collection('products').add({
  'name': 'Product Name',
  'price': 100,
  'description': 'Product Description',
});

// الحصول على المنتجات
final products = await firebaseService.firestore.collection('products').get();

// تحديث المنتج
await firebaseService.firestore.collection('products').doc(id).update({
  'price': 200,
});

// حذف المنتج
await firebaseService.firestore.collection('products').doc(id).delete();
```

### المثال 3: رفع الصور (Storage)

```dart
import 'package:image_picker/image_picker.dart';

final firebaseService = FirebaseService();
final imagePicker = ImagePicker();

// اختيار الصورة
final XFile? image = await imagePicker.pickImage(source: ImageSource.gallery);

if (image != null) {
  // رفع الصورة
  final ref = firebaseService.storageRef('products/${image.name}');
  await ref.putFile(File(image.path));
  
  // الحصول على الرابط
  final url = await ref.getDownloadURL();
}
```

---

## القواعد الأمانية (Security Rules)

### Firestore:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Products - يمكن للجميع القراءة، فقط الـ Admin يمكنه الكتابة
    match /products/{document=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.token.admin == true;
    }
    
    // Users - كل مستخدم يرى بياناته فقط
    match /users/{userId} {
      allow read, write: if request.auth.uid == userId;
    }
  }
}
```

### Storage:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    // السماح برفع الصور للمستخدمين المسجلين
    match /products/{allPaths=**} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && request.auth.token.admin == true;
    }
  }
}
```

---

## الأخطاء الشائعة وحلولها

### ❌ خطأ: "Default FirebaseApp is not initialized"
**الحل**: تأكد من استدعاء `Firebase.initializeApp()` في `main()` قبل `runApp()`

### ❌ خطأ: "PlatformException: Sign in with Facebook disabled"
**الحل**: فعّل طريقة تسجيل الدخول في Firebase Console

### ❌ خطأ: "Missing google-services.json"
**الحل**: أضف الملف في `android/app/`

---

## مراجع مفيدة

- [Firebase Documentation](https://firebase.flutter.dev/)
- [FlutterFire GitHub](https://github.com/firebase/flutterfire)
- [Firebase Console](https://console.firebase.google.com/)


