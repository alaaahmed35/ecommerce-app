import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../products/cubit/products_cubit.dart';
import '../../products/state/products_state.dart';
import '../cubit/fav_cubit.dart';
import '../state/fav_state.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductCubit, ProductState>(
        builder: (context, productState) {
          if (productState is! ProductLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return BlocBuilder<FavoritesCubit, FavoritesState>(
            builder: (context, favState) {
              final favoriteProducts = productState.products
                  .where((p) => favState.favoriteIds.contains(p['id'].toString()))
                  .toList();
              if (favoriteProducts.isEmpty) {
                return const Center(
                  child: Text(
                    'Your fav is empty!!',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: favoriteProducts.length,
                itemBuilder: (context, index) {
                  final product = favoriteProducts[index];
                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.network(
                            product['thumbnail'] ?? product['images'][0],
                            width: 90,
                            height: 90,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                             crossAxisAlignment: CrossAxisAlignment.start,
                             children: [
                               Text(
                                 product['title'],
                                 maxLines: 2,
                                 overflow: TextOverflow.ellipsis,
                                 style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                               ),
                               const SizedBox(height: 4),
                               Text(
                                  '\$${product['price']}',
                                  style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold),
                               ),
                               const SizedBox(height: 8),
                             ],
                          ),
                        ),
                        IconButton(
                           icon: const Icon(Icons.delete_forever, color: Colors.red, size: 30),
                           onPressed: () {
                             context.read<FavoritesCubit>().toggleFavorite(product['id'].toString());
                           }
                        ),
                      ],
                    ),

                  );
                },
              );
            },
          );
        },
      );
  }
}