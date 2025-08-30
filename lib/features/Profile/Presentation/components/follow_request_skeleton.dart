import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class FollowRequestSkeleton extends StatelessWidget {
  final double width;
  const FollowRequestSkeleton({super.key, required this.width});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: width * 0.02, vertical: width * 0.01),
      margin: EdgeInsets.symmetric(horizontal: width * 0.02, vertical: width * 0.01),
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(width * 0.05),
      ),
      child: ListTile(
        leading: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: CircleAvatar(
            radius: width * 0.075,
            backgroundColor: Colors.grey[300],
          ),
        ),
        title: Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            height: width * 0.035,
            width: width * 0.5,
            color: Colors.grey[300],
          ),
        ),
        subtitle: Padding(
          padding: EdgeInsets.only(top: width * 0.01),
          child: Shimmer.fromColors(
            baseColor: Colors.grey[300]!,
            highlightColor: Colors.grey[100]!,
            child: Container(
              height: width * 0.025,
              width: width * 0.3,
              color: Colors.grey[300],
            ),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: CircleAvatar(
                radius: width * 0.06,
                backgroundColor: Colors.grey[300],
              ),
            ),
            SizedBox(width: width * 0.02),
            Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: CircleAvatar(
                radius: width * 0.06,
                backgroundColor: Colors.grey[300],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
