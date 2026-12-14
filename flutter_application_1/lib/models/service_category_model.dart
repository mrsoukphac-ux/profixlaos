import 'package:flutter/material.dart';

/// Model for Home Repair & Home Cleaning Categories
/// (ໝວດໝູ່ບໍລິການຊ່າງສ້ອມແປງບ້ານ ແລະ ອະນາໄມບ້ານ)
class ServiceCategoryModel {
  final String id;
  final String nameLao;
  final String nameEn;
  final String descriptionLao;
  final String iconName;
  final int colorHex;

  const ServiceCategoryModel({
    required this.id,
    required this.nameLao,
    required this.nameEn,
    required this.descriptionLao,
    required this.iconName,
    required this.colorHex,
  });

  Color get color => Color(colorHex);

  IconData get iconData {
    switch (iconName) {
      case 'electrical':
        return Icons.electrical_services_rounded;
      case 'plumbing':
        return Icons.plumbing_rounded;
      case 'ac':
        return Icons.ac_unit_rounded;
      case 'cleaning':
        return Icons.cleaning_services_rounded;
      case 'general':
      case 'carpentry':
        return Icons.handyman_rounded;
      case 'painting':
        return Icons.format_paint_rounded;
      case 'appliance':
        return Icons.kitchen_rounded;
      case 'aluminum':
        return Icons.window_rounded;
      case 'cctv':
        return Icons.videocam_rounded;
      case 'roof':
        return Icons.roofing_rounded;
      case 'welding':
        return Icons.hardware_rounded;
      case 'sofa':
        return Icons.weekend_rounded;
      case 'garden':
        return Icons.yard_rounded;
      case 'lock':
        return Icons.lock_reset_rounded;
      case 'it':
        return Icons.router_rounded;
      default:
        return Icons.home_repair_service_rounded;
    }
  }

  factory ServiceCategoryModel.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryModel(
      id: (json['id'] ?? '').toString(),
      nameLao: (json['name_lao'] ?? json['name'] ?? '').toString(),
      nameEn: (json['name_en'] ?? '').toString(),
      descriptionLao: (json['description_lao'] ?? '').toString(),
      iconName: (json['icon_name'] ?? 'general').toString(),
      colorHex: int.tryParse(json['color_hex']?.toString() ?? '') ?? 0xFF1976D2,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_lao': nameLao,
      'name_en': nameEn,
      'description_lao': descriptionLao,
      'icon_name': iconName,
      'color_hex': colorHex,
    };
  }
}
