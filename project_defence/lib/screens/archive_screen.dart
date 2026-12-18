import 'package:flutter/material.dart';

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Архив Qumawear')),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 225,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
        ),
        itemCount: images.length,
        itemBuilder: (context, index) {
          final file = 'assets/brand/archive/${images[index]}.jpg';
          return InkWell(
            onTap: () => showDialog<void>(
              context: context,
              builder: (_) =>
                  Dialog(child: Image.asset(file, fit: BoxFit.contain)),
            ),
            child: Image.asset(file, fit: BoxFit.cover),
          );
        },
      ),
    );
  }
}
