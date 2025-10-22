import 'package:flutter/material.dart';

class RadioModel {
  bool isSelected;
  String? text;
  final IconData icon;

  RadioModel(
    this.isSelected,
    this.icon, {
    this.text,
  });
}
