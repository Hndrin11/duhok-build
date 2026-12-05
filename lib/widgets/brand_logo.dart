
import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  final double height;

  const BrandLogo({
    super.key,
    this.height = 72,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: height * 0.85,
            height: height * 0.85,
            decoration: BoxDecoration(
              color: const Color(0xFFD6A84F),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.apartment_rounded,
              color: Color(0xFF102A43),
              size: 32,
            ),
          ),
          const SizedBox(width: 9),
          const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'NERWAY',
                style: TextStyle(
                  color: Color(0xFFD6A84F),
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'DUHOK BUILD',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                ),
              ),
              Text(
                'Created by Hndrin.M.Nerway',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
