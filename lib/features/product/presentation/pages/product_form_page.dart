import 'dart:io';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shop_awan/helper/gap.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../../data/models/product_model.dart';

class ProductFormPage extends StatefulWidget {
  const ProductFormPage({super.key});

  @override
  State<ProductFormPage> createState() => _ProductFormPageState();
}

class _ProductFormPageState extends State<ProductFormPage> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _discountCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _ratingCtrl;

  String _category = 'smartphones';
  Product? _editProduct;
  bool _isEdit = false;
  File? _pickedImage;
  String? _existingImagePath;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().fetchCategories();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      _editProduct = ModalRoute.of(context)?.settings.arguments as Product?;
      _isEdit = _editProduct != null;

      _titleCtrl = TextEditingController(text: _editProduct?.title ?? '');
      _descCtrl = TextEditingController(text: _editProduct?.description ?? '');
      _priceCtrl = TextEditingController(
          text: _editProduct != null
              ? _editProduct!.price.toStringAsFixed(2)
              : '');
      _discountCtrl = TextEditingController(
          text: _editProduct?.discountPercentage != null
              ? _editProduct!.discountPercentage.toStringAsFixed(0)
              : '0');
      _brandCtrl = TextEditingController(text: _editProduct?.brand ?? '');
      _stockCtrl = TextEditingController(
          text: _editProduct != null ? _editProduct!.stock.toString() : '1');
      _ratingCtrl = TextEditingController(
        text: _editProduct != null ? _editProduct!.rating.toString() : '',
      );

      if (_editProduct != null) {
        _category = _editProduct!.category;
        _existingImagePath = _editProduct!.thumbnail;
      }
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _discountCtrl.dispose();
    _brandCtrl.dispose();
    _stockCtrl.dispose();
    _ratingCtrl.dispose();
    super.dispose();
  }

  bool get hasChanges {
    if (_isEdit) return false;

    final controllers = [
      _titleCtrl,
      _descCtrl,
      _priceCtrl,
      _brandCtrl,
      _ratingCtrl,
    ];

    final hasText = controllers.any(
      (c) => c.text.trim().isNotEmpty,
    );

    return hasText || _existingImagePath != null;
  }

  Future<bool> _confirmExit() async {
    if (!hasChanges) return true;

    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text('Keluar?'),
            content: const Text(
              'Semua data form akan hilang',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Batal'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text('Keluar'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final source = await _showImageSourceSheet();
    if (source == null) return;

    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    // Salin ke app documents dir supaya path permanen
    final dir = await getApplicationDocumentsDirectory();
    final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final saved = await File(picked.path).copy('${dir.path}/$fileName');

    setState(() {
      _pickedImage = saved;
      _existingImagePath = saved.path;
    });
  }

  Future<ImageSource?> _showImageSourceSheet() {
    return showModalBottomSheet<ImageSource>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined,
                    color: Color(0xFFFF6B35)),
                title: const Text('Take a photo'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined,
                    color: Color(0xFFFF6B35)),
                title: const Text('Choose from gallery'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        ),
      ),
    );
  }

  int get _currentQty => int.tryParse(_stockCtrl.text) ?? 1;

  void _changeQty(int delta) {
    final next = (_currentQty + delta).clamp(0, 9999);
    _stockCtrl.text = next.toString();
    _stockCtrl.selection =
        TextSelection.collapsed(offset: _stockCtrl.text.length);
  }

  Future<void> _submit() async {
    // Cek image wajib
    if (_existingImagePath == null && _pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please select a product image'),
        backgroundColor: Colors.red,
      ));
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    final imagePath = _pickedImage?.path ?? _existingImagePath ?? '';

    final product = ProductModel(
      id: _editProduct?.id ?? 0,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.parse(_priceCtrl.text),
      discountPercentage: double.tryParse(_discountCtrl.text.trim()) ?? 0.0,
      rating: double.parse(_ratingCtrl.text.trim()),
      stock: int.parse(_stockCtrl.text),
      brand: _brandCtrl.text.trim(),
      category: _category,
      thumbnail: imagePath,
      images: _editProduct?.images ?? [],
    );

    print(product.toJson());

    final provider = context.read<ProductProvider>();
    final ok = _isEdit
        ? await provider.updateProduct(product)
        : await provider.createProduct(product);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? (_isEdit ? 'Product updated!' : 'Product added!')
            : provider.errorMessage),
        backgroundColor: ok ? Colors.green : Colors.red,
      ));
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) async{
        if(didPop) return;
        final shouldPop = await _confirmExit();

        if(!context.mounted) return;

        if(shouldPop & context.mounted){
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          titleSpacing: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black87),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            _isEdit ? 'Edit product' : 'Add product',
            style: const TextStyle(
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.only(bottom: 40),
            children: [
              _buildImageSection(),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Gap.v(20),
                    _buildField(
                      controller: _titleCtrl,
                      label: 'Product name',
                      hint: 'e.g. iPhone 14 Pro',
                      maxLength: 50,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Product name is required';
                        }
                        if (v.trim().length > 50) return 'Max 50 characters';
                        return null;
                      },
                    ),
                    Gap.v(16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildField(
                            controller: _brandCtrl,
                            label: 'Brand',
                            hint: 'e.g. Apple',
                            maxLength: 30,
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Brand is required';
                              }
                              if (v.trim().length > 30) {
                                return 'Max 30 characters';
                              }
                              return null;
                            },
                          ),
                        ),
                        Gap.h(12),
                        Expanded(child: _buildCategoryDropdown()),
                      ],
                    ),
                    Gap.v(16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildField(
                            controller: _priceCtrl,
                            label: 'Price',
                            hint: '0.00',
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            prefixWidget: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 14),
                              child: Text('\$',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600)),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Price is required';
                              }
                              final n = double.tryParse(v);
                              if (n == null) return 'Invalid number';
                              if (n <= 0) return 'Must be > 0';
                              return null;
                            },
                          ),
                        ),
                        Gap.h(12),
                        Expanded(
                          child: _buildField(
                            controller: _discountCtrl,
                            label: 'Discount',
                            hint: '0',
                            keyboardType: const TextInputType.numberWithOptions(
                                decimal: true),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d+\.?\d{0,2}')),
                            ],
                            suffixWidget: const Padding(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 14),
                              child: Text('%',
                                  style: TextStyle(
                                      fontSize: 14,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w600)),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return null; // optional
                              }
                              final n = double.tryParse(v);
                              if (n == null) return 'Invalid number';
                              if (n < 0) return 'Cannot be negative';
                              if (n > 100) return 'Max 100%';
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    Gap.v(16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildQtyStepper()),
                        Gap.h(12),
                        Expanded(child: _buildRatingPicker()),
                      ],
                    ),
                    Gap.v(16),
                    _buildField(
                      controller: _descCtrl,
                      label: 'Description',
                      hint: 'Describe the product...',
                      maxLines: 6,
                      maxLength: 300,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Description is required';
                        }
                        if (v.trim().length < 10) return 'At least 10 characters';
                        if (v.trim().length > 300) return 'Max 150 characters';
                        return null;
                      },
                    ),
                    Gap.v(32),
                    Consumer<ProductProvider>(
                      builder: (_, provider, __) => SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: provider.isSubmitting ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFFF6B35),
                            foregroundColor: Colors.white,
                            disabledBackgroundColor: Colors.orange.shade200,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          child: provider.isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                      color: Colors.white, strokeWidth: 2))
                              : Text(_isEdit ? 'Save changes' : 'Add product',
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    final hasImage = _pickedImage != null || _existingImagePath != null;

    return GestureDetector(
      onTap: hasImage ? null : _pickImage,
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Image or placeholder
            if (hasImage)
              _pickedImage != null
                  // Gambar baru yang baru dipilih
                  ? Image.file(_pickedImage!, fit: BoxFit.cover)
                  // thumbnail — bisa path lokal atau URL
                  : _existingImagePath!.startsWith('http')
                      ? Image.network(
                          _existingImagePath!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        )
                      : Image.file(
                          File(_existingImagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _imagePlaceholder(),
                        )
            else
              _imagePlaceholder(),

            if (hasImage)
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.orange.shade500,
                      shape: BoxShape.circle,
                    ),
                    child:
                        const Icon(Icons.edit, color: Colors.white, size: 18),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Padding(
      padding: const EdgeInsets.all(15.0),
      child: DottedBorder(
        borderType: BorderType.RRect,
        radius: const Radius.circular(16),
        dashPattern: const [8, 4],
        color: Colors.orange.shade600,
        strokeWidth: 2,
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            color: Colors.orange.shade50,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.add_photo_alternate_outlined,
                  size: 56, color: Colors.orange.shade600),
              Gap.v(12),
              Text('Select image',
                  style:
                      TextStyle(fontSize: 14, color: Colors.orange.shade600)),
              Gap.v(4),
              Text('Tap to choose a photo',
                  style:
                      TextStyle(fontSize: 12, color: Colors.orange.shade600)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Category',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87)),
        Gap.v(6),
        Consumer<ProductProvider>(
          builder: (context, provider, _) {
            final cats = provider.categories;
            // pastikan value valid
            final safeValue = cats.contains(_category)
                ? _category
                : (cats.isNotEmpty ? cats.first : null);
            return DropdownButtonFormField<String>(
              value: safeValue,
              isExpanded: true,
              decoration: _inputDecoration(hint: 'Pick'),
              items: cats
                  .map((c) => DropdownMenuItem(
                        value: c,
                        child: Text(c,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13)),
                      ))
                  .toList(),
              onChanged: (v) => setState(() => _category = v!),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            );
          },
        ),
      ],
    );
  }

  Widget _buildQtyStepper() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Qty',
            style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87)),
        Gap.v(6),
        TextFormField(
          controller: _stockCtrl,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
          decoration: _inputDecoration(hint: '').copyWith(
            contentPadding: EdgeInsets.zero,
            prefixIcon: _qtyButton(Icons.remove, () => _changeQty(-1)),
            suffixIcon: _qtyButton(Icons.add, () => _changeQty(1)),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Required';
            final n = int.tryParse(v);
            if (n == null) return 'Invalid';
            if (n < 0) return '≥ 0';
            return null;
          },
        ),
      ],
    );
  }

  Widget _qtyButton(IconData icon, VoidCallback onTap) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Icon(icon, size: 18, color: const Color(0xFFFF6B35)),
      ),
    );
  }

  Widget _buildRatingPicker() {
    return _buildField(
      controller: _ratingCtrl,
      label: 'Rating',
      hint: '0.0',
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,1}')),
      ],
      validator: (v) {
        if (v == null || v.trim().isEmpty) return 'Rating is required';
        final n = double.tryParse(v);
        if (n == null) return 'Invalid number';
        if (n < 0) return 'Min 0';
        if (n > 5) return 'Max 5';
        return null;
      },
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    int maxLines = 1,
    int? maxLength,
    Widget? prefixWidget,
    Widget? suffixWidget,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Colors.black87)),
        Gap.v(6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          maxLength: maxLength,
          inputFormatters: inputFormatters,
          validator: validator,
          decoration: _inputDecoration(hint: hint).copyWith(
            prefixIconConstraints:
                prefixWidget != null ? const BoxConstraints() : null,
            prefixIcon: prefixWidget,
            suffixIconConstraints:
                suffixWidget != null ? const BoxConstraints() : null,
            suffixIcon: suffixWidget,
            counterText: maxLength != null ? null : '',
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE0E0E0))),
      focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFFF6B35))),
      errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red)),
      focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.red)),
    );
  }
}
