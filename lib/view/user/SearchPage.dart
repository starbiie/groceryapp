import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  final List<String> history = const [
    "Fresh Grocery", "Bananas", "cheetos", "vegetables", "Fruits",
    "discounted items", "Fresh vegetables"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: HexColor("#F4F5F9"),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: TextField(
          decoration: InputDecoration(
            hintText: "Search keywords..",
            hintStyle: TextStyle(color: HexColor("868889"), fontSize: 14),
            prefixIcon: Icon(Icons.search, size: 21, color: HexColor("868889")),
            suffixIcon: Padding(
              padding: const EdgeInsets.all(12.0),
              child: Image.asset("assets/filter.png", height: 17, width: 17),
            ),
            filled: true,
            fillColor: HexColor("F4F5F9"),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(vertical: 8),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            const SizedBox(height: 10),
            buildSection("Search History", history),
            const SizedBox(height: 20),
            buildSection("Discover more", history),
            const Spacer(),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 55,
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.camera_alt_outlined, size: 20),
                        SizedBox(width: 6),
                        Text("Image Search"),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Container(
                    height: 55,
                    margin: const EdgeInsets.only(left: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.mic_none_outlined, size: 20),
                        SizedBox(width: 6),
                        Text("Voice Search"),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget buildSection(String title, List<String> tags) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            Text("clear", style: TextStyle(color: HexColor("#4562DB"), fontSize: 12)),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: tags.map((tag) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(tag, style: const TextStyle(fontSize: 12)),
            );
          }).toList(),
        ),
      ],
    );
  }
}
