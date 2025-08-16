import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/user_message.dart';
import 'package:hexcolor/hexcolor.dart';
import 'OrderSuccessPage.dart';

class PaymentMethodPage extends StatelessWidget {
  final String orderId; // ✅ receive the orderId from previous page

  const PaymentMethodPage({super.key, required this.orderId});

  Future<void> _savePaymentMethod() async {
    // TODO: Save payment method to Firestore under this orderId
    // Example:
    // await FirebaseFirestore.instance.collection('orders').doc(orderId).update({
    //   'paymentMethod': 'Credit Card',
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#F5F5F5"),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: const Text(
          "Payment Method",
          style: TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.bold,
              fontSize: 17),
        ),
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
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStepHeader(),
            const SizedBox(height: 24),

            Row(
              children: [
                _paymentOption("Paypal", Icons.account_balance_wallet_outlined),
                _paymentOption("Credit Card", Icons.credit_card, selected: true),
                _paymentOption("Apple Pay", Icons.phone_iphone),
              ],
            ),
            const SizedBox(height: 24),

            Container(
              height: 150,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(8)),
                image: const DecorationImage(
                  fit: BoxFit.cover,
                  image: AssetImage('assets/card.png'),
                ),
              ),
            ),
            const SizedBox(height: 24),

            _buildInputField("Name on the card", Icons.person),
            const SizedBox(height: 12),
            _buildInputField("Card number", Icons.credit_card),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildInputField("Month / Year", Icons.calendar_today),
                ),
                const SizedBox(width: 12),
                Expanded(child: _buildInputField("CVV", Icons.lock)),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Transform.scale(
                  scale: 0.7,
                  child: Switch(
                    value: true,
                    activeColor: const Color(0xFF60C250),
                    onChanged: (val) {},
                  ),
                ),
                const Text(
                  "Save this card",
                  style: TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
                )
              ],
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 45,
              child: ElevatedButton(
                onPressed: () async {
                  await _savePaymentMethod();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => OrderSuccessPage(orderId: orderId),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: HexColor("#60C250"),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  "Make a payment",
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildStepHeader() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _buildStepCircle(1),
          _buildLine(),
          _buildStepCircle(2),
          _buildLine(),
          _buildStepCircle(3, isActive: true),
        ],
      ),
    );
  }

  Widget _buildStepCircle(int number, {bool isActive = true}) {
    return Column(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor:
          isActive ? HexColor("#60C250") : Colors.grey.shade300,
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

  Widget _paymentOption(String title, IconData icon, {bool selected = false}) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
                color: Colors.black12, offset: Offset(0, 1), blurRadius: 2)
          ],
          border: selected
              ? Border.all(color: HexColor("#60C250"), width: 1.5)
              : null,
        ),
        child: Column(
          children: [
            Icon(icon, size: 30, color: HexColor('868889')),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                  color: HexColor('868889'),
                  fontSize: 12,
                  fontWeight: FontWeight.w500),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String hint, IconData icon) {
    return TextFormField(
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(fontSize: 14, color: Colors.grey[600]),
        prefixIcon: Icon(icon, size: 20),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
