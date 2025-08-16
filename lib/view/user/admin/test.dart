import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'OrderDetailsPage.dart';

const color1 = Colors.white;
const color2 = Color(0xFF60C250);

class OrderNotifyPage extends StatelessWidget {
  const OrderNotifyPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: color1,
      appBar: AppBar(
        backgroundColor: color2,
        title: const Text(
          'Order Notifications',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: color2),
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No orders found"));
          }
          final orders = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final data = orders[index].data() as Map<String, dynamic>;
              final shippingAddress =
                  (data['shippingAddress'] ?? {}) as Map<String, dynamic>;
              final total = data['total'] ?? 0;
              final status = data['status'] ?? 'Pending';
              return ListTile(
                tileColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                title: Text("Name: ${shippingAddress['name'] ?? ''}"),
                subtitle: Text("Total: ₹$total"),
                trailing: Text(
                  status,
                  style: TextStyle(
                    color: status == 'Delivered'
                        ? Colors.green
                        : (status == 'Pending' ? Colors.red : Colors.orange),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          OrderDetailPage(orderId: orders[index].id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
