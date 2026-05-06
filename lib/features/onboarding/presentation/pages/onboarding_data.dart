import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';

class OnboardingPage {
  final String title;
  final String subtitle;
  final String label;
  final Color accentColor;
  // ignore: library_private_types_in_public_api
  final _FurniturePainterType painterType;

  const OnboardingPage({
    required this.title,
    required this.subtitle,
    required this.label,
    required this.accentColor,
    // ignore: library_private_types_in_public_api
    required this.painterType,
  });
}

enum _FurniturePainterType { scan, design, ar }

const List<OnboardingPage> kOnboardingPages = [
  OnboardingPage(
    label: '01 / SCAN',
    title: 'Point. Scan.\nMeasure.',
    subtitle:
        'Aim your camera at any room and Livora maps the space in seconds — walls, floor, dimensions, all captured automatically.',
    accentColor: AppColors.bronze,
    painterType: _FurniturePainterType.scan,
  ),
  OnboardingPage(
    label: '02 / DESIGN',
    title: 'AI builds\nyour room.',
    subtitle:
        'Tell us your style and budget. Our AI generates three complete interior designs tailored exactly to your taste and space.',
    accentColor: AppColors.bronzeLight,
    painterType: _FurniturePainterType.design,
  ),
  OnboardingPage(
    label: '03 / PLACE',
    title: 'See it before\nyou buy it.',
    subtitle:
        'Drop any piece of furniture into your room in AR at real scale. Walk around it, rotate it, change the color — then buy in one tap.',
    accentColor: AppColors.creamDark,
    painterType: _FurniturePainterType.ar,
  ),
];
