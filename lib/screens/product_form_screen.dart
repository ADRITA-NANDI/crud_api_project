import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

class ProductFormScreen extends StatefulWidget {
  final Product? product;

  const ProductFormScreen({
    super.key,
    this.product,
  });

  bool get isEditing => product != null;

  @override
  State<ProductFormScreen> createState() =>
      _ProductFormScreenState();
}

class _ProductFormScreenState
    extends State<ProductFormScreen> {
  final formKey = GlobalKey<FormState>();

  late TextEditingController nameController;
  late TextEditingController codeController;
  late TextEditingController imageController;
  late TextEditingController qtyController;
  late TextEditingController unitPriceController;
  late TextEditingController totalPriceController;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    nameController = TextEditingController(
      text: product?.productName ?? '',
    );

    codeController = TextEditingController(
      text: product?.productCode.toString() ?? '',
    );

    imageController = TextEditingController(
      text: product?.img ?? '',
    );

    qtyController = TextEditingController(
      text: product?.qty.toString() ?? '',
    );

    unitPriceController = TextEditingController(
      text: product?.unitPrice.toString() ?? '',
    );

    totalPriceController = TextEditingController(
      text: product?.totalPrice.toString() ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    codeController.dispose();
    imageController.dispose();
    qtyController.dispose();
    unitPriceController.dispose();
    totalPriceController.dispose();

    super.dispose();
  }

  Future<void> saveProduct() async {
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    final product = Product(
      id: widget.product?.id,
      productName: nameController.text.trim(),
      productCode: int.parse(codeController.text),
      img: imageController.text.trim(),
      qty: int.parse(qtyController.text),
      unitPrice: int.parse(unitPriceController.text),
      totalPrice: int.parse(totalPriceController.text),
    );

    try {
      if (widget.isEditing) {
        await ApiService.updateProduct(product);
      } else {
        await ApiService.createProduct(product);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.isEditing
                ? 'Product updated successfully'
                : 'Product created successfully',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Operation failed: $e'),
        ),
      );
    }
  }

  Widget buildField({
    required TextEditingController controller,
    required String label,
    TextInputType keyboardType =
        TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) {
          if (value == null ||
              value.trim().isEmpty) {
            return 'Please enter $label';
          }

          return null;
        },
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.isEditing
              ? 'Edit Product'
              : 'Add Product',
        ),
      ),

      body: Form(
        key: formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              buildField(
                controller: nameController,
                label: 'Product Name',
              ),

              buildField(
                controller: codeController,
                label: 'Product Code',
                keyboardType:
                TextInputType.number,
              ),

              buildField(
                controller: imageController,
                label: 'Image URL',
              ),

              buildField(
                controller: qtyController,
                label: 'Quantity',
                keyboardType:
                TextInputType.number,
              ),

              buildField(
                controller: unitPriceController,
                label: 'Unit Price',
                keyboardType:
                TextInputType.number,
              ),

              buildField(
                controller: totalPriceController,
                label: 'Total Price',
                keyboardType:
                TextInputType.number,
              ),

              const SizedBox(height: 10),

              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed:
                  isSaving ? null : saveProduct,
                  child: isSaving
                      ? const SizedBox(
                    width: 24,
                    height: 24,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    widget.isEditing
                        ? 'Update Product'
                        : 'Add Product',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}