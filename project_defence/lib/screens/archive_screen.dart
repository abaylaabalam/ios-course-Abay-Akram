import 'package:flutter/material.dart';
import '../widgets/brand_image.dart';
import '../widgets/drop_cover.dart';

class ArchiveScreen extends StatelessWidget {
  const ArchiveScreen({super.key});
  static const images = [
    'DChFdV8xWGB',
    'DB6kdQENxu5',
    'CxxyNCVsKWj',
    'CxF3L_tMmM5',
    'CvuWNdusUkN',
    'CrbHZqSMY6J',
    'CfGrp48rADK',
    'Ce_eGmXMTIk',
    'Ce4FKIIrqiy',
    'Ce0gWgbL9MP',
    'Ceyn0y0LLwe',
    'Cd-rIU8rI5r',
    'Cd8Cxd6LlxH',
    'Cdyd-jNrRrW',
    'Cdx38Zksv5s',
    'Ccf_eusqgf0',
    'CcbZnuWr6-_',
    'CcbZhbsrEjN',
  ];

  String photoPath(int index) => 'assets/brand/archive/${images[index]}.jpg';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Архив Qumawear')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('LOOKBOOK / АРХИВ',
              style: TextStyle(
                  fontFamily: displayFace,
                  fontSize: 23,
                  fontWeight: FontWeight.w800)),
          const SizedBox(height: 6),
          const Text('Публичные кадры из @qumawear. Не каталог наличия.'),
          const SizedBox(height: 18),
          for (var group = 0; group < 3; group++) ...[
            BrandImage(photoPath(group * 6),
                height: 280, width: double.infinity, fit: BoxFit.contain),
            const SizedBox(height: 8),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 3),
                itemCount: 5,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, i) {
                  final file = photoPath(group * 6 + i + 1);
                  return InkWell(
                    onTap: () => showDialog<void>(
                      context: context,
                      builder: (_) => Dialog(
                          child: SizedBox(
                              width: 550,
                              height: 550,
                              child: BrandImage(file))),
                    ),
                    child: BrandImage(file,
                        width: 129, height: 129, fit: BoxFit.cover),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
          ],
        ],
      ),
    );
  }
}
