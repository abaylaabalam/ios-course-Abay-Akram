import 'package:flutter/material.dart';
import '../models/product.dart';
import 'product_photo.dart';
import 'campaign_strip.dart';
import 'whatsapp_button.dart';

class LookbookEntry extends StatelessWidget {
  const LookbookEntry({super.key, required this.item, required this.onOpen});
  final Product item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onOpen,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Semantics(
                button: true,
                label: '${item.title}: тауарды ашу',
                child: ProductPhoto(product: item),
              ),
            ),
            const SizedBox(height: 11),
            Text(item.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            if (item.priceOnRequest)
              Center(
                child: WhatsAppButton(
                  label: 'Бағасын сұрау',
                  compact: true,
                  message: priceQuestion(item.title),
                ),
              )
            else
              Text(item.displayPrice,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            const SizedBox(height: 8),
            Center(
              child: FilledButton(
                onPressed: onOpen,
                style: FilledButton.styleFrom(
                  backgroundColor: campaignOrange,
                  foregroundColor: Colors.black,
                  minimumSize: const Size(115, 40),
                  textStyle: const TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13),
                ),
                child: const Text('Сатып алу'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
