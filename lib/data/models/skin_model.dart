import 'package:flutter/material.dart';

enum SkinType { color, pattern, image, special }

class SkinModel {
  final String id;
  final String name;
  final SkinType type;
  final String? imagePath;
  final Color? primaryColor;
  final Color? secondaryColor;
  final int dnaCost;
  final int coinCost;
  final bool isPremium;
  final String category;

  SkinModel({
    required this.id,
    required this.name,
    required this.type,
    this.imagePath,
    this.primaryColor,
    this.secondaryColor,
    this.dnaCost = 0,
    this.coinCost = 0,
    this.isPremium = false,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type.index,
    'imagePath': imagePath,
    'primaryColor': primaryColor?.value,
    'secondaryColor': secondaryColor?.value,
    'dnaCost': dnaCost,
    'coinCost': coinCost,
    'isPremium': isPremium,
    'category': category,
  };
}
