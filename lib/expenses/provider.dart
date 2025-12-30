import 'package:expense_tracker/expenses/model/expense.dart';
import 'package:expense_tracker/expenses/repository/expence_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';



final expenseRepositoryProvider = Provider<ExpenseRepository>((ref) {
  return ExpenseRepository(Supabase.instance.client);
});

final expenseProvider = StreamProvider<List<Expense>>((ref) {
  return ref.read(expenseRepositoryProvider).watchExpenses();
});
