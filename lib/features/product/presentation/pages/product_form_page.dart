import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shop_awan/helper/gap.dart';
import '../../domain/entities/product.dart';
import '../providers/product_provider.dart';
import '../../../../core/utils/validators.dart';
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
  late final TextEditingController _discounCtrl;
  late final TextEditingController _brandCtrl;
  late final TextEditingController _stockCtrl;
  String _category = 'smartphones';
  Product? _editProduct;
  bool _isEdit = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async{
      context.read<ProductProvider>().fetchCategories();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_isEdit) {
      _editProduct = ModalRoute.of(context)?.settings.arguments as Product?;
      _isEdit = _editProduct != null;
      _titleCtrl = TextEditingController(text: _editProduct?.title ?? '');
      _descCtrl = TextEditingController(text: _editProduct?.description ?? '');
      _priceCtrl = TextEditingController(
          text: _editProduct != null ? _editProduct!.price.toString() : '');
      _brandCtrl = TextEditingController(text: _editProduct?.brand ?? '');
      _stockCtrl = TextEditingController(
          text: _editProduct != null ? _editProduct!.stock.toString() : '');
      if (_editProduct != null) _category = _editProduct!.category;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    _priceCtrl.dispose();
    _brandCtrl.dispose();
    _stockCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final product = ProductModel(
      id: _editProduct?.id ?? 0,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      price: double.parse(_priceCtrl.text),
      discountPercentage: double.parse(_discounCtrl.text),
      rating: _editProduct?.rating ?? 0.0,
      stock: int.parse(_stockCtrl.text),
      brand: _brandCtrl.text.trim(),
      category: _category,
      thumbnail: _editProduct?.thumbnail ?? 'https://i.dummyjson.com/data/products/1/thumbnail.jpg',
      images: _editProduct?.images ?? [],
    );

    final provider = context.read<ProductProvider>();
    final ok = _isEdit
        ? await provider.updateProduct(product)
        : await provider.createProduct(product);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(ok
            ? _isEdit ? 'Product updated!' : 'Product added!'
            : provider.errorMessage),
        backgroundColor: ok ? Colors.green : Colors.red,
      ));
      if (ok) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit ? 'Edit product' : 'Add product',
          style: const TextStyle(
              color: Colors.black87, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _buildField(
              controller: _titleCtrl,
              label: 'Product name',
              hint: 'e.g. iPhone 14 Pro',
              validator: (v) => Validators.required(v, fieldName: 'Product name'),
            ),
            Gap.v(16),
            _buildField(
              controller: _priceCtrl,
              label: 'Price (USD)',
              hint: '0.00',
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              prefixText: '\$ ',
              validator: Validators.price,
            ),
            Gap.v(16),
            _buildField(
              controller: _brandCtrl,
              label: 'Brand',
              hint: 'e.g. Apple',
              validator: (v) => Validators.required(v, fieldName: 'Brand'),
            ),
            Gap.v(16),
            // Category dropdown
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Category',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.black87)),
                Gap.v(6),
                Consumer<ProductProvider>(builder: (context, provider, _) {
                  return DropdownButtonFormField<String>(
                    value: _category,
                    decoration: _inputDecoration(hint: ''),
                    items: provider.categories.map((c) => DropdownMenuItem(
                      value: c,
                      child: Text(c, style: const TextStyle(fontSize: 14)),
                    )).toList(),
                    onChanged: (v) => setState(() => _category = v!),
                  );
                })

              ],
            ),
            Gap.v(16),
            _buildField(
              controller: _stockCtrl,
              label: 'Stock',
              hint: '0',
              keyboardType: TextInputType.number,
              validator: Validators.stock,
            ),
            Gap.v(16),
            _buildField(
              controller: _descCtrl,
              label: 'Description',
              hint: 'Describe the product...',
              maxLines: 4,
              validator: (v) => Validators.minLength(v, 10, fieldName: 'Description'),
            ),
            Gap.v(32),
            Consumer<ProductProvider>(
              builder: (_, provider, __) => SizedBox(
                width: double.infinity,
                height: 50,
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
                              color: Colors.white, strokeWidth: 2),
                        )
                      : Text(
                          _isEdit ? 'Save changes' : 'Add product',
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required String hint,
    String? prefixText,
    TextInputType? keyboardType,
    int maxLines = 1,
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
          validator: validator,
          decoration: _inputDecoration(hint: hint, prefixText: prefixText),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration({required String hint, String? prefixText}) {
    return InputDecoration(
      hintText: hint,
      prefixText: prefixText,
      hintStyle: const TextStyle(color: Colors.grey, fontSize: 14),
      filled: true,
      fillColor: const Color(0xFFF8F8F8),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFFF6B35)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}
