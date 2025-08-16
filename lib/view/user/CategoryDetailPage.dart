import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class CategoryDetailPage extends StatelessWidget {
  const CategoryDetailPage({super.key});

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
          "Vegetables",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 17,
          ),
        ),
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 12),
            child: Icon(Icons.tune, color: Colors.black),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(10.0),
        child: GridView.builder(
          itemCount: products.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.65, // Adjusted to prevent overflow
          ),
          itemBuilder: (context, index) {
            return ProductCard(product: products[index]);
          },
        ),
      ),
    );
  }
}

class Product {
  final String image;
  final String name;
  final String price;
  final String weight;
  final bool isNew;
  final String? discount;
  final bool isFavorite;

  Product({
    required this.image,
    required this.name,
    required this.price,
    required this.weight,
    this.isNew = false,
    this.discount,
    this.isFavorite = false,
  });
}

final List<Product> products = [
  Product(
    image: "assets/peach-24 1.png",
    name: "Fresh Peach",
    price: "\$8.00",
    weight: "dozen",
  ),
  Product(
    image: "assets/aocado-2 1.png",
    name: "Avacoda",
    price: "\$7.00",
    weight: "2.0 lbs",
    isNew: true,
  ),
  Product(
    image: "assets/pineapple-pieces.png",
    name: "Pineapple",
    price: "\$9.90",
    weight: "1.5 lbs",
    isFavorite: true,
  ),
  Product(
    image: "assets/grapes-31.png",
    name: "Black Grapes",
    price: "\$7.05",
    weight: "5.0 lbs",
    discount: "-16%",
  ),
  Product(
    image: "assets/pomegranate-11.png",
    name: "Pomegranate",
    price: "\$2.09",
    weight: "1.5 lbs",
    isNew: true,
  ),
  Product(
    image: "assets/green-fresh-broccoli.png",
    name: "Fresh Broccoli",
    price: "\$3.00",
    weight: "1 kg",
    isFavorite: true,
  ),
];

class ProductCard extends StatelessWidget {
  final Product product;

  const ProductCard({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Stack(
            children: [
              Container(
                height: 90,
                alignment: Alignment.center,
                child: Image.network(product.image, height: 65),
              ),
              if (product.isNew)
                const Positioned(
                  top: 8,
                  left: 8,
                  child: Badge(color: Colors.orange, text: "NEW"),
                ),
              if (product.discount != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Badge(color: Colors.pink, text: product.discount!),
                ),
              Positioned(
                top: 8,
                right: 8,
                child: Icon(
                  product.isFavorite ? Icons.favorite : Icons.favorite_border,
                  size: 18,
                  color: product.isFavorite ? Colors.red : Colors.grey,
                ),
              )
            ],
          ),
          const SizedBox(height: 8),
          Text(
            product.price,
            style: TextStyle(
              color: HexColor("#60C250"),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            product.name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13.5,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            product.weight,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: product.isNew || product.discount != null
                ? AddQuantityRow()
                : AddToCartButton(),
          )
        ],
      ),
    );
  }
}

class Badge extends StatelessWidget {
  final Color color;
  final String text;

  const Badge({super.key, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(color: Colors.white, fontSize: 10),
      ),
    );
  }
}

class AddToCartButton extends StatelessWidget {
  const AddToCartButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        border: Border.all(color: HexColor("#60C250")),
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Center(
        child: Text(
          "Add to cart",
          style: TextStyle(
            color: Colors.black,
            fontSize: 13,
          ),
        ),
      ),
    );
  }
}

class AddQuantityRow extends StatelessWidget {
  const AddQuantityRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 34,
      decoration: BoxDecoration(
        border: Border.all(color: HexColor("#60C250")),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: const [
          Icon(Icons.remove, size: 18),
          Text("1", style: TextStyle(fontSize: 13)),
          Icon(Icons.add, size: 18),
        ],
      ),
    );
  }
}
