import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/user_message.dart';
import 'package:hexcolor/hexcolor.dart';

import 'ShippingMethodPage.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  double calculateSubtotal(List<QueryDocumentSnapshot> docs) {
    double subtotal = 0.0;
    for (var doc in docs) {
      final data = doc.data() as Map<String, dynamic>;
      subtotal += (data['price'] ?? 0) * (data['quantity'] ?? 1);
    }
    return subtotal;
  }

  Future<String> _saveOrderToFirestore(
      String userId,
      List<QueryDocumentSnapshot> cartDocs,
      double subtotal,
      double shippingCharge,
      ) async {
    final orderData = {
      'userId': userId,
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'pending',
      'subtotal': subtotal,
      'shippingCharge': shippingCharge,
      'total': subtotal + shippingCharge,
      'items': cartDocs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return {
          'name': data['name'],
          'price': data['price'],
          'quantity': data['quantity'],
          'imageUrl': data['imageUrl'],
          'weight': data['weight'],
        };
      }).toList(),
    };

    // Save order to global orders collection
    final orderRef =
    await FirebaseFirestore.instance.collection('orders').add(orderData);

    // Also save under user orders subcollection
    await FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('orders')
        .doc(orderRef.id)
        .set(orderData);

    return orderRef.id; // ✅ return the id
  }

  @override
  Widget build(BuildContext context) {
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Shopping Cart',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        centerTitle: true,

        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent, color: Colors.green),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const UserMessageAdminPage(),
                ),
              );
            },
          ),

          SizedBox(width: 15,)
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('users')
            .doc(userId)
            .collection('cart')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("Your cart is empty"));
          }

          final cartDocs = snapshot.data!.docs;
          final subtotal = calculateSubtotal(cartDocs);
          const shippingCharge = 1.6;

          return Column(
            children: [
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartDocs.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final data = cartDocs[index].data() as Map<String, dynamic>;
                    final docId = cartDocs[index].id;
                    final name = data['name'] ?? '';
                    final price = (data['price'] ?? 0).toDouble();
                    final quantity = data['quantity'] ?? 1;
                    final imageUrl = data['imageUrl'] ?? '';
                    final weight = data['weight'] ?? '';

                    return Dismissible(
                      key: ValueKey(docId),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) {
                        FirebaseFirestore.instance
                            .collection('users')
                            .doc(userId)
                            .collection('cart')
                            .doc(docId)
                            .delete();
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        color: Colors.red,
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imageUrl,
                                height: 48,
                                width: 48,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text("\$${price.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                          color: Colors.green,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600)),
                                  Text(name,
                                      style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600)),
                                  Text(weight,
                                      style: const TextStyle(
                                          fontSize: 11, color: Colors.grey)),
                                ],
                              ),
                            ),
                            Column(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.add,
                                      color: Colors.green, size: 18),
                                  onPressed: () {
                                    FirebaseFirestore.instance
                                        .collection('users')
                                        .doc(userId)
                                        .collection('cart')
                                        .doc(docId)
                                        .update({
                                      'quantity': quantity + 1
                                    });
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                Text(quantity.toString(),
                                    style: const TextStyle(fontSize: 14)),
                                IconButton(
                                  icon: const Icon(Icons.remove,
                                      color: Colors.green, size: 18),
                                  onPressed: () {
                                    if (quantity > 1) {
                                      FirebaseFirestore.instance
                                          .collection('users')
                                          .doc(userId)
                                          .collection('cart')
                                          .doc(docId)
                                          .update({
                                        'quantity': quantity - 1
                                      });
                                    }
                                  },
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              Card(
                color: Colors.transparent,
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                ),
                elevation: 4,
                margin: EdgeInsets.zero,
                child: Container(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Subtotal",
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey)),
                            Text("\$${subtotal.toStringAsFixed(2)}"),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Shipping charges",
                                style: TextStyle(
                                    fontSize: 14, color: Colors.grey)),
                            Text("\$${shippingCharge.toStringAsFixed(2)}"),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Total",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold)),
                            Text(
                              "\$${(subtotal + shippingCharge).toStringAsFixed(2)}",
                              style: const TextStyle(
                                  fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 45,
                          child: ElevatedButton(
                            onPressed: () async {
                              final orderId = await _saveOrderToFirestore(
                                userId,
                                cartDocs,
                                subtotal,
                                shippingCharge,
                              );

                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => ShippingMethodPage(orderId: orderId),
                                ),
                              );
                            },

                            style: ElevatedButton.styleFrom(
                              backgroundColor: HexColor('#60C250'),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: const Text("Checkout",
                                style: TextStyle(
                                    fontSize: 16, color: Colors.white)),
                          ),
                        ),
                      ],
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
