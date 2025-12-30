import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class TransactionModel {
  final String id;
  final String title;
  final double amount;
  final String type; 
  final DateTime date;
  final String category;

  TransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.date,
    required this.category,
  });


  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'].toString(),
      title: map['title'] as String? ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0.0,
      type: map['type'] as String? ?? 'expense',
      date: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString())
          : DateTime.now(),
      category: map['category'] as String? ?? 'Others',
    );
  }
}


final transactionsProvider =
    StreamProvider.autoDispose<List<TransactionModel>>((ref) {
  final supabase = Supabase.instance.client;
  final user = supabase.auth.currentUser;

  if (user == null) {
    return const Stream.empty();
  }

  return supabase
      .from('transactions')
      .stream(primaryKey: ['id'])
      .eq('user_id', user.id)
      .order('created_at', ascending: false)
      .limit(200) // ✅ LIMIT DATA
      .map((rows) {
        return rows
            .map((e) => TransactionModel.fromMap(e))
            .toList();
      });
});

