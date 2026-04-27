
// ============================================================
// lib/features/admin/presentation/screens/add_edit_product_screen.dart
// ==========================================================import 'package:flutter/cupertino.dart';

import 'package:dartz/dartz.dart';
import 'package:flutter/cupertino.dart' show GlobalKey, FormState, BuildContext, Widget, EdgeInsets, Column, SizedBox, Icon, Text, Size, TextEditingController, BorderRadius, Border, BoxDecoration, Image, BoxFit, ClipRRect, MainAxisAlignment, Container, GestureDetector, TextInputType, Expanded, Row, ListView, Form;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';

import '../../../../core/constants/app_strings.dart' show AppStrings;
import '../../../../core/di/providers.dart';
import '../../../../core/error/failures.dart';
import '../../../products/domain/entities/product.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _stockCtrl = TextEditingController();

  File? _imageFile;
  String? _existingImageUrl;
  bool _loading = false;
  bool get _isEdit => widget.productId != null;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _categoryCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 75);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  Future<String?> _uploadImage(File file) async {
    final ref = FirebaseStorage.instance
        .ref('products/${DateTime.now().millisecondsSinceEpoch}.jpg');
    await ref.putFile(file);
    return await ref.getDownloadURL();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('من فضلك اختر صورة للمنتج')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      String imageUrl = _existingImageUrl ?? '';
      if (_imageFile != null) {
        imageUrl = await _uploadImage(_imageFile!) ?? imageUrl;
      }

      final product = Product(
        id: widget.productId ?? '',
        name: _nameCtrl.text.trim(),
        description: _descCtrl.text.trim(),
        price: double.parse(_priceCtrl.text.trim()),
        category: _categoryCtrl.text.trim(),
        imageUrl: imageUrl,
        stockQuantity: int.parse(_stockCtrl.text.trim()),
        createdAt: DateTime.now(),
      );

      Either<Failure, void> result;
      if (_isEdit) {
        result = await ref.read(updateProductUseCaseProvider).call(product);
      } else {
        result = await ref.read(addProductUseCaseProvider).call(product);
      }

      result.fold(
            (failure) => ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failure.message))),
            (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(_isEdit ? 'تم تحديث المنتج ✅' : 'تم إضافة المنتج ✅')),
          );
          context.pop();
        },
      );
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('خطأ: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? AppStrings.editProduct : AppStrings.addProduct),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Image picker
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                height: 180,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                      color: Theme.of(context).colorScheme.outline.withOpacity(0.3)),
                ),
                child: _imageFile != null
                    ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(_imageFile!, fit: BoxFit.cover,
                        width: double.infinity))
                    : _existingImageUrl != null
                    ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(_existingImageUrl!,
                        fit: BoxFit.cover, width: double.infinity))
                    : const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate_outlined, size: 40),
                    SizedBox(height: 8),
                    Text('اضغط لاختيار صورة'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: AppStrings.productName,
                  prefixIcon: Icon(Icons.label_outline)),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'ادخل اسم المنتج' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                  labelText: AppStrings.productDescription,
                  prefixIcon: Icon(Icons.description_outlined)),
              maxLines: 3,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _priceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: AppStrings.productPrice,
                        prefixIcon: Icon(Icons.attach_money),
                        suffixText: 'جنيه'),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'ادخل السعر';
                      if (double.tryParse(v) == null) return 'رقم غير صحيح';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _stockCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'المخزون',
                        prefixIcon: Icon(Icons.inventory_outlined)),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'ادخل الكمية';
                      if (int.tryParse(v) == null) return 'رقم غير صحيح';
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _categoryCtrl,
              decoration: const InputDecoration(
                  labelText: AppStrings.productCategory,
                  prefixIcon: Icon(Icons.category_outlined)),
              validator: (v) =>
              v == null || v.trim().isEmpty ? 'ادخل الفئة' : null,
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _loading ? null : _save,
              icon: _loading
                  ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.save),
              label: const Text(AppStrings.save),
              style: FilledButton.styleFrom(
                  minimumSize: const Size(double.infinity, 52)),
            ),
          ],
        ),
      ),
    );
  }
}
