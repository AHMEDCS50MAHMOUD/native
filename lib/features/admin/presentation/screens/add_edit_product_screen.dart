// lib/features/admin/presentation/screens/add_edit_product_screen.dart
// NATIV — Add/Edit Product with Cloudinary Upload (Web + Mobile)
import 'dart:convert';
import 'dart:io' show File;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/di/providers.dart';
import '../../../../core/theme/app_theme.dart';

class CloudinaryConfig {
  static const cloudName    = 'wt8bau01';
  static const uploadPreset = 'kcr8ynup';
  static const uploadUrl    = 'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}

class AddEditProductScreen extends ConsumerStatefulWidget {
  final String? productId;
  const AddEditProductScreen({super.key, this.productId});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey      = GlobalKey<FormState>();
  final _nameCtrl     = TextEditingController();
  final _descCtrl     = TextEditingController();
  final _priceCtrl    = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _stockCtrl    = TextEditingController();

  XFile?  _imageFile; // استخدام XFile بدلاً من File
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

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked != null) setState(() => _imageFile = picked);
  }

  Future<String?> _uploadToCloudinary(XFile file) async {
    setState(() => _uploadingImg = true);
    try {
      final request = http.MultipartRequest('POST', Uri.parse(CloudinaryConfig.uploadUrl))
        ..fields['upload_preset'] = CloudinaryConfig.uploadPreset;

      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        request.files.add(http.MultipartFile.fromBytes('file', bytes, filename: file.name));
      } else {
        request.files.add(await http.MultipartFile.fromPath('file', file.path));
      }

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

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (!_isEdit && _imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('من فضلك اختر صورة للمنتج')));
      return;
    }
    setState(() => _loading = true);
    try {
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
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_isEdit ? 'تم تحديث المنتج ✅' : 'تم إضافة المنتج ✅')));
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('خطأ: $e'), backgroundColor: NativColors.error));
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
            style: const TextStyle(color: NativColors.cream, fontSize: 14, letterSpacing: 3, fontWeight: FontWeight.w300)),
      ),
      body: Form(
        key: _formKey,
        child: ListView(padding: const EdgeInsets.all(20), children: [
          GestureDetector(
            onTap: _loading ? null : _pickImage,
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                color: NativColors.blackCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _imageFile != null ? NativColors.gold.withOpacity(0.5) : NativColors.blackBorder, width: 0.5),
              ),
              clipBehavior: Clip.antiAlias,
              child: _uploadingImg
                  ? const Center(child: CircularProgressIndicator(color: NativColors.gold, strokeWidth: 1))
                  : _imageFile != null
                      ? Stack(fit: StackFit.expand, children: [
                          kIsWeb 
                            ? Image.network(_imageFile!.path, fit: BoxFit.cover)
                            : Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                          Positioned(bottom: 8, right: 8,
                              child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                  decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(6)),
                                  child: const Text('تغيير', style: TextStyle(color: NativColors.black, fontSize: 12, fontWeight: FontWeight.bold)))),
                        ])
                      : _existingImageUrl != null
                          ? Stack(fit: StackFit.expand, children: [
                              Image.network(_existingImageUrl!, fit: BoxFit.cover),
                              Positioned(bottom: 8, right: 8,
                                  child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(color: NativColors.gold, borderRadius: BorderRadius.circular(6)),
                                      child: const Text('تغيير', style: TextStyle(color: NativColors.black, fontSize: 12, fontWeight: FontWeight.bold)))),
                            ])
                          : const Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Icon(Icons.add_photo_alternate_outlined, color: NativColors.creamDim, size: 30),
                              SizedBox(height: 10),
                              Text('اضغط لاختيار صورة', style: TextStyle(color: NativColors.creamMuted, fontSize: 13)),
                            ]),
            ),
          ),
          const SizedBox(height: 20),
          _buildField(_nameCtrl, 'اسم المنتج', 'مثال: تيشيرت أوفرسايز'),
          const SizedBox(height: 16),
          _buildField(_descCtrl, 'الوصف', 'وصف المنتج...', maxLines: 3),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _buildField(_priceCtrl, 'السعر', '0', isNumber: true, suffix: 'جنيه')),
            const SizedBox(width: 12),
            Expanded(child: _buildField(_stockCtrl, 'المخزون', '0', isNumber: true, suffix: 'قطعة')),
          ]),
          const SizedBox(height: 16),
          _buildField(_categoryCtrl, 'الفئة', 'مثال: تيشيرتات'),
          const SizedBox(height: 32),
          GestureDetector(
            onTap: _loading ? null : _save,
            child: Container(
              height: 52,
              decoration: BoxDecoration(color: _loading ? NativColors.goldDark : NativColors.gold, borderRadius: BorderRadius.circular(10)),
              child: Center(child: _loading ? const CircularProgressIndicator(color: NativColors.black) : Text(_isEdit ? 'تحديث المنتج' : 'إضافة المنتج', style: const TextStyle(color: NativColors.black, fontWeight: FontWeight.bold))),
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, String hint, {bool isNumber = false, int maxLines = 1, String? suffix}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label.toUpperCase(), style: const TextStyle(color: NativColors.creamDim, fontSize: 10, letterSpacing: 2)),
      const SizedBox(height: 8),
      TextFormField(
        controller: ctrl,
        maxLines: maxLines,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
        style: const TextStyle(color: NativColors.cream),
        decoration: InputDecoration(hintText: hint, suffixText: suffix, suffixStyle: const TextStyle(color: NativColors.creamDim)),
        validator: (v) => v == null || v.trim().isEmpty ? 'هذا الحقل مطلوب' : null,
      ),
    ]);
  }
}
