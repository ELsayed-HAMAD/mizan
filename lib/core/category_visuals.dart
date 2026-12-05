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

/// Muted, corporate palette shared by category pickers and charts.
const List<Color> categoryColorChoices = [
  Color(0xFF1D4B3B),
  Color(0xFF2F5D8A),
  Color(0xFF8A5A2F),
  Color(0xFF7A3E5C),
  Color(0xFF3E6B6B),
  Color(0xFF5B5A8A),
  Color(0xFF8A3E3E),
  Color(0xFF4B5D3E),
  Color(0xFF8A7A3E),
  Color(0xFF5E5E5E),
];

/// Seed categories created on first launch.
const List<({String name, String icon, int color})> defaultExpenseCategories = [
  (name: 'Food & Drinks', icon: 'restaurant', color: 0xFF8A3E3E),
  (name: 'Groceries', icon: 'groceries', color: 0xFF4B5D3E),
  (name: 'Transport', icon: 'transport', color: 0xFF2F5D8A),
  (name: 'Housing', icon: 'home', color: 0xFF8A5A2F),
  (name: 'Bills', icon: 'bills', color: 0xFF8A7A3E),
  (name: 'Health', icon: 'health', color: 0xFF3E6B6B),
  (name: 'Shopping', icon: 'shopping', color: 0xFF7A3E5C),
  (name: 'Entertainment', icon: 'entertainment', color: 0xFF5B5A8A),
  (name: 'Education', icon: 'education', color: 0xFF1D4B3B),
  (name: 'Travel', icon: 'travel', color: 0xFF2F5D8A),
  (name: 'Family', icon: 'family', color: 0xFF5E5E5E),
  (name: 'Other', icon: 'other', color: 0xFF5E5E5E),
];

const List<({String name, String icon, int color})> defaultIncomeCategories = [
  (name: 'Salary', icon: 'salary', color: 0xFF1D4B3B),
  (name: 'Freelance', icon: 'freelance', color: 0xFF2F5D8A),
  (name: 'Investments', icon: 'investment', color: 0xFF4B5D3E),
  (name: 'Gifts', icon: 'gift', color: 0xFF7A3E5C),
  (name: 'Other income', icon: 'other', color: 0xFF5E5E5E),
];
