import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class CommentSkeletonList extends StatelessWidget {
  final double width;
  final double height;
  final int itemCount;

  const CommentSkeletonList({
    super.key,
    required this.width,
    required this.height,
    this.itemCount = 6,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: itemCount,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) =>
          CommentSkeleton(width: width, height: height),
    );
  }
}

class CommentSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const CommentSkeleton({super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: height * 0.01),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              width: width * 0.12,
              height: width * 0.12,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            ),
          ),
          SizedBox(width: width * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: width * 0.3,
                    height: height * 0.015,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: height * 0.01),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: width * 0.6,
                    height: height * 0.02,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: height * 0.01),
                Shimmer.fromColors(
                  baseColor: Colors.grey[300]!,
                  highlightColor: Colors.grey[100]!,
                  child: Container(
                    width: width * 0.4,
                    height: height * 0.02,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
