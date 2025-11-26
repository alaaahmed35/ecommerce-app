import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/cart_cubit.dart';
import '../state/cart_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CartCubit, CartState>(
      builder: (context, state) {
        if (state.items.isEmpty) {
          return const Center(
            child: Text(
              'Your cart is empty!!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 22, color: Colors.grey),
            ),
          );
        }


        return Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: state.items.length,
                itemBuilder: (context, index) {
                  final item = state.items[index];

                  return Card(
                    elevation: 4,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          // product image
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              item['thumbnail'] ?? item['images'][0],
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),

                          // product details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['title'],
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '\$${item['price']}',
                                  style: const TextStyle(color: Colors.green, fontSize: 18, fontWeight: FontWeight.bold),
                                ),
                                const SizedBox(height: 8),

                                // qty control buttons
                                Row(
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.remove_circle_outline, color: Colors.red),
                                      onPressed: () {
                                        final newQty = item['quantity'] - 1;
                                        context.read<CartCubit>().updateQuantity(item['docId'], newQty);
                                      },
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.deepPurple,
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        '${item['quantity']}',
                                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                                      onPressed: () {
                                        final newQty = item['quantity'] + 1;
                                        context.read<CartCubit>().updateQuantity(item['docId'], newQty);
                                      },
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // delete button
                          IconButton(
                            icon: const Icon(Icons.delete_forever, color: Colors.red, size: 30),
                            onPressed: () => context.read<CartCubit>().removeFromCart(item['docId']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

          ],
        );
      },
    );
  }
}