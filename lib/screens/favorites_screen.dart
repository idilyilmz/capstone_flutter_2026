import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/receipt_provider.dart';
import '../models/receipt.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ReceiptProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<ReceiptProvider>().favorites;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Favorites', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 12),
            Expanded(
              child: favorites.isEmpty
                  ? const Center(
                      child: Text('No favorites yet',
                          style: TextStyle(color: Colors.grey)))
                  : ListView.separated(
                      itemCount: favorites.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, i) =>
                          _FavoriteTile(receipt: favorites[i]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  final Receipt receipt;
  const _FavoriteTile({required this.receipt});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        leading: const Icon(Icons.favorite, color: Colors.red),
        title: Text(receipt.store),
        subtitle: Text(
            '${receipt.brand}  •  ${receipt.date}  •  €${receipt.totalPrice.toStringAsFixed(2)}'),
        onTap: () =>
            Navigator.pushNamed(context, '/detail', arguments: receipt.id),
      ),
    );
  }
}
