import 'package:flutter/material.dart';

enum HSTriangleDirection {
  left,
  right,
  top,
  bottom,
}

///三角形，指定三角形的宽高和箭头所指方向即可
class HSTriangle extends StatelessWidget {
  const HSTriangle({
    super.key,
    required this.direction,
    required this.width,
    required this.height,
    this.color = Colors.white,
    this.boxShadow,
  });

  final HSTriangleDirection direction;
  final double width;
  final double height;
  final Color color;
  final List<BoxShadow>? boxShadow;

  @override
  Widget build(BuildContext context) {
    Border? border;
    if (direction == HSTriangleDirection.left) {
      border = Border(
        left: BorderSide(
          color: color,
          width: width,
        ),
        top: BorderSide(
          color: Colors.transparent,
          width: height / 2,
        ),
        bottom: BorderSide(
          color: Colors.transparent,
          width: height / 2,
        ),
      );
    } else if (direction == HSTriangleDirection.right) {
      border = Border(
        right: BorderSide(
          color: color,
          width: width,
        ),
        top: BorderSide(
          color: Colors.transparent,
          width: height / 2,
        ),
        bottom: BorderSide(
          color: Colors.transparent,
          width: height / 2,
        ),
      );
    } else if (direction == HSTriangleDirection.top) {
      border = Border(
        bottom: BorderSide(
          color: color,
          width: height,
        ),
        right: BorderSide(
          color: Colors.transparent,
          width: width / 2,
        ),
        left: BorderSide(
          color: Colors.transparent,
          width: width / 2,
        ),
      );
    } else if (direction == HSTriangleDirection.bottom) {
      border = Border(
        top: BorderSide(
          color: color,
          width: height,
        ),
        right: BorderSide(
          color: Colors.transparent,
          width: width / 2,
        ),
        left: BorderSide(
          color: Colors.transparent,
          width: width / 2,
        ),
      );
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        border: border,
        boxShadow: boxShadow,
      ),
    );
  }
}
