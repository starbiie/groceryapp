import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddMyAddressPage extends StatefulWidget {
  const AddMyAddressPage({Key? key}) : super(key: key);

  @override
  State<AddMyAddressPage> createState() => _AddMyAddressPageState();
}

class _AddMyAddressPageState extends State<AddMyAddressPage> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final zipController = TextEditingController();
  final cityController = TextEditingController();
  String? selectedCountry;

  bool saveAddress = true;

  final List<String> countries = [
    'United States',
    'Canada',
    'United Kingdom',
    'India',
    'Australia',
  ];

  Future<void> _saveToFirestore() async {
    if (!_formKey.currentState!.validate()) return;

    await FirebaseFirestore.instance.collection('addresses').add({
      'name': nameController.text,
      'email': emailController.text,
      'phone': phoneController.text,
      'address': addressController.text,
      'zip': zipController.text,
      'city': cityController.text,
      'country': selectedCountry,
      'saveAddress': saveAddress,
      'createdAt': FieldValue.serverTimestamp(),
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Address saved successfully')),
    );
    Navigator.pop(context);
  }

  InputDecoration _inputDecoration(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(icon, color: Colors.grey),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: const Text('Add Address', style: TextStyle(color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: _inputDecoration('Name', Icons.person_outline),
                validator: (v) => v!.isEmpty ? 'Enter name' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailController,
                decoration:
                _inputDecoration('Email address', Icons.email_outlined),
                keyboardType: TextInputType.emailAddress,
                validator: (v) => v!.isEmpty ? 'Enter email' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneController,
                decoration:
                _inputDecoration('Phone number', Icons.phone_outlined),
                keyboardType: TextInputType.phone,
                validator: (v) => v!.isEmpty ? 'Enter phone number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: addressController,
                decoration:
                _inputDecoration('Address', Icons.location_on_outlined),
                validator: (v) => v!.isEmpty ? 'Enter address' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: zipController,
                decoration:
                _inputDecoration('Zip code', Icons.local_post_office),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? 'Enter zip code' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: cityController,
                decoration: _inputDecoration('City', Icons.map_outlined),
                validator: (v) => v!.isEmpty ? 'Enter city' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                decoration: _inputDecoration('Country', Icons.public),
                value: selectedCountry,
                items: countries
                    .map((country) => DropdownMenuItem(
                  value: country,
                  child: Text(country),
                ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCountry = value;
                  });
                },
                validator: (v) => v == null ? 'Select a country' : null,
              ),
              const SizedBox(height: 20),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Save this address'),
                value: saveAddress,
                onChanged: (value) {
                  setState(() {
                    saveAddress = value;
                  });
                },
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: _saveToFirestore,
                  child: const Text(
                    'Add address',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
