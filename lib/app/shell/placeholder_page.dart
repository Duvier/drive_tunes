import 'package:drive_tunes/shared/design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Pantalla provisional para destinos de navegación aún sin implementar.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: DSColors.canvas,
      appBar: AppBar(
        backgroundColor: DSColors.canvas,
        centerTitle: true,
        title: Text(title, style: DSTypography.h2),
      ),
      body: Center(child: Text('Coming soon', style: DSTypography.caption)),
    );
  }
}
