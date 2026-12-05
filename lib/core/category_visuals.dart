import 'package:material_ui/material_ui.dart';

/// Curated icon set available to categories. Storing icon keys (not codepoints)
/// keeps lookups stable across Flutter icon updates.
const Map<String, IconData> categoryIcons = {
  'restaurant': Icons.restaurant_rounded,
  'groceries': Icons.shopping_basket_rounded,
  'transport': Icons.directions_bus_filled_rounded,
  'car': Icons.directions_car_filled_rounded,
  'home': Icons.home_rounded,
  'bills': Icons.bolt_rounded,
  'health': Icons.medical_services_rounded,
  'shopping': Icons.shopping_bag_rounded,
  'entertainment': Icons.movie_rounded,
  'education': Icons.school_rounded,
  'travel': Icons.flight_rounded,
  'family': Icons.family_restroom_rounded,
  'cafe': Icons.local_cafe_rounded,
  'fitness': Icons.fitness_center_rounded,
  'pets': Icons.pets_rounded,
  'phone': Icons.smartphone_rounded,
  'subscriptions': Icons.subscriptions_rounded,
  'salary': Icons.payments_rounded,
  'freelance': Icons.work_rounded,
  'gift': Icons.card_giftcard_rounded,
  'investment': Icons.trending_up_rounded,
  'savings': Icons.savings_rounded,
  'other': Icons.more_horiz_rounded,
};

IconData categoryIcon(String key) => categoryIcons[key] ?? Icons.category_rounded;

/// Vivid, modern palette shared by category pickers and charts.
const List<Color> categoryColorChoices = [
  Color(0xFF2E6BE6),
  Color(0xFF1E9E6A),
  Color(0xFFE08A2E),
  Color(0xFFD9526E),
  Color(0xFF8B5CF6),
  Color(0xFF0EA5A5),
  Color(0xFF64748B),
  Color(0xFFC2410C),
  Color(0xFF3F6212),
  Color(0xFF52525B),
];

/// Seed categories created on first launch.
const List<({String name, String icon, int color})> defaultExpenseCategories = [
  (name: 'Food & Drinks', icon: 'restaurant', color: 0xFFD9526E),
  (name: 'Groceries', icon: 'groceries', color: 0xFF1E9E6A),
  (name: 'Transport', icon: 'transport', color: 0xFF2E6BE6),
  (name: 'Housing', icon: 'home', color: 0xFFE08A2E),
  (name: 'Bills', icon: 'bills', color: 0xFF64748B),
  (name: 'Health', icon: 'health', color: 0xFF0EA5A5),
  (name: 'Shopping', icon: 'shopping', color: 0xFF8B5CF6),
  (name: 'Entertainment', icon: 'entertainment', color: 0xFFC2410C),
  (name: 'Education', icon: 'education', color: 0xFF3F6212),
  (name: 'Travel', icon: 'travel', color: 0xFF0F766E),
  (name: 'Family', icon: 'family', color: 0xFF7C3AED),
  (name: 'Other', icon: 'other', color: 0xFF52525B),
];

const List<({String name, String icon, int color})> defaultIncomeCategories = [
  (name: 'Salary', icon: 'salary', color: 0xFF1E9E6A),
  (name: 'Freelance', icon: 'freelance', color: 0xFF2E6BE6),
  (name: 'Investments', icon: 'investment', color: 0xFF0EA5A5),
  (name: 'Gifts', icon: 'gift', color: 0xFFD9526E),
  (name: 'Other income', icon: 'other', color: 0xFF52525B),
];
