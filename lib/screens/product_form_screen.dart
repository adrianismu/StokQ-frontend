import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/product_provider.dart';
import '../models/product.dart';
import '../widgets/custom_form_field.dart';
import '../utils/helpers.dart';
import '../utils/constants.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({super.key, this.product});

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _skuController = TextEditingController();
  final _nameController = TextEditingController();
  final _stockController = TextEditingController();
  final _priceController = TextEditingController();

  bool get isEditing => widget.product != null;

  @override
  void initState() {
    super.initState();
    if (isEditing) {
      _skuController.text = widget.product!.sku;
      _nameController.text = widget.product!.name;
      _stockController.text = widget.product!.stock.toString();
      _priceController.text = widget.product!.price.toString();
    } else {
      // Generate SKU for new product
      _skuController.text = AppHelpers.generateSku();
    }
  }

  @override
  void dispose() {
    _skuController.dispose();
    _nameController.dispose();
    _stockController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _handleSave() async {
    if (_formKey.currentState!.validate()) {
      final productProvider = Provider.of<ProductProvider>(context, listen: false);
      
      final product = Product(
        id: isEditing ? widget.product!.id : 0,
        sku: _skuController.text.trim(),
        name: _nameController.text.trim(),
        stock: int.parse(_stockController.text),
        price: double.parse(_priceController.text),
      );

      bool success;
      if (isEditing) {
        success = await productProvider.updateProduct(widget.product!.id, product);
      } else {
        success = await productProvider.addProduct(product);
      }

      if (mounted) {
        if (success) {
          AppHelpers.showSnackBar(
            context, 
            isEditing ? 'Product updated successfully' : 'Product created successfully'
          );
          Navigator.of(context).pop();
        } else {
          AppHelpers.showSnackBar(
            context, 
            productProvider.errorMessage,
            isError: true,
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isEditing ? 'Edit Product' : 'Add Product',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: const Color(0xFF1976D2),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Info
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFF1976D2).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      isEditing ? Icons.edit : Icons.add_box,
                      color: const Color(0xFF1976D2),
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        isEditing 
                            ? 'Update product information below'
                            : 'Fill in the details to add a new product',
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF1976D2),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 24),
              
              // SKU Field
              CustomTextFormField(
                label: 'Product SKU',
                hintText: 'Enter unique product SKU',
                controller: _skuController,
                prefixIcon: const Icon(Icons.qr_code),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9_-]')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product SKU';
                  }
                  if (value.length > AppConstants.maxSkuLength) {
                    return 'SKU cannot exceed ${AppConstants.maxSkuLength} characters';
                  }
                  if (!AppHelpers.isValidSku(value)) {
                    return 'SKU can only contain letters, numbers, dashes, and underscores';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Product Name Field
              CustomTextFormField(
                label: 'Product Name',
                hintText: 'Enter product name',
                controller: _nameController,
                prefixIcon: const Icon(Icons.inventory_2),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter product name';
                  }
                  if (value.length > AppConstants.maxProductNameLength) {
                    return 'Name cannot exceed ${AppConstants.maxProductNameLength} characters';
                  }
                  return null;
                },
              ),
              
              const SizedBox(height: 20),
              
              // Stock and Price Row
              Row(
                children: [
                  Expanded(
                    child: CustomTextFormField(
                      label: 'Stock Quantity',
                      hintText: '0',
                      controller: _stockController,
                      keyboardType: TextInputType.number,
                      prefixIcon: const Icon(Icons.inventory),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter stock quantity';
                        }
                        final stock = int.tryParse(value);
                        if (stock == null || stock < 0) {
                          return 'Please enter a valid stock quantity';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomTextFormField(
                      label: 'Price (Rp)',
                      hintText: '0',
                      controller: _priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      prefixIcon: const Icon(Icons.attach_money),
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                      ],
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter price';
                        }
                        final price = double.tryParse(value);
                        if (price == null || price <= 0) {
                          return 'Please enter a valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 32),
              
              // Action Buttons
              Column(
                children: [
                  Consumer<ProductProvider>(
                    builder: (context, productProvider, child) {
                      return CustomButton(
                        text: isEditing ? 'Update Product' : 'Save Product',
                        onPressed: _handleSave,
                        isLoading: productProvider.isLoading,
                        width: double.infinity,
                        height: 52,
                        icon: Icon(
                          isEditing ? Icons.update : Icons.save,
                          size: 20,
                        ),
                      );
                    },
                  ),
                  
                  const SizedBox(height: 12),
                  
                  CustomButton(
                    text: 'Cancel',
                    onPressed: () => Navigator.of(context).pop(),
                    backgroundColor: Colors.grey[300],
                    textColor: Colors.black87,
                    width: double.infinity,
                    height: 48,
                    icon: const Icon(
                      Icons.cancel,
                      size: 20,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Helper Text
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Colors.amber,
                      size: 20,
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'SKU must be unique for each product. Stock and price can be updated later.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber,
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
}
