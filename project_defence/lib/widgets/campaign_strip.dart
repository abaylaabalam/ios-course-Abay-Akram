import 'package:flutter/material.dart';
import 'brand_image.dart';

const campaignOrange = Color(0xFFFF5129);

class CampaignStrip extends StatelessWidget {
  const CampaignStrip({super.key, required this.wide, required this.onOpen});
  final bool wide;
  final ValueChanged<int> onOpen;

  static const tiles = [
    (1011, 'Жаңаөзен 11', 'campaign-janaozen'),
    (1103, 'Көкпар', 'campaign-kokpar'),
    (1022, 'Қаңтар 22', 'campaign-qantar'),
    (1104, 'Нан мен май', 'campaign-nan'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          wide ? 38 : 16, wide ? 56 : 24, wide ? 38 : 16, wide ? 38 : 24),
      child: Column(
        children: [
          for (var start = 0; start < tiles.length; start += wide ? 4 : 2) ...[
            if (start > 0) const SizedBox(height: 10),
            Row(
              children: [
                for (var i = start; i < start + (wide ? 4 : 2); i++) ...[
                  if (i > start) SizedBox(width: wide ? 18 : 10),
                  Expanded(
                    child: Tooltip(
                      message: tiles[i].$2,
                      child: InkWell(
                        onTap: () => onOpen(tiles[i].$1),
                        child: AspectRatio(
                          aspectRatio: .76,
                          child: BrandImage(
                            'assets/brand/${tiles[i].$3}.jpg',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}
