import '../models/product_model.dart';

class ProductService {
  // بيانات وهمية (Mock Data) بدلاً من Firebase
  final List<Product> _mockProducts = [
    Product(
      id: '1',
      name: 'قميص قطني كاجوال',
      price: '350',
      imageUrl: 'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=500',
      description: 'قميص قطني 100% مريح جداً للصيف.',
    ),
    Product(
      id: '2',
      name: 'بنطلون جينز أزرق',
      price: '550',
      imageUrl: 'https://images.unsplash.com/photo-1542272604-787c3835535d?w=500',
      description: 'بنطلون جينز عصري بجودة عالية.',
    ),
    Product(
      id: '3',
      name: 'سويت شيرت شتوي',
      price: '750',
      imageUrl: 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=500',
      description: 'سويت شيرت ثقيل مناسب للأجواء الباردة.',
    ),
    Product(
      id: '4',
      name: 'تي شيرت رياضي',
      price: '250',
      imageUrl: 'https://images.unsplash.com/photo-1581655353564-df123a1eb820?w=500',
      description: 'تي شيرت خفيف الوزن ومناسب للتمارين الرياضية.',
    ),
  ];

  Stream<List<Product>> getProducts() {
    // محاكاة تدفق البيانات
    return Stream.value(_mockProducts);
  }

  Future<void> addProduct(Product product) async {
    _mockProducts.add(product);
  }

  Future<void> updateProduct(Product product) async {
    int index = _mockProducts.indexWhere((p) => p.id == product.id);
    if (index != -1) _mockProducts[index] = product;
  }

  Future<void> deleteProduct(String id) async {
    _mockProducts.removeWhere((p) => p.id == id);
  }
}
