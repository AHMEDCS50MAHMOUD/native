// lib/features/admin/presentation/screens/add_edit_product_screen.dart
// NATIV — Add/Edit Product with Cloudinary Upload
import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_theme.dart';


// ─── Cloudinary Config ────────────────────────────────────────
class CloudinaryConfig {
  static const cloudName    = 'wt8bau01';
  static const uploadPreset = 'kcr8ynup';
  static const uploadUrl    =
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState
    extends ConsumerState<AddEditProductScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _priceCtrl    = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _stockCtrl    = TextEditingController();

  File?   _imageFile;
  String? _existingImageUrl;
  bool    _loading       = false;
  bool    _uploadingImg  = false;
  bool    get _isEdit    => widget.productId != null;

  @override
  void initState() {
    super.initState();
    if (_isEdit) _loadProduct();
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose(); _priceCtrl.dispose();
    _categoryCtrl.dispose(); _stockCtrl.dispose();
    super.dispose();
  }

  void _loadProduct() {
    final products = ref.read(productsApiProvider).valueOrNull ?? [];
    final p = products.where((x) => x.id == widget.productId).firstOrNull;
    if (p != null) {
      _nameCtrl.text     = p.name;
      _descCtrl.text     = p.description;
      _priceCtrl.text    = p.price.toString();
      _categoryCtrl.text = p.category;
      _stockCtrl.text    = p.stockQuantity.toString();
      setState(() => _existingImageUrl = p.imageUrl);
    }
  }

