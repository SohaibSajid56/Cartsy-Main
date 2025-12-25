import 'package:flutter/material.dart';

class CategoryModel {
  final IconData icon;
  final String title;
  final String tagline;
  final List<Color> gradient;

  CategoryModel({
    required this.icon,
    required this.title,
    required this.tagline,
    required this.gradient,
  });
}
