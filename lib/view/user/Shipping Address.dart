import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/user_message.dart';

import 'Payment Method.dart';

class ShippingAddressPage extends StatefulWidget {
  final String orderId;
  const ShippingAddressPage({super.key, required this.orderId});

  @override
  State<ShippingAddressPage> createState() => _ShippingAddressPageState();
}

class _ShippingAddressPageState extends State<ShippingAddressPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _zipController = TextEditingController();
  final _cityController = TextEditingController();
  final _countryController = TextEditingController();

  Future<void> _saveAddress() async {
    final addressData = {
      "name": _nameController.text,
      "email": _emailController.text,
      "phone": _phoneController.text,
      "address": _addressController.text,
      "zip": _zipController.text,
      "city": _cityController.text,
      "country": _countryController.text,
    };

    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({"shippingAddress": addressData});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff6f6f6),
      appBar: AppBar(
        backgroundColor: const Color(0xfff6f6f6),
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: const Text(
          "Shipping Address",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            _buildStepper(),
            const SizedBox(height: 30),

            // Input fields with controllers
            CustomInputField(controller: _nameController, icon: Icons.person, hint: "Name"),
            CustomInputField(controller: _emailController, icon: Icons.email, hint: "Email address"),
            CustomInputField(controller: _phoneController, icon: Icons.phone, hint: "Phone number"),
            CustomInputField(controller: _addressController, icon: Icons.location_on, hint: "Address"),
            CustomInputField(controller: _zipController, icon: Icons.markunread_mailbox, hint: "Zip code"),
            CustomInputField(controller: _cityController, icon: Icons.location_city, hint: "City"),
            CustomInputField(controller: _countryController, icon: Icons.language, hint: "Country"),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: () async {
                  await _saveAddress();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PaymentMethodPage(orderId: widget.orderId),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF60C250),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Next",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStepper() {
    return Padding(
      padding: const EdgeInsets.only(top: 12, left: 22, right: 22),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepCircle(1, isActive: true),
          _buildLine(),
          _buildStepCircle(2, isActive: true),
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
          backgroundColor:
          isActive ? const Color(0xFF60C250) : Colors.grey.shade300,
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
}

class CustomInputField extends StatelessWidget {
  final IconData icon;
  final String hint;
  final bool isDropdown;
  final TextEditingController controller;

  const CustomInputField({
    super.key,
    required this.controller,
    required this.icon,
    required this.hint,
    this.isDropdown = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[600], size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: const TextStyle(fontSize: 14),
                border: InputBorder.none,
              ),
            ),
          ),
          if (isDropdown)
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
        ],
      ),
    );
  }
}
