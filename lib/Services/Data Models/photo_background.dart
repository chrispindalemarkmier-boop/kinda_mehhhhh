import 'package:flutter/material.dart';

class PhotoBackground extends StatelessWidget {
  final Widget child;
  final String imagePath;
  final double opacity;

  const PhotoBackground({
    Key? key,
    required this.child,
    this.imagePath = 'assets/campus_bg.jpg',
    this.opacity = 0.2,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(imagePath),
          fit: BoxFit.cover,
          colorFilter: ColorFilter.mode(
            Colors.black.withOpacity(opacity),
            BlendMode.darken,
          ),
        ),
      ),
      child: child,
    );
  }
}
