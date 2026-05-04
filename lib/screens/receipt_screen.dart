import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/receipt_provider.dart';
import '../models/receipt.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReceiptProvider>().loadReceipts();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReceiptProvider>();
    final hasSearch = _searchController.text.isNotEmpty;
    final receipts = hasSearch ? provider.searchResults : provider.receipts;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('All Receipts',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: 'Search receipts',
                suffixIcon: hasSearch
                    ? IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          provider.searchReceipts('');
                          setState(() {});
                        },
                      )
                    : null,
              ),
              onChanged: (v) {
                provider.searchReceipts(v);
                setState(() {});
              },
            ),
            const SizedBox(height: 12),
            Expanded(
              child: receipts.isEmpty
                  ? Center(
                      child: Text(
                        hasSearch ? 'No results found' : 'No receipts yet',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.separated(
                      itemCount: receipts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) =>
                          _ReceiptListTile(receipt: receipts[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReceiptListTile extends StatelessWidget {
  final Receipt receipt;
  const _ReceiptListTile({required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: const Icon(Icons.receipt_long, color: Color(0xFF4D87A4)),
        title: Text(receipt.store),
        subtitle: Text(
            '${receipt.brand}  •  ${receipt.date}  •  €${receipt.totalPrice.toStringAsFixed(2)}'),
        trailing: Icon(
          receipt.isFavorite ? Icons.favorite : Icons.favorite_border,
          color: receipt.isFavorite ? Colors.red : Colors.grey,
        ),
        onTap: () =>
            Navigator.pushNamed(context, '/detail', arguments: receipt.id),
      ),
    );
  }
}
