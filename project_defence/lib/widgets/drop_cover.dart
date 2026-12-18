import 'package:flutter/material.dart';
import 'brand_image.dart';

const displayFace = 'Unbounded';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const ColoredBox(
          color: Color(0xFFF4E8D0),
          child: Padding(
            padding: EdgeInsets.all(4),
            child:
                BrandImage('assets/brand/quma-logo.png', height: 29, width: 29),
          ),
        ),
        const SizedBox(width: 9),
        const Flexible(
          child: Text('QUMAWEAR',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                  fontFamily: displayFace,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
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
    const cream = Color(0xFFF5E9C9);
    const dark = Color(0xFF151414);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > 620;
        final photos = ColoredBox(
          color: Colors.white,
          child: BrandImage('assets/brand/archive/DB6kdQENxu5.jpg',
              fit: BoxFit.cover,
              height: wide ? 365 : 187,
              width: double.infinity),
        );
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('QUMAWEAR   /   01-ТОПТАМА',
                style: TextStyle(
                    color: cream,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                    fontSize: 10)),
            const SizedBox(height: 24),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text('86 / 11 / 22',
                  style: TextStyle(
                      color: cream,
                      fontFamily: displayFace,
                      fontWeight: FontWeight.w800,
                      fontSize: wide ? 74 : 37,
                      height: .95,
                      letterSpacing: -1.6)),
            ),
            const SizedBox(height: 16),
            const Text('Әр санның өз тарихы бар.',
                style: TextStyle(color: cream, fontSize: 13)),
            const SizedBox(height: 17),
            FilledButton(
              onPressed: openCatalog,
              style: FilledButton.styleFrom(
                backgroundColor: cream,
                foregroundColor: dark,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3)),
              ),
              child: const Text('Топтаманы көру ↗'),
            ),
          ],
        );
        return DecoratedBox(
          decoration: BoxDecoration(
              color: dark, borderRadius: BorderRadius.circular(6)),
          child: Padding(
            padding: EdgeInsets.all(wide ? 40 : 18),
            child: wide
                ? Row(children: [
                    Expanded(child: title),
                    const SizedBox(width: 18),
                    Expanded(child: photos)
                  ])
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [title, const SizedBox(height: 16), photos]),
          ),
        );
      },
    );
  }
}
