import 'package:flutter/material.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipOval(
          child: Image.asset('assets/brand/logo.jpg',
              height: 33,
              width: 33,
              fit: BoxFit.cover,
              semanticLabel: 'Qumawear'),
        ),
        const SizedBox(width: 9),
        const Flexible(
          child: Text('QUMAWEAR',
              overflow: TextOverflow.ellipsis,
              style:
                  TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2)),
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
        final photos = Row(
          children: [
            for (final file in ['jeltoqsan', 'janaozen', 'qantar'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(3),
                    child: Image.asset('assets/brand/$file.jpg'),
                  ),
                ),
              ),
          ],
        );
        final title = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('QUMAWEAR   /   COLLECTION 01',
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
                      fontWeight: FontWeight.w900,
                      fontSize: wide ? 99 : 48,
                      height: .95,
                      letterSpacing: -1.6)),
            ),
            const SizedBox(height: 16),
            const Text('Qusañ, интеллигентно qu!',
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
              child: const Text('Смотреть коллекцию'),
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
