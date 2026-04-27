import 'package:nativ/core/firebase/firebase_service.dart';

/// مثال على استخدام Firebase Service
/// Delete this file بعد فهمك للطريقة

class FirebaseExamples {
  static final firebaseService = FirebaseService();

  // Authentication Examples
  static Future<void> authenticationExamples() async {
    // 1️⃣ تسجيل مستخدم جديد
    try {
      final userCredential = await firebaseService.signUp(
        'user@example.com',
        'password123',
      );
      print('User created: ${userCredential.user?.email}');
    } catch (e) {
      print('Sign up error: $e');
    }

    // 2️⃣ تسجيل الدخول
    try {
      final userCredential = await firebaseService.signIn(
        'user@example.com',
        'password123',
      );
      print('Signed in: ${userCredential.user?.email}');
    } catch (e) {
      print('Sign in error: $e');
    }

    // 3️⃣ الحصول على المستخدم الحالي
    final user = firebaseService.currentUser;
    print('Current user: ${user?.email}');

    // 4️⃣ التحقق من تسجيل الدخول
    final isLoggedIn = firebaseService.isAuthenticated;
    print('Is authenticated: $isLoggedIn');

    // 5️⃣ تسجيل الخروج
    await firebaseService.signOut();
    print('Signed out');
  }

  // Firestore Examples
  static Future<void> firestoreExamples() async {
    // 1️⃣ إضافة مستند جديد (منتج)
    try {
      final docRef = await firebaseService.firestore
          .collection('products')
          .add({
        'name': 'Flutter App',
        'price': 99.99,
        'description': 'Amazing Flutter Application',
        'category': 'Electronics',
        'createdAt': DateTime.now(),
      });
      print('Product added with ID: ${docRef.id}');
    } catch (e) {
      print('Add product error: $e');
    }

    // 2️⃣ الحصول على جميع المنتجات
    try {
      final snapshot =
          await firebaseService.firestore.collection('products').get();
      for (var doc in snapshot.docs) {
        print('Product: ${doc.data()}');
      }
    } catch (e) {
      print('Get products error: $e');
    }

    // 3️⃣ الحصول على منتج واحد
    try {
      final doc = await firebaseService.firestore
          .collection('products')
          .doc('product_id')
          .get();
      if (doc.exists) {
        print('Product data: ${doc.data()}');
      }
    } catch (e) {
      print('Get product error: $e');
    }

    // 4️⃣ تحديث منتج
    try {
      await firebaseService.firestore
          .collection('products')
          .doc('product_id')
          .update({
        'price': 79.99,
        'updatedAt': DateTime.now(),
      });
      print('Product updated');
    } catch (e) {
      print('Update product error: $e');
    }

    // 5️⃣ حذف منتج
    try {
      await firebaseService.firestore
          .collection('products')
          .doc('product_id')
          .delete();
      print('Product deleted');
    } catch (e) {
      print('Delete product error: $e');
    }

    // 6️⃣ الاستماع للتغييرات في الوقت الفعلي
    firebaseService.firestore
        .collection('products')
        .snapshots()
        .listen((snapshot) {
      for (var doc in snapshot.docs) {
        print('Product (Real-time): ${doc.data()}');
      }
    });

    // 7️⃣ الاستعلام مع شروط
    try {
      final snapshot = await firebaseService.firestore
          .collection('products')
          .where('price', isLessThan: 100)
          .get();
      print('Products under 100: ${snapshot.docs.length}');
    } catch (e) {
      print('Query error: $e');
    }

    // 8️⃣ الترتيب والتحديد
    try {
      final snapshot = await firebaseService.firestore
          .collection('products')
          .orderBy('price', descending: false)
          .limit(10)
          .get();
      print('Top 10 cheapest products: ${snapshot.docs.length}');
    } catch (e) {
      print('Sorted query error: $e');
    }
  }

  // Storage Examples
  static Future<void> storageExamples() async {
    // 1️⃣ رفع ملف
    // final file = File('path/to/file');
    // try {
    //   final ref = firebaseService.storageRef('products/image1.jpg');
    //   await ref.putFile(file);
    //   print('File uploaded');
    // } catch (e) {
    //   print('Upload error: $e');
    // }

    // 2️⃣ الحصول على رابط التحميل
    try {
      final ref = firebaseService.storageRef('products/image1.jpg');
      final url = await ref.getDownloadURL();
      print('Download URL: $url');
    } catch (e) {
      print('Get URL error: $e');
    }

    // 3️⃣ حذف ملف
    try {
      final ref = firebaseService.storageRef('products/image1.jpg');
      await ref.delete();
      print('File deleted');
    } catch (e) {
      print('Delete error: $e');
    }

    // 4️⃣ الحصول على معلومات الملف
    try {
      final ref = firebaseService.storageRef('products/image1.jpg');
      final metadata = await ref.getMetadata();
      print('File size: ${metadata.size}');
      print('Content type: ${metadata.contentType}');
    } catch (e) {
      print('Get metadata error: $e');
    }
  }
}

