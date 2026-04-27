import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

class AddEditProductScreen extends StatefulWidget {
  final Product? product;
  const AddEditProductScreen({this.product, super.key});

  @override
  State<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends State<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _imageUrlController;
  late TextEditingController _descriptionController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _priceController = TextEditingController(text: widget.product?.price ?? '');
    _imageUrlController = TextEditingController(text: widget.product?.imageUrl ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final service = Provider.of<ProductService>(context, listen: false);
    final productData = Product(
      id: widget.product?.id ?? DateTime.now().toString(),
      name: _nameController.text,
      price: _priceController.text,
      imageUrl: _imageUrlController.text,
      description: _descriptionController.text,
    );

    if (widget.product == null) {
      service.addProduct(productData);
    } else {
      service.updateProduct(productData);
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.product == null ? 'إضافة منتج' : 'تعديل المنتج')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'اسم المنتج'),
                validator: (v) => v!.isEmpty ? 'يرجى إدخال الاسم' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'السعر'),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'يرجى إدخال السعر' : null,
              ),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(labelText: 'رابط الصورة'),
                validator: (v) => v!.isEmpty ? 'يرجى إدخال رابط الصورة' : null,
              ),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'الوصف'),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _saveForm,
                child: Text(widget.product == null ? 'إضافة' : 'حفظ التعديلات'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
