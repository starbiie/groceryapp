import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:groceryapp/view/user/user_message.dart';
import 'package:intl/intl.dart';

class TrackOrderPage extends StatelessWidget {
  final String orderId;

  const TrackOrderPage({super.key, required this.orderId});

  @override
  Widget build(BuildContext context) {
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
          'Track Order',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: FutureBuilder<DocumentSnapshot>(
        future: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .get(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          final orderData = snapshot.data!.data() as Map<String, dynamic>;
          final createdAt = orderData['createdAt'] != null
              ? DateFormat('MMM dd yyyy').format(orderData['createdAt'].toDate())
              : 'Unknown date';
          final items = orderData['items'] as List<dynamic>;
          final totalAmount = orderData['totalAmount'] ?? 0;
          final status = orderData['status'] ?? 'Pending';

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Order Summary Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 24,
                      backgroundColor: const Color(0xFFDFFFE2),
                      child: const Icon(Icons.inventory_2_outlined,
                          color: Colors.green),
                    ),
                    const SizedBox(width: 16),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Order #$orderId',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 12),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Placed on $createdAt',
                          style:
                          const TextStyle(color: Colors.grey, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Items: ${items.length}     Total: \$${totalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                              color: Colors.black87,
                              fontWeight: FontWeight.w500,
                              fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Order Steps
              _buildStep(
                icon: Icons.inventory_2_outlined,
                title: 'Order Placed',
                date: createdAt,
                isActive: true,
              ),
              _buildStep(
                icon: Icons.check_circle_outline,
                title: 'Order Confirmed',
                date: createdAt,
                isActive: status != 'Pending',
              ),
              _buildStep(
                icon: Icons.local_shipping_outlined,
                title: 'Order Shipped',
                date: 'Pending',
                isActive: status == 'Shipped' || status == 'Delivered',
              ),
              _buildStep(
                icon: Icons.delivery_dining,
                title: 'Out for Delivery',
                date: 'Pending',
                isActive: status == 'Out for Delivery' || status == 'Delivered',
              ),
              _buildStep(
                icon: Icons.shopping_cart_checkout,
                title: 'Order Delivered',
                date: 'Pending',
                isActive: status == 'Delivered',
                isLast: true,
              ),

              const SizedBox(height: 10),

              // 👉 Contact Admin Button
              Center(
                child: TextButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const UserMessageAdminPage()),
                    );
                  },
                  icon: const Icon(Icons.support_agent, color: Colors.green),
                  label: const Text(
                    "Any issue? Contact Admin",
                    style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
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

  Widget _buildStep({
    required IconData icon,
    required String title,
    required String date,
    required bool isActive,
    bool isLast = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                isActive ? const Color(0xFFDFFFE2) : const Color(0xFFEFEFEF),
              ),
              padding: const EdgeInsets.all(10),
              child: Icon(
                icon,
                color: isActive ? Colors.green : Colors.grey,
                size: 20,
              ),
            ),
            if (!isLast)
              Container(
                width: 2,
                height: 40,
                color: isActive ? Colors.green.shade100 : Colors.grey.shade300,
              ),
          ],
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(top: 8, bottom: 24),
            decoration: const BoxDecoration(
              border:
              Border(bottom: BorderSide(color: Colors.grey, width: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: TextStyle(
                    fontSize: 12,
                    color: isActive ? Colors.black87 : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
