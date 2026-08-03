enum CosmeticSlot { fur, hat, accessory }

class CosmeticItem {
  const CosmeticItem({
    required this.id,
    required this.name,
    required this.slot,
    required this.price,
    required this.description,
    this.colorValue,
  });

  final String id;
  final String name;
  final CosmeticSlot slot;
  final int price;
  final String description;
  final int? colorValue;
}

class CosmeticsCatalog {
  static const items = <CosmeticItem>[
    CosmeticItem(
      id: 'fur_cream',
      name: 'Meadow Cream',
      slot: CosmeticSlot.fur,
      price: 0,
      description: 'Soft starter fur.',
      colorValue: 0xFFF2EDE6,
    ),
    CosmeticItem(
      id: 'fur_cocoa',
      name: 'Cocoa Coat',
      slot: CosmeticSlot.fur,
      price: 18,
      description: 'Warm chocolate tones.',
      colorValue: 0xFF8B6B4A,
    ),
    CosmeticItem(
      id: 'fur_snow',
      name: 'Snowdrift',
      slot: CosmeticSlot.fur,
      price: 22,
      description: 'Bright white fluff.',
      colorValue: 0xFFF8FAFC,
    ),
    CosmeticItem(
      id: 'fur_moss',
      name: 'Moss Hopper',
      slot: CosmeticSlot.fur,
      price: 26,
      description: 'Forest-ready greenish fur.',
      colorValue: 0xFF9BB89A,
    ),
    CosmeticItem(
      id: 'fur_carrot',
      name: 'Carrot Glow',
      slot: CosmeticSlot.fur,
      price: 40,
      description: 'A rare orange shimmer.',
      colorValue: 0xFFE7A06A,
    ),
    CosmeticItem(
      id: 'hat_none',
      name: 'No Hat',
      slot: CosmeticSlot.hat,
      price: 0,
      description: 'Ears in the breeze.',
    ),
    CosmeticItem(
      id: 'hat_leaf',
      name: 'Leaf Cap',
      slot: CosmeticSlot.hat,
      price: 12,
      description: 'A little meadow beret.',
    ),
    CosmeticItem(
      id: 'hat_crown',
      name: 'Burrow Crown',
      slot: CosmeticSlot.hat,
      price: 55,
      description: 'For legend hoppers only-ish.',
    ),
    CosmeticItem(
      id: 'hat_scout',
      name: 'Scout Bandana',
      slot: CosmeticSlot.hat,
      price: 20,
      description: 'Ready for adventure trails.',
    ),
    CosmeticItem(
      id: 'accessory_none',
      name: 'No Accessory',
      slot: CosmeticSlot.accessory,
      price: 0,
      description: 'Clean look.',
    ),
    CosmeticItem(
      id: 'accessory_scarf',
      name: 'Cozy Scarf',
      slot: CosmeticSlot.accessory,
      price: 16,
      description: 'Keeps charm warm.',
    ),
    CosmeticItem(
      id: 'accessory_amulet',
      name: 'Luck Amulet',
      slot: CosmeticSlot.accessory,
      price: 35,
      description: 'A glint of fortune.',
    ),
    CosmeticItem(
      id: 'accessory_goggles',
      name: 'Trail Goggles',
      slot: CosmeticSlot.accessory,
      price: 28,
      description: 'Built for speedy dashes.',
    ),
  ];

  static CosmeticItem? byId(String id) {
    for (final item in items) {
      if (item.id == id) return item;
    }
    return null;
  }

  static List<CosmeticItem> forSlot(CosmeticSlot slot) =>
      items.where((i) => i.slot == slot).toList();
}
