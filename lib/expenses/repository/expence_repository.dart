import 'package:expense_tracker/expenses/model/expense.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ExpenseRepository {
  final SupabaseClient client;
  ExpenseRepository(this.client);

  Stream<List<Expense>> watchExpenses() {
    return client
        .from('expenses')
        .stream(primaryKey: ['id'])
        .order('expense_date', ascending: false)
        .map((data) =>
            data.map((e) => Expense.fromJson(e)).toList());
  }

  Future<void> addExpense(Map<String, dynamic> data) async {
    await client.from('expenses').insert(data);
  }

  Future<void> deleteExpense(String id) async {
    await client.from('expenses').delete().eq('id', id);
  }
}
