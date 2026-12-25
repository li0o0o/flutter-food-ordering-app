import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../models/cart_controller.dart';
import '../models/menu_item.dart';
import '../utils/format.dart';
import '../widgets/fade_slide.dart';

const Color _primary = AppColors.primary;

class ItemDetailsPage extends StatefulWidget {
  final MenuItem item;
  const ItemDetailsPage({super.key, required this.item});

  @override
  State<ItemDetailsPage> createState() => _ItemDetailsPageState();
}

class _ItemDetailsPageState extends State<ItemDetailsPage> {
  late int _selected = widget.item.sizes.length > 1 ? 1 : 0;
  int _qty = 1;

  SizeOption get _size => widget.item.sizes[_selected];
  double get _total => _size.price * _qty;

  void _addToCart() {
    CartController.instance.add(widget.item, _size, _qty);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${widget.item.name} (${_size.label}) x$_qty added to cart')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 300,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.primary, AppColors.secondary],
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ),
          Positioned(
            top: 80,
            left: 0,
            right: 0,
            child: Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.6, end: 1),
                duration: const Duration(milliseconds: 700),
                curve: Curves.elasticOut,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Hero(
                  tag: 'emoji_${item.id}',
                  child: Material(
                    type: MaterialType.transparency,
                    child: Text(item.emoji, style: const TextStyle(fontSize: 130)),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 250,
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FadeSlide(
                            delay: const Duration(milliseconds: 150),
                            child: Text(
                              item.name,
                              style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 8),
                          FadeSlide(
                            delay: const Duration(milliseconds: 250),
                            child: Text(
                              item.description,
                              style: TextStyle(fontSize: 15, color: Colors.grey.shade600),
                            ),
                          ),
                          const SizedBox(height: 24),
                          const FadeSlide(
                            delay: Duration(milliseconds: 350),
                            child: Text(
                              'Choose size',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 12),
                          FadeSlide(
                            delay: const Duration(milliseconds: 450),
                            child: Row(
                              children: List.generate(item.sizes.length, (i) {
                                final s = item.sizes[i];
                                final selected = i == _selected;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () => setState(() => _selected = i),
                                    child: AnimatedContainer(
                                      duration: const Duration(milliseconds: 250),
                                      curve: Curves.easeOut,
                                      margin: const EdgeInsets.symmetric(horizontal: 4),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      decoration: BoxDecoration(
                                        color: selected ? _primary : Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: selected
                                            ? [
                                                BoxShadow(
                                                  color: _primary.withOpacity(0.35),
                                                  blurRadius: 12,
                                                  offset: const Offset(0, 6),
                                                ),
                                              ]
                                            : [],
                                      ),
                                      child: AnimatedScale(
                                        scale: selected ? 1.05 : 1,
                                        duration: const Duration(milliseconds: 250),
                                        child: Column(
                                          children: [
                                            Text(
                                              s.label,
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: selected ? Colors.white : Colors.black87,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              s.detail,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: selected ? Colors.white70 : Colors.grey.shade600,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              egp(s.price),
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: selected ? Colors.white : _primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                      child: Row(
                        children: [
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.remove),
                                  onPressed: _qty > 1 ? () => setState(() => _qty--) : null,
                                ),
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (child, anim) =>
                                      ScaleTransition(scale: anim, child: child),
                                  child: Text(
                                    '$_qty',
                                    key: ValueKey(_qty),
                                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.add),
                                  onPressed: () => setState(() => _qty++),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: SizedBox(
                              height: 52,
                              child: ElevatedButton(
                                onPressed: _addToCart,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  child: Text(
                                    'Add to cart  •  ${egp(_total)}',
                                    key: ValueKey(_total),
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
