import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/brand.dart';
import '../providers/brand_provider.dart';
import '../providers/receipt_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<BrandProvider>().loadBrands();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brandProvider = context.watch<BrandProvider>();
    final filtered = brandProvider.brands
        .where((b) => b.name.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Brands Overview',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search brands',
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
              ),
              onChanged: (v) => setState(() => _searchQuery = v),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: filtered.isEmpty
                  ? const Center(
                      child: Text('No brands found',
                          style: TextStyle(color: Colors.grey)))
                  : ListView.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, i) =>
                          _BrandCard(brand: filtered[i]),
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddBrandDialog(context),
        backgroundColor: const Color(0xFF4D87A4),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddBrandDialog(BuildContext context) {
    final controller = TextEditingController();
    bool showError = false;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Add Brand'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  labelText: 'Brand name',
                  errorText: showError ? 'Brand already exists or name is empty' : null,
                ),
                autofocus: true,
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel')),
            TextButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isEmpty) {
                  setDialogState(() => showError = true);
                  return;
                }
                final exists = context
                    .read<BrandProvider>()
                    .brands
                    .any((b) => b.name.toLowerCase() == name.toLowerCase());
                if (exists) {
                  setDialogState(() => showError = true);
                  return;
                }
                context.read<BrandProvider>().addBrand(name);
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Brand added successfully')));
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}

class _BrandCard extends StatelessWidget {
  final Brand brand;
  const _BrandCard({required this.brand});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.pushNamed(context, '/brand', arguments: brand.name),
        child: SizedBox(
          height: 60,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.grey),
                  onPressed: () => _confirmDelete(context),
                ),
                Expanded(
                  child: Text(brand.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyLarge),
                ),
                const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Delete ${brand.name}?'),
        content: Text(
            'This will permanently delete "${brand.name}" and all its receipts.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final receiptProvider = context.read<ReceiptProvider>();
              final brandProvider = context.read<BrandProvider>();
              final deletedReceipts =
                  await receiptProvider.getReceiptsByBrand(brand.name);
              await receiptProvider.deleteReceiptsByBrand(brand.name);
              await brandProvider.deleteBrand(brand);

              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${brand.name} deleted'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () async {
                        await brandProvider.addBrand(brand.name,
                            description: brand.description);
                        for (final r in deletedReceipts) {
                          await receiptProvider.addReceipt(r.copyWith(id: 0));
                        }
                      },
                    ),
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
