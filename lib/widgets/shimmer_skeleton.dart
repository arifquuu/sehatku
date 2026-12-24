import 'package:flutter/material.dart';

import '../theme/sehatku_theme.dart';

class SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double borderRadius;

  const SkeletonBox({
    super.key,
    required this.width,
    required this.height,
    this.borderRadius = 8,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = SehatKuColors.isDark(context)
        ? const Color(0xFF1D3238)
        : const Color(0xFFDDE8E7);
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
    );
  }
}

class ArticleSkeletonList extends StatefulWidget {
  final int itemCount;

  const ArticleSkeletonList({super.key, this.itemCount = 3});

  @override
  State<ArticleSkeletonList> createState() => _ArticleSkeletonListState();
}

class _ArticleSkeletonListState extends State<ArticleSkeletonList>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
      lowerBound: 0.45,
      upperBound: 1.0,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 0.85;
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Column(
        children: List.generate(
          widget.itemCount,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: const [
                        SkeletonBox(width: 96, height: 22, borderRadius: 6),
                        SkeletonBox(width: 72, height: 14, borderRadius: 6),
                      ],
                    ),
                    const SizedBox(height: 10),
                    const SkeletonBox(
                      width: double.infinity,
                      height: 16,
                      borderRadius: 6,
                    ),
                    const SizedBox(height: 8),
                    const SkeletonBox(
                      width: 240,
                      height: 13,
                      borderRadius: 6,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
