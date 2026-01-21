class Coffee {
  const Coffee({
    required this.id,
    required this.name,
    required this.process,
    required this.region,
    required this.flavorNotes,
    required this.altitude,
    required this.pricePerKg,
    required this.story,
    required this.assetImagePath,
  });

  final String id;
  final String name;
  final String process;
  final String region;
  final List<String> flavorNotes;
  final String altitude;
  final double pricePerKg;
  final String story;
  final String assetImagePath;
}

const List<Coffee> initialCoffeeCatalog = [
  Coffee(
    id: 'yirgacheffe-washed',
    name: 'Yirgacheffe – Washed',
    process: 'Washed',
    region: 'Yirgacheffe',
    flavorNotes: ['floral', 'citrus', 'tea-like'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Clean, bright cup with lifted aromatics typical of washed processing.',
    assetImagePath: 'assets/coffees/yirgacheffe-washed.jpg',
  ),
  Coffee(
    id: 'yirgacheffe-natural',
    name: 'Yirgacheffe – Natural',
    process: 'Natural',
    region: 'Yirgacheffe',
    flavorNotes: ['berry', 'stone fruit', 'sweet'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Fruit-forward profile from whole-cherry drying and careful raised-bed handling.',
    assetImagePath: 'assets/coffees/yirgacheffe-natural.jpg',
  ),
  Coffee(
    id: 'sidamo-washed',
    name: 'Sidamo – Washed',
    process: 'Washed',
    region: 'Sidamo',
    flavorNotes: ['citrus', 'honey', 'black tea'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Structured and crisp, highlighting clarity and sweetness from washed processing.',
    assetImagePath: 'assets/coffees/sidamo-washed.jpg',
  ),
  Coffee(
    id: 'guji-natural',
    name: 'Guji – Natural',
    process: 'Natural',
    region: 'Guji',
    flavorNotes: ['ripe fruit', 'cocoa', 'floral'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'A classic natural profile with a rounded body and sweet finish.',
    assetImagePath: 'assets/coffees/guji-natural.jpg',
  ),
  Coffee(
    id: 'harrar-natural',
    name: 'Harrar – Natural',
    process: 'Natural',
    region: 'Harrar',
    flavorNotes: ['dried fruit', 'spice', 'chocolate'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Bold and aromatic, leaning into traditional Harrar natural character.',
    assetImagePath: 'assets/coffees/harrar-natural.jpg',
  ),
  Coffee(
    id: 'limu-washed',
    name: 'Limu – Washed',
    process: 'Washed',
    region: 'Limu',
    flavorNotes: ['sweet citrus', 'caramel', 'tea-like'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Balanced washed coffee with a clean finish and gentle sweetness.',
    assetImagePath: 'assets/coffees/limu-washed.jpg',
  ),
  Coffee(
    id: 'bench-maji-natural',
    name: 'Bench Maji – Natural',
    process: 'Natural',
    region: 'Bench Maji',
    flavorNotes: ['tropical fruit', 'jammy', 'cacao'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Sweet natural lot with ripe fruit character and a smooth body.',
    assetImagePath: 'assets/coffees/bench-maji-natural.jpg',
  ),
  Coffee(
    id: 'kaffa-forest-coffee',
    name: 'Kaffa – Forest Coffee',
    process: 'Forest Coffee',
    region: 'Kaffa',
    flavorNotes: ['herbal', 'floral', 'cocoa'],
    altitude: '—',
    pricePerKg: 1500,
    story: 'Wild and semi-wild coffees traditionally collected from forest systems in Kaffa.',
    assetImagePath: 'assets/coffees/kaffa-forest-coffee.jpg',
  ),
];
