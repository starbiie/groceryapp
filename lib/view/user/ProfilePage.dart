import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:groceryapp/view/user/Favorites%20Page.dart';
import 'package:hexcolor/hexcolor.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:mime/mime.dart';
import 'dart:convert';

import 'AboutMePage.dart';
import 'AddMyAddressPage.dart';

class CloudinaryUploader {
  static const String cloudName = "dnpscdj8p"; // ✅ your Cloudinary cloud name
  static const String uploadPreset = "products"; // ✅ your upload preset

  static Future<String?> uploadFile(XFile file, {Uint8List? webImage}) async {
    try {
      final mimeTypeData = lookupMimeType(file.path)?.split('/');
      final uploadUrl =
          "https://api.cloudinary.com/v1_1/$cloudName/auto/upload";

      final request = http.MultipartRequest('POST', Uri.parse(uploadUrl))
        ..fields['upload_preset'] = uploadPreset;

      if (kIsWeb && webImage != null) {
        request.files.add(http.MultipartFile.fromBytes(
          'file',
          webImage,
          filename: file.name,
          contentType: mimeTypeData != null && mimeTypeData.length == 2
              ? MediaType(mimeTypeData[0], mimeTypeData[1])
              : null,
        ));
      } else {
        request.files.add(await http.MultipartFile.fromPath(
          'file',
          file.path,
          contentType: mimeTypeData != null && mimeTypeData.length == 2
              ? MediaType(mimeTypeData[0], mimeTypeData[1])
              : null,
        ));
      }

      final response = await request.send();

      if (response.statusCode == 200) {
        final data = json.decode(await response.stream.bytesToString());
        return data['secure_url'];
      } else {
        print("Cloudinary upload failed: ${response.statusCode}");
        print(await response.stream.bytesToString());
        return null;
      }
    } catch (e) {
      print("Error uploading to Cloudinary: $e");
      return null;
    }
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  String name = "";
  String email = "";
  String profileImageUrl = "";
  bool isLoading = true;

  XFile? _pickedImage;
  Uint8List? _webImage;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('addresses')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (snapshot.docs.isNotEmpty) {
        final data = snapshot.docs.first.data();
        setState(() {
          name = data['name'] ?? "";
          email = data['email'] ?? "";
          profileImageUrl = data['profileImage'] ?? "";
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);

    if (picked != null) {
      if (kIsWeb) {
        final bytes = await picked.readAsBytes();
        setState(() {
          _webImage = bytes;
          _pickedImage = picked;
        });
      } else {
        setState(() {
          _pickedImage = picked;
        });
      }

      String? imageUrl = await CloudinaryUploader.uploadFile(
        _pickedImage!,
        webImage: _webImage,
      );

      if (imageUrl != null) {
        await FirebaseFirestore.instance
            .collection('addresses')
            .orderBy('createdAt', descending: true)
            .limit(1)
            .get()
            .then((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            snapshot.docs.first.reference.update({'profileImage': imageUrl});
          }
        });

        setState(() {
          profileImageUrl = imageUrl;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor('#F9FAFB'),
      body: Column(
        children: [
          const SizedBox(height: 60),
          Center(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomRight,
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: profileImageUrl.isNotEmpty
                          ? NetworkImage(profileImageUrl)
                          : const AssetImage('assets/mahaan522022t-86b.jpg')
                      as ImageProvider,
                    ),
                    GestureDetector(
                      onTap: _pickAndUploadImage,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: Icon(Icons.camera_alt,
                            size: 16, color: HexColor('#60C250')),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                isLoading
                    ? const CircularProgressIndicator()
                    : Text(
                  name.isNotEmpty ? name : "No Name Added",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                ),
                const SizedBox(height: 4),
                isLoading
                    ? const SizedBox()
                    : Text(
                  email.isNotEmpty ? email : "No Email Added",
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListView(
                children: [
                  _buildMenuItem(Icons.person_outline, 'About me', context,navigateTo: AboutMePage()),
                  _buildMenuItem(Icons.local_shipping_outlined, 'My Orders', context),
                  _buildMenuItem(Icons.favorite_border, 'My Favorites', context,navigateTo: FavoritesPage()),
                  _buildMenuItem(Icons.location_on_outlined, 'My Address', context,
                      navigateTo: const AddMyAddressPage()),
                  _buildMenuItem(Icons.credit_card_outlined, 'Credit Cards', context),
                  _buildMenuItem(Icons.history, 'Transactions', context),
                  _buildMenuItem(Icons.notifications_none, 'Notifications', context),
                  _buildMenuItem(Icons.logout, 'Sign out', context,
                      iconColor: Colors.red),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
      IconData icon, String title, BuildContext context,
      {Color? iconColor, Widget? navigateTo}) {
    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? HexColor('#60C250'),
        size: 16,
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 14),
      ),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: () async {
        if (navigateTo != null) {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => navigateTo),
          );
          _fetchUserData(); // Refresh after updating address
        }
      },
    );
  }
}
