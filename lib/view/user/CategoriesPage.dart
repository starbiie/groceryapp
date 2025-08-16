import 'package:flutter/material.dart';

import 'CategoryDetailPage.dart';

class CategoryPage extends StatelessWidget {
  final List<Map<String, dynamic>> categoryData = [
    {
      'image': 'assets/Vegetables.png',
      'text': 'Vegetables',
      'bgColor': Color(0xFFE5F6EA),
    },
    {
      'image': 'assets/Fruits.png',
      'text': 'Fruits',
      'bgColor': Color(0xFFFFEFEA),
    },
    {
      'image': 'assets/beverage 1.png',
      'text': 'Beverages',
      'bgColor': Color(0xFFFFF3DB),
    },
    {
      'image': 'assets/Grocery.png',
      'text': 'Grocery',
      'bgColor': Color(0xFFF1E7FF),
    },
    {
      'image': 'assets/Edible oil.png',
      'text': 'Edible oil',
      'bgColor': Color(0xFFE3FAF5),
    },
    {
      'image': 'assets/Household.png',
      'text': 'Household',
      'bgColor': Color(0xFFFFEDF0),
    },
    {
      'image': 'assets/Babycare.png',
      'text': 'Babycare',
      'bgColor': Color(0xFFE9F5FF),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        centerTitle: true,
        title: const Text(
          'Categories',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w600,
            fontSize: 17,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.tune, color: Colors.black),
            onPressed: () {
              // Handle filter action
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: GridView.builder(
          itemCount: categoryData.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 20,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemBuilder: (context, index) {
            final category = categoryData[index];
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(onTap: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => CategoryDetailPage(),));
                },
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: category['bgColor'],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Image.asset(
                              category['image'],
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          category['text'],
                          style: const TextStyle(
                            fontSize: 13,
                            color: Colors.black87,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
