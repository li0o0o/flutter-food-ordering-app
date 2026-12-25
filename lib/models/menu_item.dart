class SizeOption {
  final String label;
  final String detail;
  final double price;
  const SizeOption(this.label, this.detail, this.price);
}

class MenuItem {
  final String id;
  final String name;
  final String description;
  final String category;
  final String emoji;
  final List<SizeOption> sizes;

  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.emoji,
    required this.sizes,
  });

  double get minPrice =>
      sizes.map((s) => s.price).reduce((a, b) => a < b ? a : b);
}

/// The restaurant menu. Edit names / prices here and hot reload.
class MenuData {
  static const categories = ['All', 'Burgers', 'Pizza', 'Fries', 'Drinks'];

  static const items = <MenuItem>[
    // ---- Burgers ----
    MenuItem(
      id: 'b1',
      name: 'Classic Burger',
      description: 'Juicy beef patty, lettuce, tomato, pickles and our special sauce.',
      category: 'Burgers',
      emoji: '🍔',
      sizes: [
        SizeOption('Small', '1 patty', 65),
        SizeOption('Medium', '2 patties', 95),
        SizeOption('Large', '3 patties', 125),
      ],
    ),
    MenuItem(
      id: 'b2',
      name: 'Cheese Burger',
      description: 'Beef patty topped with melted cheddar and caramelized onions.',
      category: 'Burgers',
      emoji: '🍔',
      sizes: [
        SizeOption('Small', '1 patty', 75),
        SizeOption('Medium', '2 patties', 105),
        SizeOption('Large', '3 patties', 135),
      ],
    ),
    MenuItem(
      id: 'b3',
      name: 'Crispy Chicken Burger',
      description: 'Crunchy fried chicken fillet with coleslaw and garlic mayo.',
      category: 'Burgers',
      emoji: '🥪',
      sizes: [
        SizeOption('Small', '1 fillet', 70),
        SizeOption('Medium', '2 fillets', 100),
        SizeOption('Large', '3 fillets', 130),
      ],
    ),
    // ---- Pizza ----
    MenuItem(
      id: 'p1',
      name: 'Margherita Pizza',
      description: 'Tomato sauce, fresh mozzarella and basil on a thin crust.',
      category: 'Pizza',
      emoji: '🍕',
      sizes: [
        SizeOption('Small', '8 inch', 90),
        SizeOption('Medium', '10 inch', 130),
        SizeOption('Large', '12 inch', 170),
      ],
    ),
    MenuItem(
      id: 'p2',
      name: 'Pepperoni Pizza',
      description: 'Loaded with spicy pepperoni slices and extra cheese.',
      category: 'Pizza',
      emoji: '🍕',
      sizes: [
        SizeOption('Small', '8 inch', 100),
        SizeOption('Medium', '10 inch', 145),
        SizeOption('Large', '12 inch', 190),
      ],
    ),
    // ---- Fries ----
    MenuItem(
      id: 'f1',
      name: 'French Fries',
      description: 'Golden, crispy and lightly salted.',
      category: 'Fries',
      emoji: '🍟',
      sizes: [
        SizeOption('Small', '100 g', 25),
        SizeOption('Medium', '150 g', 35),
        SizeOption('Large', '250 g', 45),
      ],
    ),
    MenuItem(
      id: 'f2',
      name: 'Cheese Fries',
      description: 'Crispy fries smothered in hot cheddar sauce.',
      category: 'Fries',
      emoji: '🍟',
      sizes: [
        SizeOption('Small', '100 g', 35),
        SizeOption('Medium', '150 g', 48),
        SizeOption('Large', '250 g', 60),
      ],
    ),
    // ---- Drinks ----
    MenuItem(
      id: 'd1',
      name: 'Pepsi',
      description: 'Ice-cold Pepsi to go with your meal.',
      category: 'Drinks',
      emoji: '🥤',
      sizes: [
        SizeOption('Small', '330 ml', 15),
        SizeOption('Medium', '500 ml', 20),
        SizeOption('Large', '1 L', 30),
      ],
    ),
    MenuItem(
      id: 'd2',
      name: 'Diet Pepsi',
      description: 'Same great taste, zero sugar.',
      category: 'Drinks',
      emoji: '🥤',
      sizes: [
        SizeOption('Small', '330 ml', 15),
        SizeOption('Medium', '500 ml', 20),
        SizeOption('Large', '1 L', 30),
      ],
    ),
    MenuItem(
      id: 'd3',
      name: 'Mineral Water',
      description: 'Fresh still water.',
      category: 'Drinks',
      emoji: '💧',
      sizes: [
        SizeOption('Small', '330 ml', 8),
        SizeOption('Large', '1.5 L', 14),
      ],
    ),
  ];
}
