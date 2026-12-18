import 'package:flutter/material.dart';

Widget brandAsset(String path, double? width, double? height, BoxFit fit) =>
    Image.asset(path, width: width, height: height, fit: fit);
