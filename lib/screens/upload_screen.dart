import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/receipt.dart';
import '../providers/brand_provider.dart';
import '../providers/receipt_provider.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  static const _primaryBlue = Color(0xFF4D87A4);

  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _addressController = TextEditingController();
  final _noteController = TextEditingController();
  final _itemNameController = TextEditingController();
  final _itemPriceController = TextEditingController();

  String _selectedBrand = '';
  String _purchaseDate = '';
  File? _image;
  final List<MapEntry<String, String>> _items = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BrandProvider>().loadBrands();
    });
    _purchaseDate = _today();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _addressController.dispose();
    _noteController.dispose();
    _itemNameController.dispose();
    _itemPriceController.dispose();
    super.dispose();
  }

  String _today() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickImage() async {
    final picked =
        await ImagePicker().pickImage(source: ImageSource.camera);
    if (picked != null) setState(() => _image = File(picked.path));
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(primary: _primaryBlue),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _purchaseDate =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  void _addItem() {
    final name = _itemNameController.text.trim();
    final price = _itemPriceController.text.trim();
    if (name.isEmpty || price.isEmpty) return;
    setState(() {
      _items.add(MapEntry(name, price));
      _itemNameController.clear();
      _itemPriceController.clear();
    });
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Item added!')));
  }

  Future<void> _save() async {
    if (_selectedBrand.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a brand')));
      return;
    }
    final price = double.tryParse(_priceController.text);
    if (price == null) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enter a valid total price')));
      return;
    }

    final itemsJson = '[${_items.map((e) => '["${e.key}","${e.value}"]').join(',')}]';

    final receipt = Receipt(
      brand: _selectedBrand,
      date: _purchaseDate,
      amount: price,
      store: _selectedBrand,
      name: _nameController.text.trim().isEmpty ? null : _nameController.text.trim(),
      category: _addressController.text.trim(),
      notes: _noteController.text.trim(),
      purchaseDate: _purchaseDate,
      totalPrice: price,
      storeAddress: _addressController.text.trim(),
      itemsJson: itemsJson,
      imagePath: _image?.path,
    );

    final id = await context.read<ReceiptProvider>().addReceipt(receipt);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Receipt saved successfully!')));
      Navigator.pushNamed(context, '/detail', arguments: id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final brands = context.watch<BrandProvider>().brands;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Upload Receipt',
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center),
          const SizedBox(height: 16),

          ElevatedButton.icon(
            onPressed: _pickImage,
            icon: const Icon(Icons.camera_alt),
            label: const Text('Take Photo'),
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue, foregroundColor: Colors.white),
          ),

          if (_image != null) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(_image!, height: 200, fit: BoxFit.cover),
            ),
          ],

          const SizedBox(height: 16),

          TextField(
            controller: _nameController,
            decoration:
                const InputDecoration(labelText: 'Receipt name (optional)'),
          ),
          const SizedBox(height: 16),

          DropdownButtonFormField<String>(
            value: _selectedBrand.isEmpty ? null : _selectedBrand,
            decoration: const InputDecoration(labelText: 'Select a brand'),
            items: brands
                .map((b) =>
                    DropdownMenuItem(value: b.name, child: Text(b.name)))
                .toList(),
            onChanged: (v) => setState(() => _selectedBrand = v ?? ''),
          ),
          const SizedBox(height: 16),

          InkWell(
            onTap: _pickDate,
            child: InputDecorator(
              decoration: const InputDecoration(labelText: 'Purchase date'),
              child: Text(_purchaseDate),
            ),
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _priceController,
            decoration: const InputDecoration(labelText: 'Total price (€)'),
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
            ],
          ),
          const SizedBox(height: 16),

          TextField(
            controller: _addressController,
            decoration: const InputDecoration(labelText: 'Store address'),
          ),
          const SizedBox(height: 16),

          Text('Add items', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _itemNameController,
                  decoration: const InputDecoration(labelText: 'Item name'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _itemPriceController,
                  decoration: const InputDecoration(labelText: 'Price'),
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[\d.]'))
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _addItem,
                style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryBlue,
                    foregroundColor: Colors.white),
                child: const Text('+'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ..._items.asMap().entries.map((e) =>
              Text('${e.key + 1}. ${e.value.key}: €${e.value.value}')),

          const SizedBox(height: 16),

          TextField(
            controller: _noteController,
            decoration: const InputDecoration(labelText: 'Note'),
            maxLength: 250,
            maxLines: 3,
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
                backgroundColor: _primaryBlue, foregroundColor: Colors.white),
            child: const Text('Save Receipt'),
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
