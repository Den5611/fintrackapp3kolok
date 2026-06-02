// ignore_for_file: camel_case_types

import 'package:flutter/material.dart';

class Model_Category {
  String name;
  Icon icon;
  bool isSelected;
  Color color;

  Model_Category({
    required this.name,
    required this.icon,
    required this.isSelected,
    required this.color,
  });

  static List<Model_Category> getRedCategories() {
    return [
      Model_Category(
        name: 'Food',
        icon: const Icon(Icons.fastfood_outlined),
        color: Colors.red,
        isSelected: false,
      ),
      Model_Category(
        name: 'Transport',
        icon: const Icon(Icons.emoji_transportation_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Hobby/Fun',
        icon: const Icon(Icons.sports_esports_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Shopping',
        icon: const Icon(Icons.shopping_bag_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Home/Bills',
        icon: const Icon(Icons.home_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Health',
        icon: const Icon(Icons.medical_services_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Travel',
        icon: const Icon(Icons.flight_takeoff_outlined),
        isSelected: false,
        color: Colors.red,
      ),
      Model_Category(
        name: 'Education',
        icon: const Icon(Icons.school_outlined),
        isSelected: false,
        color: Colors.red,
      ),
    ];
  }

  static List<Model_Category> getGreenCategories() {
    return [
      Model_Category(
        name: 'Salary',
        icon: const Icon(Icons.payments_outlined),
        color: Colors.green,
        isSelected: false,
      ),
      Model_Category(
        name: 'Gift',
        icon: const Icon(Icons.card_giftcard_sharp),
        isSelected: false,
        color: Colors.green,
      ),
      Model_Category(
        name: 'Bonus',
        icon: const Icon(Icons.star_outline),
        isSelected: false,
        color: Colors.green,
      ),
      Model_Category(
        name: 'Investment',
        icon: const Icon(Icons.trending_up_outlined),
        isSelected: false,
        color: Colors.green,
      ),
      Model_Category(
        name: 'Freelance',
        icon: const Icon(Icons.computer_outlined),
        isSelected: false,
        color: Colors.green,
      ),
      Model_Category(
        name: 'Refund',
        icon: const Icon(Icons.assignment_return_outlined),
        isSelected: false,
        color: Colors.green,
      ),
      Model_Category(
        name: 'Other',
        icon: const Icon(Icons.more_horiz_outlined),
        isSelected: false,
        color: Colors.green,
      ),
    ];
  }
}
