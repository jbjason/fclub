import 'package:easy_localization/easy_localization.dart';
import 'package:fclub/core/constants/my_color.dart';
import 'package:fclub/feature/tour/data/models/tour_expense.dart';
import 'package:flutter/material.dart';

extension TourExpenseCategoryDisplay on TourExpenseCategory {
  String get label => switch (this) {
    TourExpenseCategory.food => 'tour_category_food',
    TourExpenseCategory.transport => 'tour_category_transport',
    TourExpenseCategory.accommodation => 'tour_category_stay',
    TourExpenseCategory.snacks => 'tour_category_snacks',
    TourExpenseCategory.misc => 'tour_category_misc',
  }.tr();

  IconData get icon => switch (this) {
    TourExpenseCategory.food => Icons.restaurant_rounded,
    TourExpenseCategory.transport => Icons.directions_bus_rounded,
    TourExpenseCategory.accommodation => Icons.hotel_rounded,
    TourExpenseCategory.snacks => Icons.icecream_rounded,
    TourExpenseCategory.misc => Icons.category_rounded,
  };

  Color get color => switch (this) {
    TourExpenseCategory.food => MyColor.primary,
    TourExpenseCategory.transport => MyColor.secondary,
    TourExpenseCategory.accommodation => MyColor.tertiary,
    TourExpenseCategory.snacks => MyColor.warning,
    TourExpenseCategory.misc => MyColor.gray500,
  };
}
