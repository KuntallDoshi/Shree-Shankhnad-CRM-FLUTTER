import 'package:flutter/material.dart';

const String crmLogoAsset = 'assets/images/ssr_logo.png';

class CrmBrandLogo extends StatelessWidget {
  const CrmBrandLogo({
    super.key,
    this.size = 44,
    this.borderColor = const Color(0xFFD9A441),
    this.borderWidth = 1.5,
  });

  final double size;
  final Color borderColor;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: const Color(0xFF1A1A1A),
        border: borderWidth > 0
            ? Border.all(color: borderColor, width: borderWidth)
            : null,
        boxShadow: const [
          BoxShadow(
            color: Color(0x22000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        crmLogoAsset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        errorBuilder: (_, _, _) => Icon(
          Icons.domain_rounded,
          color: const Color(0xFFD9A441),
          size: size * 0.56,
        ),
      ),
    );
  }
}
