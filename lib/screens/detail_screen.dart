import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/receipt.dart';
import '../providers/receipt_provider.dart';

class DetailScreen extends StatefulWidget {
  final int receiptId;
  const DetailScreen({super.key, required this.receiptId});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const _primaryBlue = Color(0xFF4D87A4);

  Receipt? _receipt;
  late TextEditingController _nameController;
  late TextEditingController _amountController;
  late TextEditingController _addressController;
  late TextEditingController _notesController;
  bool _isFavorite = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _amountController = TextEditingController();
    _addressController = TextEditingController();
    _notesController = TextEditingController();
    _loadReceipt();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadReceipt() async {
    final receipt = await context
        .read<ReceiptProvider>()
        .getReceiptById(widget.receiptId);
    if (mounted && receipt != null) {
      setState(() {
        _receipt = receipt;
        _isFavorite = receipt.isFavorite;
        _nameController.text = receipt.name ?? '';
        _amountController.text = receipt.amount.toString();
        _addressController.text = receipt.storeAddress;
        _notesController.text = receipt.notes;
        _loading = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    if (_receipt == null) return;
    await context.read<ReceiptProvider>().toggleFavorite(_receipt!);
    setState(() => _isFavorite = !_isFavorite);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(
              _isFavorite ? 'Added to favorites' : 'Removed from favorites')));
    }
  }

  Future<void> _save() async {
    if (_receipt == null) return;
    final updated = _receipt!.copyWith(
      name: _nameController.text.trim().isEmpty
          ? null
          : _nameController.text.trim(),
      amount: double.tryParse(_amountController.text) ?? _receipt!.amount,
      notes: _notesController.text.trim(),
      storeAddress: _addressController.text.trim(),
    );
    await context.read<ReceiptProvider>().updateReceipt(updated);
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Changes saved')));
    }
  }

  List<List<String>> _parseItems(String json) {
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        return decoded
            .whereType<List>()
            .map((e) => e.map((i) => i.toString()).toList())
            .toList();
      }
    } catch (_) {}
    return [];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Receipt Details',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: _primaryBlue,
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _receipt == null
              ? const Center(
                  child: Text('Receipt not found',
                      style: TextStyle(color: Colors.grey)))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Receipt #${_receipt!.id}',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineMedium
                                  ?.copyWith(fontWeight: FontWeight.bold)),
                          IconButton(
                            icon: Icon(
                              _isFavorite
                                  ? Icons.favorite
                                  : Icons.favorite_border,
                              color: Colors.red,
                              size: 28,
                            ),
                            onPressed: _toggleFavorite,
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      if (_receipt!.imagePath != null) ...[
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            File(_receipt!.imagePath!),
                            height: 200,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],

                      TextField(
                        controller: _nameController,
                        decoration:
                            const InputDecoration(labelText: 'Receipt name'),
                      ),
                      const SizedBox(height: 8),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('Brand: ${_receipt!.brand}',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),

                      TextField(
                        controller: _amountController,
                        decoration:
                            const InputDecoration(labelText: 'Amount (€)'),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                      ),
                      const SizedBox(height: 8),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text('Date: ${_receipt!.date}',
                            style: Theme.of(context).textTheme.bodyMedium),
                      ),

                      TextField(
                        controller: _addressController,
                        decoration:
                            const InputDecoration(labelText: 'Store address'),
                      ),
                      const SizedBox(height: 16),

                      ..._parseItems(_receipt!.itemsJson).asMap().entries.map(
                            (e) => Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 2),
                              child: Text(
                                  'Item: ${e.value.isNotEmpty ? e.value[0] : ''}, Price: ${e.value.length > 1 ? e.value[1] : ''}'),
                            ),
                          ),

                      if (_parseItems(_receipt!.itemsJson).isEmpty)
                        const Text('No items found',
                            style: TextStyle(color: Colors.grey)),

                      const SizedBox(height: 12),

                      TextField(
                        controller: _notesController,
                        decoration:
                            const InputDecoration(labelText: 'Notes'),
                        maxLength: 250,
                        maxLines: 3,
                      ),
                      const SizedBox(height: 16),

                      OutlinedButton(
                        onPressed: _save,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _primaryBlue,
                          side: const BorderSide(color: _primaryBlue),
                          backgroundColor: const Color(0xFFE0F2F8),
                        ),
                        child: const Text('Save Changes'),
                      ),
                      const SizedBox(height: 8),

                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                            backgroundColor: _primaryBlue,
                            foregroundColor: Colors.white),
                        child: const Text('Back'),
                      ),
                      const SizedBox(height: 80),
                    ],
                  ),
                ),
    );
  }
}
