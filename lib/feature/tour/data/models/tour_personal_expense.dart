import 'package:fclub/feature/tour/data/models/tour_expense.dart';

/// A private purchase made during a tour. It never participates in settlement.
class TourPersonalExpense {
  const TourPersonalExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.createdAt,
    this.note,
  });

  final String id;
  final String title;
  final double amount;
  final TourExpenseCategory category;
  final DateTime createdAt;
  final String? note;
}
