import 'package:flutter/material.dart';
import 'package:hexcolor/hexcolor.dart';

class CustomBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTabSelected;

  const CustomBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      alignment: Alignment.bottomCenter,
      children: [
        Container(
          height: 50, // ⬅️ Decreased height
          decoration: const BoxDecoration(
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, -2),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildIcon(Icons.home, 0),
              _buildIcon(Icons.favorite_border, 1),
              _buildIcon(Icons.person_outline, 2),
              const SizedBox(width: 56), // space for floating button
            ],
          ),
        ),

        Positioned(
          bottom: 12, // ⬅️ Decreased from 20
          right: 20,
          child: GestureDetector(
            onTap: () => onTabSelected(3),
            child: Container(
              height: 48, // ⬅️ Smaller button
              width: 48,
              decoration: BoxDecoration(
                color: HexColor('#60C250'),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    offset: const Offset(0, 4),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Colors.white,
                size: 24, // ⬅️ Icon size adjusted
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIcon(IconData iconData, int index) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => onTabSelected(index),
      child: Icon(
        iconData,
        color: isSelected ? Colors.black : Colors.grey,
        size: 22, // ⬅️ Slightly smaller icon
      ),
    );
  }
}
