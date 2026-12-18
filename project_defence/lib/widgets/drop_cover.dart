import 'package:flutter/material.dart';
import 'brand_image.dart';

const displayFace = 'MedeoDisplay';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandImage('assets/brand/quma-logo-white.png', height: 34, width: 34),
        SizedBox(width: 9),
        Flexible(
          child: Text('QUMAWEAR',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontFamily: displayFace,
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  letterSpacing: .6)),
        ),
      ],
    );
  }
}

class DropCover extends StatelessWidget {
  const DropCover({super.key, required this.openCatalog, required this.height});
  final VoidCallback openCatalog;
  final double height;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.sizeOf(context);
    final phone = media.width < 720;
    return SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const ColoredBox(color: Color(0xFF080808)),
          ExcludeSemantics(
            child: BrandImage(
              phone
                  ? 'assets/brand/campaign-mobile.jpg'
                  : 'assets/brand/campaign-86.jpg',
              fit: phone ? BoxFit.contain : BoxFit.cover,
            ),
          ),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x65000000),
                  Color(0x00000000),
                  Color(0x66000000)
                ],
                stops: [0, .32, 1],
              ),
            ),
          ),
          Positioned(
            bottom: phone ? 24 : height * .125,
            left: 20,
            right: 20,
            child: Center(
              child: FilledButton(
                onPressed: openCatalog,
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  minimumSize: Size(media.width < 480 ? 210 : 274, 60),
                  textStyle: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w700),
                ),
                child: const Text('Топтаманы көру'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
