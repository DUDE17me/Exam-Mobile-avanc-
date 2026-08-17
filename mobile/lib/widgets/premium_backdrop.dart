import 'package:flutter/material.dart';

class PremiumBackdrop extends StatelessWidget {
  final Widget child;

  const PremiumBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Deep Space Black Base
        Container(
          color: const Color(0xFF0F0F12),
        ),
        // 2. Liquid Glowing Silver Blob 1 (Top Left)
        Positioned(
          top: -80,
          left: -80,
          child: Container(
            width: 320,
            height: 320,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.18),
                  Colors.white.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // 3. Liquid Glowing Charcoal Blob 2 (Center Right)
        Positioned(
          top: 250,
          right: -100,
          child: Container(
            width: 380,
            height: 380,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF8E9EAB).withOpacity(0.12),
                  const Color(0xFF8E9EAB).withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // 4. Liquid Glowing Pure White Blob 3 (Bottom Left)
        Positioned(
          bottom: -100,
          left: -60,
          child: Container(
            width: 340,
            height: 340,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.white.withOpacity(0.15),
                  Colors.white.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ),
        // 5. Ambient Silver Diagonal Light
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [
                Colors.white.withOpacity(0.02),
                Colors.transparent,
                Colors.black.withOpacity(0.2),
              ],
            ),
          ),
        ),
        // Content overlay
        child,
      ],
    );
  }
}
