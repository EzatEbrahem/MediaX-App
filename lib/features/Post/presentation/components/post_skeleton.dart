import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class PostSkeleton extends StatelessWidget {
  final double width;
  final double height;

  const PostSkeleton({super.key, required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 6,
      color: Colors.white,
      shadowColor: Colors.black,
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Padding(
        padding: EdgeInsets.all(width * 0.03),
        child: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: width * 0.13,
                    height: width * 0.13,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: width * 0.036),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: width * 0.3,
                        height: height * 0.02,
                        color: Colors.white,
                      ),
                      SizedBox(height: height * 0.009),
                      Container(
                        width: width * 0.2,
                        height: height * 0.015,
                        color: Colors.white,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: height * 0.04),
              Container(
                width: double.infinity,
                height: height * 0.02,
                color: Colors.white,
              ),
              SizedBox(height: height * 0.05),
              Container(
                width: width * 0.6,
                height: height * 0.02,
                color: Colors.white,
              ),
              SizedBox(height: height * 0.05),
              Row(
                children: [
                  Container(
                    width: width * 0.15,
                    height: height * 0.04,
                    color: Colors.white,
                  ),
                  const Spacer(),
                  Container(
                    width: width * 0.2,
                    height: height * 0.04,
                    color: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
