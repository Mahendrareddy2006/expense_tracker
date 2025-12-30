import 'package:json_annotation/json_annotation.dart';
part 'expense.g.dart';

@JsonSerializable()
class Expense {
  final String id;
  final String userId;
  final String title;
  final double amount;
  final String category;
  final DateTime expenseDate;
  final DateTime createdAt;

  Expense({
    required this.id,
    required this.userId,
    required this.title,
    required this.amount,
    required this.category,
    required this.expenseDate,
    required this.createdAt,
  });

  factory Expense.fromJson(Map<String, dynamic> json) =>
      _$ExpenseFromJson(json);

  Map<String, dynamic> toJson() => _$ExpenseToJson(this);
}
