import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:web/web.dart' as web;

Widget brandAsset(String path, double? width, double? height, BoxFit fit) {
  return SizedBox(
    width: width,
    height: height,
    child: HtmlElementView.fromTagName(
      key: ValueKey(path),
      tagName: 'img',
      hitTestBehavior: PlatformViewHitTestBehavior.transparent,
      onElementCreated: (element) {
        final img = element as web.HTMLImageElement;
        img.alt = '';
        img.style
          ..width = '100%'
          ..height = '100%'
          ..display = 'block'
          ..pointerEvents = 'none'
          ..objectPosition = 'center'
          ..objectFit = switch (fit) {
            BoxFit.cover => 'cover',
            BoxFit.fill => 'fill',
            BoxFit.none => 'none',
            BoxFit.scaleDown => 'scale-down',
            _ => 'contain',
          };
        img.src = Uri.base.resolve('assets/$path').toString();
      },
    ),
  );
}
