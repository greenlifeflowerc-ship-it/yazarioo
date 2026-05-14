import 'package:flutter/material.dart';
import 'models/skin_model.dart';

class SkinData {
  static final List<SkinModel> skins = [
    // Basic Colors
    SkinModel(id: 'red', name: 'Red', type: SkinType.color, primaryColor: Colors.red, category: 'Basic'),
    SkinModel(id: 'blue', name: 'Blue', type: SkinType.color, primaryColor: Colors.blue, category: 'Basic'),
    SkinModel(id: 'green', name: 'Green', type: SkinType.color, primaryColor: Colors.green, category: 'Basic'),
    SkinModel(id: 'purple', name: 'Purple', type: SkinType.color, primaryColor: Colors.purple, category: 'Basic'),
    SkinModel(id: 'orange', name: 'Orange', type: SkinType.color, primaryColor: Colors.orange, category: 'Basic'),
    SkinModel(id: 'pink', name: 'Pink', type: SkinType.color, primaryColor: Colors.pink, category: 'Basic'),
    SkinModel(id: 'teal', name: 'Teal', type: SkinType.color, primaryColor: Colors.teal, category: 'Basic'),
    SkinModel(id: 'yellow', name: 'Yellow', type: SkinType.color, primaryColor: Colors.yellow, category: 'Basic'),
    
    // Patterns
    SkinModel(
      id: 'dots', 
      name: 'Polka Dots', 
      type: SkinType.pattern, 
      primaryColor: Colors.white, 
      secondaryColor: Colors.blue, 
      dnaCost: 100,
      category: 'Basic'
    ),
    SkinModel(
      id: 'stripes', 
      name: 'Stripes', 
      type: SkinType.pattern, 
      primaryColor: Colors.orange, 
      secondaryColor: Colors.black, 
      dnaCost: 150,
      category: 'Basic'
    ),
    SkinModel(
      id: 'gradient', 
      name: 'Gradient', 
      type: SkinType.pattern, 
      primaryColor: Colors.purple, 
      secondaryColor: Colors.blue, 
      dnaCost: 200,
      category: 'Basic'
    ),

    // Special
    SkinModel(id: 'crown', name: 'Crown', type: SkinType.special, category: 'Special', dnaCost: 500),
    SkinModel(id: 'star', name: 'Star', type: SkinType.special, category: 'Special', dnaCost: 500),
    SkinModel(id: 'checkered', name: 'Checkered', type: SkinType.pattern, primaryColor: Colors.white, secondaryColor: Colors.black, category: 'Special', dnaCost: 300),
    SkinModel(id: 'rainbow', name: 'Rainbow', type: SkinType.special, category: 'Special', dnaCost: 1000),
  ];

  static SkinModel? getSkin(String? id) {
    if (id == null) return null;
    try {
      return skins.firstWhere((s) => s.id == id);
    } catch (_) {
      return null;
    }
  }
}
