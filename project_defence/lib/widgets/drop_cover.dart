import 'package:flutter/material.dart';
import '../services/catalog_api.dart';

class BrandMark extends StatelessWidget {
  const BrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/brand/logo.png',
      height: 29,
      width: 142,
      fit: BoxFit.contain,
      alignment: Alignment.centerLeft,
      semanticLabel: 'Qumawear',
      color: Theme.of(context).colorScheme.onSurface,
      errorBuilder: (_, error, stack) => const Text(
        'QUMAWEAR',
        style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.2),
      ),
    );
  }
}

class DropCover extends StatelessWidget {
  const DropCover({super.key});

  @override
  Widget build(BuildContext context) {
    const light = Color(0xFFF5EFE3);
    const dark = Color(0xFF20201D);
    const accent = Color(0xFFECA36F);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth > 620;
        final headline = wide ? 68.0 : 42.0;
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: ColoredBox(
            color: dark,
            child: Stack(
              children: [
                const Positioned.fill(
                  child: CustomPaint(painter: _PrintGrid()),
                ),
                Padding(
                  padding: EdgeInsets.all(wide ? 34 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'QUMAWEAR  /  ALMATY, KZ',
                        style: TextStyle(
                          color: accent,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'DROP\nAUGUSTOS',
                        style: TextStyle(
                          color: light,
                          fontWeight: FontWeight.w900,
                          fontSize: headline,
                          height: .91,
                          letterSpacing: -1.6,
                        ),
                      ),
                      const SizedBox(height: 21),
                      const Text(
                        'Өз тарихы бар киім.',
                        style: TextStyle(color: light, fontSize: 14),
                      ),
                      if (CatalogApi.isDemo) ...[
                        const SizedBox(height: 12),
                        const Text('Предпросмотр · демо-товары',
                            style: TextStyle(
                                color: Color(0xFFC0B7A8), fontSize: 11)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PrintGrid extends CustomPainter {
  const _PrintGrid();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF4A443C)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    final start = size.width * .63;
    for (double y = 23; y < size.height; y += 21) {
      canvas.drawLine(Offset(start, y), Offset(size.width, y), paint);
    }
    for (double x = start; x < size.width; x += 21) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    final radical = paint..color = const Color(0xFF997059);
    final center = Offset(size.width * .87, size.height * .54);
    canvas.drawCircle(center, size.height * .26, radical);
    canvas.drawCircle(center, size.height * .17, radical);
    canvas.drawLine(Offset(center.dx, center.dy - 68),
        Offset(center.dx, center.dy + 68), radical);
    canvas.drawLine(Offset(center.dx - 68, center.dy),
        Offset(center.dx + 68, center.dy), radical);
  }

  @override
  bool shouldRepaint(_PrintGrid oldDelegate) => false;
}
