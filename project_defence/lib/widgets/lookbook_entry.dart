import 'package:flutter/material.dart';
import '../models/product.dart';
import 'drop_cover.dart';
import 'product_photo.dart';

class LookbookEntry extends StatelessWidget {
  const LookbookEntry(
      {super.key,
      required this.item,
      required this.index,
      required this.onOpen});
  final Product item;
  final int index;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      child: LayoutBuilder(
        builder: (context, bounds) {
          final wide = bounds.maxWidth > 610;
          final photo = SizedBox(
              height: wide ? 340 : 150, child: ProductPhoto(product: item));
          final number = (index + 1).toString().padLeft(2, '0');
          final text = Padding(
            padding: EdgeInsets.all(wide ? 27 : 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$number  /  ТОПТАМА',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                        fontSize: 9)),
                const SizedBox(height: 8),
                Text(item.title,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontFamily: item.currency == 'KZT' ? null : displayFace,
                        fontWeight: FontWeight.w800,
                        fontSize: wide ? 29 : 13)),
                const SizedBox(height: 6),
                Text(item.displayPrice),
                const SizedBox(height: 7),
                TextButton(
                    onPressed: onOpen, child: const Text('Үлгіні көру ↗')),
              ],
            ),
          );
          return InkWell(
            onTap: onOpen,
            child: Row(
              children: index.isOdd
                  ? [
                      Expanded(flex: wide ? 4 : 1, child: text),
                      Expanded(flex: wide ? 5 : 1, child: photo)
                    ]
                  : [
                      Expanded(flex: wide ? 5 : 1, child: photo),
                      Expanded(flex: wide ? 4 : 1, child: text)
                    ],
            ),
          );
        },
      ),
    );
  }
}
