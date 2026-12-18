import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/shop_store.dart';
import '../screens/cart_screen.dart';

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<ShopStore>().count;
    return IconButton(
      tooltip: 'Себет',
      onPressed: () => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const CartScreen()),
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        backgroundColor: const Color(0xFFFF5129),
        textColor: Colors.black,
        label: Text('$count'),
        child: const Icon(Icons.shopping_bag_outlined),
      ),
    );
  }
}
