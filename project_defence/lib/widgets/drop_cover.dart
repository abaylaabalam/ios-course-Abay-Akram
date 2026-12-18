import 'package:flutter/material.dart';
import 'brand_image.dart';

const displayFace = 'Unbounded';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BrandImage('assets/brand/quma-logo-white.png', height: 32, width: 32),
        SizedBox(width: 10),
        Flexible(
          child: Text('QUMAWEAR',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontFamily: displayFace,
                  fontWeight: FontWeight.w800,
                  fontSize: 17)),
        ),
      ],
    );
  }
}

class DropCover extends StatelessWidget {
  const DropCover({super.key, required this.openCatalog});
  final VoidCallback openCatalog;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > 665;
        final panel = ColoredBox(
          color: const Color(0xFF101010),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
                wide ? 48 : 20, wide ? 44 : 27, wide ? 30 : 20, wide ? 42 : 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('QUMAWEAR   /   01-ТОПТАМА',
                    style: TextStyle(
                        color: Color(0xFFBEBEBE),
                        letterSpacing: 1.7,
                        fontSize: 10,
                        fontWeight: FontWeight.w700)),
                const SizedBox(height: 18),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text('86 / 11 / 22',
                      style: TextStyle(
                        color: Colors.white,
                        fontFamily: displayFace,
                        fontWeight: FontWeight.w800,
                        fontSize: wide ? 72 : 43,
                        height: 1.09,
                      )),
                ),
                const SizedBox(height: 13),
                const Text('Әр санның өз тарихы бар.',
                    style: TextStyle(color: Colors.white, fontSize: 15)),
                const SizedBox(height: 25),
                FilledButton(
                  onPressed: openCatalog,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    minimumSize: const Size(181, 47),
                  ),
                  child: const Text('Топтаманы көру ↗'),
                ),
              ],
            ),
          ),
        );
        final picture = ColoredBox(
          color: Colors.white,
          child: BrandImage('assets/brand/jeltoqsan.jpg',
              fit: BoxFit.contain,
              width: double.infinity,
              height: wide ? 428 : 213),
        );
        return wide
            ? ColoredBox(
                color: const Color(0xFF101010),
                child: Row(
                  children: [
                    Expanded(flex: 6, child: panel),
                    Expanded(flex: 5, child: picture)
                  ],
                ),
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [panel, picture]);
      },
    );
  }
}
