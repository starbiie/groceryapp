import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ImagePickTile extends StatelessWidget {
  final String title;
  final XFile? imageFile;
  final VoidCallback onPressed;
  final String? subtitle;

  const ImagePickTile({
    super.key,
    required this.title,
    required this.imageFile,
    required this.onPressed,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    Widget leadingImage;

    if (imageFile != null) {
      if (kIsWeb) {
        leadingImage = FutureBuilder<Uint8List>(
          future: imageFile!.readAsBytes(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done && snapshot.hasData) {
              return Image.memory(
                snapshot.data!,
                width: 50,
                height: 50,
                fit: BoxFit.cover,
              );
            } else {
              return const SizedBox(
                width: 50,
                height: 50,
                child: CircularProgressIndicator(),
              );
            }
          },
        );
      } else {
        // Cannot use Image.file in Flutter Web, so ensure it doesn't run on web
        leadingImage = const Icon(Icons.image, size: 50); // fallback
      }
    } else {
      leadingImage = Image.asset('assets/docs.png', width: 50, height: 50);
    }

    return ListTile(
      onTap: onPressed,
      leading: leadingImage,
      title: Text(
        title,
        style: const TextStyle(
          color: Color(0xFF7A5600),
          fontFamily: 'AbhayaLibre_regular',
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        subtitle ?? 'No image selected',
        style: const TextStyle(
          color: Colors.grey,
          fontFamily: 'AbhayaLibre_regular',
        ),
      ),
    );
  }
}
