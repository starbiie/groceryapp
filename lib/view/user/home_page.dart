import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';
import 'ProductDetailPage.dart';
import 'SearchPage.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Map<String, String>> categoryImages = [
    {'image': 'assets/Vegetables.png', 'text': 'Vegetables'},
    {'image': 'assets/Fruits.png', 'text': 'Fruits'},
    {'image': 'assets/beverage 1.png', 'text': 'Beverages'},
    {'image': 'assets/Grocery.png', 'text': 'Grocery'},
    {'image': 'assets/Edible oil.png', 'text': 'Edible Oil'},
    {'image': 'assets/Household.png', 'text': 'Household'},
    {'image': 'assets/Babycare.png', 'text': 'Babycare'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 13.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),

            // Search bar
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchPage()),
                );
              },
              child: AbsorbPointer(
                child: TextField(
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(vertical: 7),
                    prefixIcon: Icon(Icons.search, color: HexColor("868889"), size: 21),
                    hintText: "Search keywords..",
                    hintStyle: TextStyle(color: HexColor('868889'), fontSize: 14),
                    suffixIcon: Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Image.asset("assets/filter.png",
                          fit: BoxFit.contain, height: 17, width: 17),
                    ),
                    filled: true,
                    fillColor: HexColor("F4F5F9"),
                    enabledBorder: OutlineInputBorder(borderSide: BorderSide.none),
                    focusedBorder: OutlineInputBorder(borderSide: BorderSide.none),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Banner image
            Container(
              height: 200,
              width: double.infinity,
              decoration: const BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/bannerimage.jpg"),
                  fit: BoxFit.cover,
                ),
              ),
            ),

            const SizedBox(height: 10),

            // Categories
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Categories", style: TextStyle(fontWeight: FontWeight.bold)),
                Icon(Icons.arrow_forward_ios_rounded, color: HexColor('868889'), size: 13),
              ],
            ),
            const SizedBox(height: 10),

            SizedBox(
              height: 70,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: categoryImages.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6.0),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 25,
                          backgroundColor: HexColor('E6F2EA'),
                          child: Image.asset(
                            categoryImages[index]['image']!,
                            fit: BoxFit.contain,
                            height: 22,
                            width: 22,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(categoryImages[index]['text']!,
                            style: const TextStyle(fontSize: 10)),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Featured Products title
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Featured products", style: TextStyle(fontWeight: FontWeight.bold)),
                Icon(Icons.arrow_forward_ios_rounded, color: HexColor('868889'), size: 13),
              ],
            ),
            const SizedBox(height: 10),

            // Fetch products from Firestore
            StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('admin')
                  .doc('products') // actual UID of the logged-in admin
                  .collection('items')
                  // .where('isFeatured', isEqualTo: true)
                  .orderBy('createdAt', descending: true)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("No products available"));
                }

                final featuredProducts = snapshot.data!.docs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return {
                    "image": data['imageUrl'] ?? '',
                    "title": data['name'] ?? '',
                    "price": data['price']?.toString() ?? '',
                    "unit": data['weight'] ?? '',
                    "isFavorite": data['isFavorite'] ?? false,
                    "isNew": data['isNew'] ?? false,
                    "discount": data['discount'],
                  };
                }).toList();

                return GridView.builder(
                  itemCount: featuredProducts.length,
                  physics: const NeverScrollableScrollPhysics(),
                  shrinkWrap: true,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    mainAxisSpacing: 15,
                    crossAxisSpacing: 10,
                  ),
                  itemBuilder: (context, index) {
                    final product = featuredProducts[index];
                    return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProductDetailPage(productId: snapshot.data!.docs[index].id
                              ),
                            ),
                          );
                        }
,
                        child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey.shade300),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Stack(
                              children: [
                                Container(
                                  margin: const EdgeInsets.all(10),
                                  height: 80,
                                  width: double.infinity,
                                  child: Image.network(product['image']),
                                ),
                                if (product['isNew'] == true || product['discount'] != null)
                                  Positioned(
                                    top: 6,
                                    left: 6,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: product['discount'] != null
                                            ? Colors.pink.shade100
                                            : Colors.orange,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        product['discount'] ?? 'NEW',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: product['discount'] != null
                                              ? Colors.red
                                              : Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                Positioned(
                                  top: 6,
                                  right: 6,
                                  child: Icon(
                                    product['isFavorite'] == true
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: product['isFavorite'] == true
                                        ? Colors.red
                                        : Colors.grey,
                                    size: 16,
                                  ),
                                ),
                              ],
                            ),
                            Align(
                              alignment: Alignment.center,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(product['price'],
                                      style: const TextStyle(
                                          color: Colors.green, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(product['title'],
                                      style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 2),
                                  Text(product['unit'],
                                      style: const TextStyle(color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Container(
                              height: 35,
                              decoration: BoxDecoration(
                                border: Border(
                                    top: BorderSide(color: Colors.grey.shade300, width: 1)),
                              ),
                              child: Center(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: const [
                                    Icon(Icons.lock_outline, size: 14, color: Colors.green),
                                    SizedBox(width: 5),
                                    Text("Add to cart",
                                        style: TextStyle(color: Colors.green, fontSize: 12)),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            )
,
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