  // ─── Pick image ───────────────────────────────────────────────
  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _imageFile = File(picked.path));
  }

  // ─── Upload to Cloudinary ─────────────────────────────────────
  Future<String?> _uploadToCloudinary(File file) async {
    setState(() => _uploadingImg = true);
    try {
      final request = http.MultipartRequest(
          'POST', Uri.parse(CloudinaryConfig.uploadUrl))
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', file.path));

      final response = await request.send();
      final body     = await response.stream.bytesToString();
      final json     = jsonDecode(body) as Map<String, dynamic>;

      if (response.statusCode == 200) {
        return json['secure_url'] as String?;
      } else {
        throw Exception(json['error']?['message'] ?? 'Upload failed');
      }
    } finally {
      if (mounted) setState(() => _uploadingImg = false);
    }
  }

  // ─── Save product ─────────────────────────────────────────────
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('من فضلك اختر صورة للمنتج'),
              backgroundColor: NativColors.blackCard));
      return;
    }
    setState(() => _loading = true);
    try {
      // Upload image if new one selected
      String imageUrl = _existingImageUrl ?? '';
      if (_imageFile != null) {
        final uploaded = await _uploadToCloudinary(_imageFile!);
        if (uploaded == null) throw Exception('فشل رفع الصورة');
        imageUrl = uploaded;
      }

      final data = {
        'name':          _nameCtrl.text.trim(),
        'description':   _descCtrl.text.trim(),
        'price':         double.parse(_priceCtrl.text.trim()),
        'category':      _categoryCtrl.text.trim(),
        'imageUrl':      imageUrl,
        'stockQuantity': int.parse(_stockCtrl.text.trim()),
      };

      if (_isEdit) {
        await ref.read(updateProductProvider).call(widget.productId!, data);
      } else {
        await ref.read(addProductProvider).call(data);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text(_isEdit ? 'تم تحديث المنتج ✅' : 'تم إضافة المنتج ✅'),
            backgroundColor: NativColors.blackCard));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'),
              backgroundColor: NativColors.error));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NativColors.black,
      appBar: AppBar(
        backgroundColor: NativColors.black,
        title: Text(_isEdit ? AppStrings.editProduct : AppStrings.addProduct,
            style: const TextStyle(color: NativColors.cream, fontSize: 14,
                letterSpacing: 3, fontWeight: FontWeight.w300)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [

          // ─── Image Picker ───────────────────────────────────
          GestureDetector(
            onTap: _loading ? null : _pickImage,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: NativColors.blackCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: _imageFile != null
                        ? NativColors.gold.withOpacity(0.5)
                        : NativColors.blackBorder,
                    width: 0.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: _uploadingImg
                  ? const Center(child: Column(
                  mainAxisAlignment: MainAxisAlignment.center, children: [
                CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1),
                SizedBox(height: 12),
                Text('جاري رفع الصورة...', style: TextStyle(color: NativColors.creamMuted)),
              ]))
                  : _imageFile != null
                  ? Stack(fit: StackFit.expand, children: [
                Image.file(_imageFile!, fit: BoxFit.cover),
                Positioned(bottom: 8, right: 8,
                    child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(6)),
                        child: const Text('تغيير', style: TextStyle(color: NativColors.black, fontSize: 12, fontWeight: FontWeight.w600)))),
              ])
                  : _existingImageUrl != null
                  ? Stack(fit: StackFit.expand, children: [
                Image.network(_existingImageUrl!, fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => const Icon(Icons.image_not_supported, color: NativColors.creamDim)),
                Positioned(bottom: 8, right: 8,
                    child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(6)),
                        child: const Text('تغيير', style: TextStyle(color: NativColors.black, fontSize: 12, fontWeight: FontWeight.w600)))),
              ])
                  : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Container(width: 56, height: 56,
                    decoration: BoxDecoration(shape: BoxShape.circle,
                        border: Border.all(color: NativColors.blackBorder)),
                    child: const Icon(Icons.add_photo_alternate_outlined, color: NativColors.creamDim, size: 24)),
                const SizedBox(height: 10),
                const Text('اضغط لاختيار صورة', style: TextStyle(color: NativColors.creamMuted, fontSize: 13)),
                const SizedBox(height: 4),
                const Text('JPG / PNG / WEBP', style: TextStyle(color: NativColors.creamDim, fontSize: 11, letterSpacing: 1)),
              ]),
            ),
          ),
          const SizedBox(height: 20),

          // ─── Fields ─────────────────────────────────────────
          _buildLabel('اسم المنتج'),
          const SizedBox(height: 8),
          TextFormField(controller: _nameCtrl,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(hintText: 'مثال: تيشيرت أوفرسايز'),
              validator: (v) => v == null || v.trim().isEmpty ? 'ادخل اسم المنتج' : null),
          const SizedBox(height: 16),

          _buildLabel('الوصف'),
          const SizedBox(height: 8),
          TextFormField(controller: _descCtrl, maxLines: 3,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(hintText: 'وصف المنتج...')),
          const SizedBox(height: 16),

          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildLabel('السعر'),
              const SizedBox(height: 8),
              TextFormField(controller: _priceCtrl, keyboardType: TextInputType.number,
                  style: const TextStyle(color: NativColors.cream),
                  decoration: const InputDecoration(hintText: '0', suffixText: 'جنيه',
                      suffixStyle: TextStyle(color: NativColors.creamDim)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'ادخل السعر';
                    if (double.tryParse(v) == null) return 'رقم غير صحيح';
                    return null;
                  }),
            ])),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _buildLabel('المخزون'),
              const SizedBox(height: 8),
              TextFormField(controller: _stockCtrl, keyboardType: TextInputType.number,
                  style: const TextStyle(color: NativColors.cream),
                  decoration: const InputDecoration(hintText: '0', suffixText: 'قطعة',
                      suffixStyle: TextStyle(color: NativColors.creamDim)),
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return 'ادخل الكمية';
                    if (int.tryParse(v) == null) return 'رقم غير صحيح';
                    return null;
                  }),
            ])),
          ]),
          const SizedBox(height: 16),

          _buildLabel('الفئة'),
          const SizedBox(height: 8),
          TextFormField(controller: _categoryCtrl,
              style: const TextStyle(color: NativColors.cream),
              decoration: const InputDecoration(hintText: 'مثال: تيشيرتات'),
              validator: (v) => v == null || v.trim().isEmpty ? 'ادخل الفئة' : null),
          const SizedBox(height: 32),

          // ─── Save Button ─────────────────────────────────────
          GestureDetector(
            onTap: _loading ? null : _save,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              height: 52,
              decoration: BoxDecoration(
                  color: _loading ? NativColors.goldDark : NativColors.gold,
                  borderRadius: BorderRadius.circular(10)),
              child: Center(child: _loading
                  ? const SizedBox(width: 20, height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: NativColors.black))
                  : Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.save_outlined, color: NativColors.black, size: 18),
                const SizedBox(width: 8),
                Text(_isEdit ? 'تحديث المنتج' : 'إضافة المنتج',
                    style: const TextStyle(color: NativColors.black, fontSize: 15,
                        fontWeight: FontWeight.w600, letterSpacing: 1)),
              ])),
            ),
          ),
          const SizedBox(height: 20),
        ]),
      ),
    );
  }

  Widget _buildLabel(String text) => Text(text.toUpperCase(),
      style: const TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 2));
}