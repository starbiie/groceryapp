import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({Key? key, required this.orderId}) : super(key: key);

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  late Future<DocumentSnapshot> _orderFuture;

  @override
  void initState() {
    super.initState();
    _orderFuture = FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .get();
  }

  Future<void> _markAsDelivered() async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({
      'status': 'Delivered',
      'deliveredAt': FieldValue.serverTimestamp(), // optional tracking
    });

    // Refresh data after update
    setState(() {
      _orderFuture = FirebaseFirestore.instance
          .collection('orders')
          .doc(widget.orderId)
          .get();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Order marked as Delivered')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),
      body: FutureBuilder<DocumentSnapshot>(
        future: _orderFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text("Error loading order details"));
          }
          if (!snapshot.hasData || !snapshot.data!.exists) {
            return const Center(child: Text("Order not found"));
          }

          final data = snapshot.data!.data() as Map<String, dynamic>?;
          if (data == null) {
            return const Center(child: Text("No data available"));
          }

          final shippingAddress =
          (data['shippingAddress'] ?? {}) as Map<String, dynamic>;
          final customerName = shippingAddress['name'] ?? 'Unknown';
          final status = data['status'] ?? 'Pending';
          final totalPrice = data['total'] ?? 0;
          final items = (data['items'] as List<dynamic>? ?? []);

          return Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ListView(
                    children: [
                      Text("Customer: $customerName",
                          style: const TextStyle(fontSize: 18)),
                      Text(
                        "Status: $status",
                        style: TextStyle(
                          color: status == 'Delivered'
                              ? Colors.green
                              : (status == 'Pending' ? Colors.red : Colors.orange),
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text("Total Price: ₹$totalPrice"),
                      const SizedBox(height: 20),
                      const Text("Items:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 8),
                      ...items.map((item) {
                        final name = item['name'] ?? 'Unknown';
                        final qty = item['quantity'] ?? 0;
                        final price = item['price'] ?? 0;
                        final imageUrl = item['imageUrl'] ??
                            "https://via.placeholder.com/50";
                        return ListTile(
                          leading: Image.network(imageUrl,
                              width: 50, height: 50, fit: BoxFit.cover),
                          title: Text(name),
                          subtitle: Text("Quantity: $qty"),
                          trailing: Text("₹$price"),
                        );
                      }).toList(),
                      const SizedBox(height: 20),
                      const Text("Shipping Address:",
                          style: TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("Name: ${shippingAddress['name'] ?? ''}"),
                      Text("Address: ${shippingAddress['address'] ?? ''}"),
                      Text("City: ${shippingAddress['city'] ?? ''}"),
                      Text("State/Country: ${shippingAddress['country'] ?? ''}"),
                      Text("ZIP: ${shippingAddress['zip'] ?? ''}"),
                      Text("Phone: ${shippingAddress['phone'] ?? ''}"),
                      Text("Email: ${shippingAddress['email'] ?? ''}"),
                    ],
                  ),
                ),
              ),
              if (status != 'Delivered')
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize: const Size.fromHeight(50),
                    ),
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text(
                      "Mark as Delivered",
                      style: TextStyle(color: Colors.white),
                    ),
                    onPressed: _markAsDelivered,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
