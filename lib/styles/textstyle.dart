import 'package:flutter/material.dart';

TextStyle textStyle({
  double fontsize = 12,
  Color fontColor = Colors.black,
  bool bold = false,
}) {
  return TextStyle(
    fontSize: fontsize,
    color: fontColor,
    fontWeight: bold ? FontWeight.bold : FontWeight.normal,
  );
}
