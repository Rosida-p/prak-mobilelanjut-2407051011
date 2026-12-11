import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import '../models/product_item.dart';

class UnoptimizedCatalogPage extends StatefulWidget {
  const UnoptimizedCatalogPage({super.key});

  @override
  State<UnoptimizedCatalogPage> createState() =>
      _UnoptimizedCatalogPageState();
}

class _UnoptimizedCatalogPageState extends State<UnoptimizedCatalogPage> {
  final List<ProductItem> _products = generateDummyProducts(500);
  final ScrollController _scrollController = ScrollController();
  int _favoriteCount = 0;
  int _buildCount = 0;

  @override
  void dispose() {
    // Controller tetap wajib di-dispose untuk mencegah memory leak.
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _buildCount++;
    developer.log(
      'Rebuild halaman ke-$_buildCount (membangun ${_products.length} item)',
      name: 'UnoptimizedPage',
    );

    // Anti-pattern 1: sorting dilakukan berulang di dalam build()
    final sortedProducts = List<ProductItem>.from(_products)
      ..sort((a, b) => a.price.compareTo(b.price));

    return Column(
      children: [
        Container(
          color: Colors.red.shade50,
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Anti-pattern 2: animasi tanpa RepaintBoundary
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Favorit: $_favoriteCount | Build: ${_buildCount}x',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  // Anti-pattern 3: setState() di parent
                  setState(() {
                    _favoriteCount++;
                  });
                },
                child: const Text('Tambah (+)'),
              ),
            ],
          ),
        ),
        Expanded(
          // Anti-pattern 4: tanpa lazy loading
          child: SingleChildScrollView(
            controller: _scrollController,
            child: Column(
              children: sortedProducts
                  .map((item) => _buildHeavyCard(item))
                  .toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeavyCard(ProductItem item) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            // Anti-pattern 5: gambar di-decode resolusi penuh
            child: Image.network(
              item.imageUrl,
              width: 64,
              height: 64,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 64,
                  height: 64,
                  color: Colors.grey.shade200,
                  child: const Icon(Icons.image_not_supported),
                );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text('${item.category} • Rp ${item.price}'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}