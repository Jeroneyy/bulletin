import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import '../../config/app_theme.dart';

class ShimmerLoading extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const ShimmerLoading({super.key, this.width = double.infinity, this.height = 100, this.borderRadius = 12});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceContainer,
      highlightColor: AppTheme.borderLight,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(color: AppTheme.surfaceContainer, borderRadius: BorderRadius.circular(borderRadius)),
      ),
    );
  }

  static Widget card() {
    return const Padding(padding: EdgeInsets.only(bottom: 16), child: ShimmerLoading(height: 120));
  }

  static Widget list({int count = 3}) {
    return Column(children: List.generate(count, (_) => card()));
  }
}
