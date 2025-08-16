import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/user_message.dart';
import 'package:hexcolor/hexcolor.dart';

import 'Shipping Address.dart';

class ShippingMethodPage extends StatefulWidget {
  final String orderId; // receive from CartPage

  const ShippingMethodPage({super.key, required this.orderId});

  @override
  State<ShippingMethodPage> createState() => _ShippingMethodPageState();
}

class _ShippingMethodPageState extends State<ShippingMethodPage> {
  int _selectedOption = 0;

  final List<Map<String, dynamic>> shippingOptions = [
    {
      "title": "Standard Delivery",
      "description":
      "Order will be delivered between 3 - 4 business days straight to your doorstep.",
      "price": 3.0
    },
    {
      "title": "Next Day Delivery",
      "description":
      "Order will be delivered tomorrow straight to your doorstep.",
      "price": 5.0
    },
    {
      "title": "Nominated Delivery",
      "description":
      "Choose a specific date for your delivery.",
      "price": 3.0
    },
  ];

  Future<void> _saveShippingMethod() async {
    final selected = shippingOptions[_selectedOption];
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({
      'shippingMethod': selected['title'],
      'shippingDescription': selected['description'],
      'shippingCharge': selected['price'],
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#F5F5F5"),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Shipping Method",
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
      body: Column(
        children: [
          _buildStepHeader(),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: shippingOptions.length,
              itemBuilder: (context, index) {
                return _buildShippingOption(
                  index,
                  shippingOptions[index]["title"],
                  shippingOptions[index]["description"],
                  shippingOptions[index]["price"].toStringAsFixed(2),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () async {
                  await _saveShippingMethod();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ShippingAddressPage(orderId: widget.orderId),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HexColor('#60C250'),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text("Next",
                    style: TextStyle(fontSize: 16, color: Colors.white)),
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildStepHeader() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, right: 22, left: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepCircle(1, isActive: true),
          _buildLine(),
          _buildStepCircle(2),
          _buildLine(),
          _buildStepCircle(3),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int number, {bool isActive = false}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: isActive ? HexColor("#60C250") : Colors.grey.shade300,
          child: Text(
            "$number",
            style: TextStyle(
              color: isActive ? Colors.white : Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          number == 1
              ? "DELIVERY"
              : number == 2
              ? "ADDRESS"
              : "PAYMENT",
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: isActive ? Colors.black : Colors.grey,
          ),
        )
      ],
    );
  }

  Widget _buildLine() {
    return Expanded(
      child: Container(
        height: 1.5,
        color: Colors.grey.shade300,
      ),
    );
  }

  Widget _buildShippingOption(
      int index, String title, String description, String price) {
    bool isSelected = index == _selectedOption;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOption = index;
        });
      },
      child: Card(
        elevation: 1,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: isSelected
              ? BorderSide(color: HexColor("#60C250"), width: 1.5)
              : BorderSide.none,
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        description,
                        style:
                        TextStyle(fontSize: 12, color: Colors.grey.shade600),
                      ),
                    ]),
              ),
              const SizedBox(width: 10),
              Text(
                "\$$price",
                style: TextStyle(
                  fontSize: 14,
                  color: HexColor("#60C250"),
                  fontWeight: FontWeight.bold,
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
