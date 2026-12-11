import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import '../models/product_item.dart';

class OptimizedCatalogPage extends StatefulWidget {
  const OptimizedCatalogPage({super.key});

  @override
  State<OptimizedCatalogPage> createState() => _OptimizedCatalogPageState();
}

class _OptimizedCatalogPageState extends State<OptimizedCatalogPage> {
  late final List<ProductItem> _sortedProducts;
  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<int> _favoriteCount = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    // Optimasi 1: sorting cukup sekali saat inisialisasi
    _sortedProducts = generateDummyProducts(500)
      ..sort((a, b) => a.price.compareTo(b.price));
  }

  @override
  void dispose() {
    // Optimasi 2: bersihkan controller & notifier
    _scrollController.dispose();
    _favoriteCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    developer.log(
      'OptimizedCatalogPage build dijalankan (cukup sekali)',
      name: 'OptimizedPage',
    );

    return Column(
      children: [
        Container(
          color: Colors.green.shade50,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Optimasi 3: isolasi repaint animasi
              const RepaintBoundary(
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                // Optimasi 4: hanya teks ini yang rebuild
                child: ValueListenableBuilder<int>(
                  valueListenable: _favoriteCount,
                  builder: (context, count, _) {
                    developer.log(
                      'Rebuild hanya counter favorit: $count',
                      name: 'OptimizedPage',
                    );
                    return Text(
                      'Favorit: $count | Lazy List (500 item)',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    );
                  },
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  _favoriteCount.value++;
                },
                child: const Text('Tambah (+)'),
              ),
            ],
          ),
        ),
        Expanded(
          // Optimasi 5: lazy loading
          child: ListView.builder(
            controller: _scrollController,
            itemCount: _sortedProducts.length,
            itemExtent: 96,
            itemBuilder: (context, index) {
              return _OptimizedProductCard(item: _sortedProducts[index]);
            },
          ),
        ),
      ],
    );
  }
}

class _OptimizedProductCard extends StatelessWidget {
  final ProductItem item;

  const _OptimizedProductCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Card(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        elevation: 1,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                // Optimasi 6: batasi resolusi decode gambar
                child: Image.network(
                  item.imageUrl,
                  width: 64,
                  height: 64,
                  cacheWidth: 128,
                  cacheHeight: 128,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return const SizedBox(
                      width: 64,
                      height: 64,
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: Color(0xFFEEEEEE)),
                        child: Icon(Icons.image_not_supported),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text('${item.category} • Rp ${item.price}'),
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