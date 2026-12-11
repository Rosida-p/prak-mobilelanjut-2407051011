class ProductItem {
  final int id;
  final String name;
  final String category;
  final int price;
  final String imageUrl;

  const ProductItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.imageUrl,
  });
}

List<ProductItem> generateDummyProducts(int count) {
  const categories = ['Elektronik', 'Aksesoris', 'Pakaian', 'Buku'];
  return List<ProductItem>.generate(count, (index) {
    final id = index + 1;
    final category = categories[index % categories.length];
    final price = 50000 + ((index * 17500) % 450000);
    return ProductItem(
      id: id,
      name: 'Produk $category #$id',
      category: category,
      price: price,
      imageUrl: 'https://picsum.photos/seed/mola_$id/800/800',
    );
  });
}