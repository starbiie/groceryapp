import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'OrderDetailsPage.dart';

const color1 = Colors.white;
const color2 = Color(0xFF60C250);

class OrderNotifyPage extends StatelessWidget {
  const OrderNotifyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // Pending + Delivered
      child: Scaffold(
        backgroundColor: color1,
        appBar: AppBar(
          backgroundColor: color2,
          title: const Text(
            'Order Notifications',
            style: TextStyle(color: Colors.white),
          ),
          centerTitle: true,
          bottom: const TabBar(
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(text: 'Pending'),
              Tab(text: 'Delivered'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            OrdersList(statusFilter: 'pending'),   // Matches Firestore field exactly
            OrdersList(statusFilter: 'Delivered'), // Matches Firestore field exactly
          ],
        ),
      ),
    );
  }
}

class OrdersList extends StatelessWidget {
  final String statusFilter;
  const OrdersList({super.key, required this.statusFilter});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('orders')
          .where('status', isEqualTo: statusFilter)
      // Removed .orderBy('createdAt') because field not present yet
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: color2),
          );
        }
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Text(
              "No $statusFilter orders found",
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final orders = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(8),
          itemCount: orders.length,
          itemBuilder: (context, index) {
            final data = orders[index].data() as Map<String, dynamic>;

            // In your Firestore, shipping info is directly stored, not nested
            final shippingAddress = data['shippingAddress'] != null
                ? Map<String, dynamic>.from(data['shippingAddress'])
                : {};

            final name = shippingAddress['name'] ?? 'Unknown';
            final total = data['total'] ?? 0;
            final status = data['status'] ?? 'Pending';

            return Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListTile(
                title: Text("Name: $name"),
                subtitle: Text("Total: ₹$total"),
                trailing: Text(
                  status,
                  style: TextStyle(
                    color: status == 'Delivered'
                        ? Colors.green
                        : (status == 'pending'
                        ? Colors.orange
                        : Colors.red),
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
              ),
            );
          },
        );
      },
    );
  }
}
