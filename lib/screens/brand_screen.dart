import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/receipt.dart';
import '../providers/receipt_provider.dart';

class BrandScreen extends StatefulWidget {
  final String brand;
  const BrandScreen({super.key, required this.brand});

  @override
  State<BrandScreen> createState() => _BrandScreenState();
}

class _BrandScreenState extends State<BrandScreen> {
  List<Receipt> _receipts = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReceipts();
  }

  Future<void> _loadReceipts() async {
    final receipts = await context
        .read<ReceiptProvider>()
        .getReceiptsByBrand(widget.brand);
    if (mounted) setState(() { _receipts = receipts; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.brand),
        backgroundColor: const Color(0xFF4D87A4),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _receipts.isEmpty
              ? const Center(
                  child: Text('No receipts for this brand',
                      style: TextStyle(color: Colors.grey)))
              : ListView.separated(
                  padding: const EdgeInsets.all(12),
                  itemCount: _receipts.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) => _ReceiptTile(
                    receipt: _receipts[i],
                    onDeleted: _loadReceipts,
                  ),
                ),
    );
  }
}

class _ReceiptTile extends StatelessWidget {
  final Receipt receipt;
  final VoidCallback onDeleted;
  const _ReceiptTile({required this.receipt, required this.onDeleted});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        title: Text(receipt.store),
        subtitle: Text('${receipt.date}  •  €${receipt.totalPrice.toStringAsFixed(2)}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              receipt.isFavorite ? Icons.favorite : Icons.favorite_border,
              color: receipt.isFavorite ? Colors.red : Colors.grey,
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.grey),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
        onTap: () => Navigator.pushNamed(context, '/detail',
            arguments: receipt.id),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete receipt?'),
        content: Text('Delete receipt from ${receipt.store}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<ReceiptProvider>().deleteReceipt(receipt.id);
              onDeleted();
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
