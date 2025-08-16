import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class ProductDetailPage extends StatefulWidget {
  final String productId;

  const ProductDetailPage({
    super.key,
    required this.productId,
  });

  @override
  State<ProductDetailPage> createState() => _ProductDetailPageState();
}

class _ProductDetailPageState extends State<ProductDetailPage> {
  int quantity = 1;
  bool isFavourite = false;

  @override
  void initState() {
    super.initState();
    _checkFavourite();
  }

  Future<void> _checkFavourite() async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final favDoc = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favourites')
        .doc(widget.productId)
        .get();

    setState(() {
      isFavourite = favDoc.exists;
    });
  }

  Future<void> toggleFavourite(Map<String, dynamic> productData) async {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('favourites')
        .doc(widget.productId);

    if (isFavourite) {
      await favRef.delete();
      setState(() => isFavourite = false);
    } else {
      await favRef.set({
        'name': productData['name'] ?? 'Unknown product',
        'price': productData['price'] ?? 0,
        'imageUrl': productData['imageUrl'] ?? '',
        'weight': productData['weight'] ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
      setState(() => isFavourite = true);
    }
  }

  Future<void> addToCart(BuildContext context, Map<String, dynamic> productData) async {
    try {
      if (productData.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Product data is missing')),
        );
        return;
      }

      final userId = FirebaseAuth.instance.currentUser!.uid;
      final cartRef = FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('cart')
          .doc(widget.productId);

      final safeData = {
        'name': productData['name'] ?? 'Unknown product',
        'price': productData['price'] ?? 0,
        'imageUrl': productData['imageUrl'] ?? '',
        'weight': productData['weight'] ?? '',
        'quantity': quantity,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final snapshot = await cartRef.get();
      if (snapshot.exists) {
        await cartRef.update({
          'quantity': (snapshot['quantity'] ?? 1) + quantity,
        });
      } else {
        await cartRef.set(safeData);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Added to cart successfully!')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error adding to cart: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#F5F5F5"),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: Icon(
              isFavourite ? Icons.favorite : Icons.favorite_border,
              color: isFavourite ? Colors.red : Colors.grey,
            ),
            onPressed: () async {
              final productDoc = await FirebaseFirestore.instance
                  .collection('admin')
                  .doc('products')
                  .collection('items')
                  .doc(widget.productId)
                  .get();
              if (productDoc.exists) {
                toggleFavourite(productDoc.data() ?? {});
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('admin')
            .doc('products')
            .collection('items')
            .doc(widget.productId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: CircularProgressIndicator());
          }

          final productData = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      height: 220,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: HexColor("#EAF9E6"),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Image.network(
                        productData['imageUrl'] ?? '',
                        fit: BoxFit.contain,
                        height: 150,
                        errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image, size: 80, color: Colors.grey),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "\$${productData['price'] ?? 0}",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: HexColor("#60C250"),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productData['name'] ?? 'Unknown product',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      productData['weight'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.orange, size: 18),
                        const Icon(Icons.star, color: Colors.orange, size: 18),
                        const Icon(Icons.star, color: Colors.orange, size: 18),
                        const Icon(Icons.star, color: Colors.orange, size: 18),
                        const Icon(Icons.star_half, color: Colors.orange, size: 18),
                        const SizedBox(width: 5),
                        Text(
                          "4.5 (${productData['reviews'] ?? 0} reviews)",
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      productData['description'] ?? "No description available.",
                      style: const TextStyle(fontSize: 14, color: Colors.black87),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              if (quantity > 1) {
                                setState(() => quantity--);
                              }
                            },
                          ),
                          Expanded(
                            child: Text(
                              quantity.toString(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 16),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              setState(() => quantity++);
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.white,
                child: SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton.icon(
                    onPressed: () => addToCart(context, productData),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: HexColor("#60C250"),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    icon: const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                    label: const Text(
                      "Add to cart",
                      style: TextStyle(fontSize: 16, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
