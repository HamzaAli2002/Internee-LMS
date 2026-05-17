import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class _ShimmerBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  const _ShimmerBox(
      {required this.width,
      required this.height,
      this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

Widget _shimmer(Widget child) {
  return Shimmer.fromColors(
    baseColor: const Color(0xFFE2E8F0),
    highlightColor: const Color(0xFFF8FAFC),
    child: child,
  );
}

class ShimmerCourseGrid extends StatelessWidget {
  const ShimmerCourseGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.72,
      ),
      itemCount: 6,
      itemBuilder: (_, __) => _shimmer(
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 100,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius:
                      BorderRadius.vertical(top: Radius.circular(14)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(width: 60, height: 14),
                    const SizedBox(height: 8),
                    _ShimmerBox(width: double.infinity, height: 14),
                    const SizedBox(height: 4),
                    _ShimmerBox(width: 100, height: 12),
                    const SizedBox(height: 10),
                    _ShimmerBox(width: 80, height: 12),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ShimmerCourseDetail extends StatelessWidget {
  const ShimmerCourseDetail({super.key});

  @override
  Widget build(BuildContext context) {
    return _shimmer(
      SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _ShimmerBox(width: double.infinity, height: 220, radius: 16),
            const SizedBox(height: 16),
            _ShimmerBox(width: 200, height: 24),
            const SizedBox(height: 8),
            _ShimmerBox(width: double.infinity, height: 14),
            const SizedBox(height: 4),
            _ShimmerBox(width: 280, height: 14),
            const SizedBox(height: 20),
            _ShimmerBox(width: double.infinity, height: 80, radius: 12),
            const SizedBox(height: 20),
            _ShimmerBox(width: 160, height: 20),
            const SizedBox(height: 12),
            ...List.generate(
                4,
                (_) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _ShimmerBox(
                          width: double.infinity, height: 56, radius: 12),
                    )),
          ],
        ),
      ),
    );
  }
}
