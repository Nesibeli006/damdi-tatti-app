
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/product.dart';

class ProductService {
  final SupabaseClient _client = Supabase.instance.client;

  Future<List<Product>> loadProducts() async {
    final response = await _client
        .from('products')
        .select('''
          id,
          name,
          description,
          price,
          weight,
          image_url,
          is_available,
          categories (
            name
          )
        ''')
        .eq('is_available', true)
        .order('name');

    return (response as List).map((item) {
      final categoryData = item['categories'];

      final categoryName = categoryData is Map
          ? categoryData['name']?.toString() ?? 'Другое'
          : 'Другое';

      final weightValue = item['weight'];

      return Product(
        id: item['id'].toString(),
        name: item['name']?.toString() ?? '',
        category: categoryName,
        weight: weightValue == null ? null : '$weightValue г',
        price: (item['price'] as num).toDouble(),
        image: item['image_url']?.toString(),
        description: item['description']?.toString() ?? '',
      );
    }).toList();
  }


  Future<Product?> loadProductById(String productId) async {
    final id = int.tryParse(productId) ?? productId;

    final item = await _client
        .from('products')
        .select('''
          id,
          name,
          description,
          price,
          weight,
          image_url,
          is_available,
          categories (
            name
          )
        ''')
        .eq('id', id)
        .eq('is_available', true)
        .maybeSingle();

    if (item == null) return null;

    final categoryData = item['categories'];
    final categoryName = categoryData is Map
        ? categoryData['name']?.toString() ?? 'Другое'
        : 'Другое';

    final weightValue = item['weight'];

    return Product(
      id: item['id'].toString(),
      name: item['name']?.toString() ?? '',
      category: categoryName,
      weight: weightValue == null ? null : '$weightValue г',
      price: (item['price'] as num).toDouble(),
      image: item['image_url']?.toString(),
      description: item['description']?.toString() ?? '',
    );
  }

}
