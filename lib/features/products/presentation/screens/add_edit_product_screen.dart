import 'dart:io';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/validators.dart';
import '../../domain/entities/product_entity.dart';
import '../providers/product_providers.dart';
import '../../../../features/auth/presentation/widgets/gradient_button.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final ProductEntity? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  ConsumerState<AddEditProductScreen> createState() => _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _categoryController;
  
  XFile? _selectedImage;
  String? _currentImageUrl;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.product?.name ?? '');
    _descriptionController = TextEditingController(text: widget.product?.description ?? '');
    _priceController = TextEditingController(text: widget.product?.price.toString() ?? '');
    _categoryController = TextEditingController(text: widget.product?.category ?? '');
    _currentImageUrl = widget.product?.imageUrl;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = pickedFile;
      });
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedImage == null && _currentImageUrl == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select an image'), backgroundColor: Colors.red),
        );
      }
      return;
    }

    // Cache Context-dependent objects before async gap
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    
    setState(() => _isLoading = true);

    try {
      String imageUrl = _currentImageUrl ?? '';

      if (_selectedImage != null) {
        imageUrl = await ref.read(productListProvider.notifier).uploadImage(_selectedImage!);
      }

      final product = ProductEntity(
        id: widget.product?.id ?? '',
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        imageUrl: imageUrl,
        category: _categoryController.text.trim(),
        isFavorite: widget.product?.isFavorite ?? false,
      );

      if (widget.product == null) {
        await ref.read(productListProvider.notifier).addProduct(product);
      } else {
        await ref.read(productListProvider.notifier).updateProduct(product);
      }

      // Check mounted before popping, but use cached navigator/messenger
      if (mounted) {
        navigator.pop();
        messenger.showSnackBar(
          const SnackBar(content: Text('Product saved successfully'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        messenger.showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  ImageProvider? _getImageProvider() {
    if (_selectedImage != null) {
      if (kIsWeb) {
        return NetworkImage(_selectedImage!.path); // On web, XFile.path is a blob URL usually, or we can use Image.network
        // Actually, for XFile on web, usage depends. 
        // cross_file says: path is valid.
        // But FileImage(File(path)) crashes on web because File is dart:io.
        // We need to use Image.network for blob: urls or readBytes.
        // Let's rely on NetworkImage for now as blob url is a network url.
        return NetworkImage(_selectedImage!.path);
      } else {
        return FileImage(File(_selectedImage!.path));
      }
    } else if (_currentImageUrl != null && _currentImageUrl!.isNotEmpty) {
      return NetworkImage(_currentImageUrl!);
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // ... UI build code ...
    // Need to insert _getImageProvider usage in Container decoration.
    // Since I can't partially match easily inside build, I'll rewrite the build method or logic block.
    // The previous replace_file_content for build was huge.
    // I previously replaced the whole file content basically.
    // Let me target the whole file again to be safe and consistent with previous full replacements.
    
    // Wait, replacing 'dart:io' import with conditional or usage is key.
    // But I used 'import dart:io' at top.
    // On web, importing dart:io is fine as long as we don't instantiate File, Platform etc at runtime?
    // Actually no, importing dart:io can cause issues if not conditional.
    // But Flutter provides a stubbed dart:io for web usually? 
    // Wait, the error was "Unsupported operation: Platform._operatingSystem". This happens when calling Platform.isAndroid etc on web.
    // FileImage(File(...)) uses dart:io File.
    // So I must avoid File(...) on web.
    
    final isEditing = widget.product != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Product' : 'Add Product', style: const TextStyle(color: AppTheme.textDark)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textDark),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(15),
                    image: _getImageProvider() != null
                        ? DecorationImage(image: _getImageProvider()!, fit: BoxFit.cover)
                        : null,
                  ),
                  child: _getImageProvider() == null
                      ? const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('Tap to add image', style: TextStyle(color: Colors.grey)),
                          ],
                        )
                      : null,
                ),
              ),
              const SizedBox(height: 24),
              // ... fields ...
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Name'),
                validator: Validators.validateName,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                decoration: const InputDecoration(labelText: 'Description'),
                validator: (val) => val != null && val.isNotEmpty ? null : 'Description is required',
                maxLines: 3,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: Validators.validatePrice,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _categoryController,
                decoration: const InputDecoration(labelText: 'Category'),
                validator: (val) => val != null && val.isNotEmpty ? null : 'Category is required',
              ),
              const SizedBox(height: 32),
              GradientButton(
                text: isEditing ? 'UPDATE PRODUCT' : 'ADD PRODUCT',
                onTap: _saveProduct,
                isLoading: _isLoading,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
