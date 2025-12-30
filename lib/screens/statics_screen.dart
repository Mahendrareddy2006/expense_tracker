import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../providers/transaction_provider.dart';

class StaticScreen extends ConsumerStatefulWidget {
  const StaticScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<StaticScreen> createState() => _StaticScreenState();
}

class _StaticScreenState extends ConsumerState<StaticScreen> {
  final supabase = Supabase.instance.client;
  int _selectedPeriod = 0; // Day, Week, Month, Year
  String _selectedType = 'Expense';

  final List<String> periods = ['Day', 'Week', 'Month', 'Year'];

  /// ✅ REFLECTS ON SUPABASE: Deletes data and refreshes UI
  Future<void> deleteTransaction(String id) async {
    try {
      await supabase.from('transactions').delete().eq('id', id);
      // Refresh the Riverpod provider to sync UI with Supabase
      ref.invalidate(transactionsProvider);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Transaction deleted')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Delete failed: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Statistics',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.ios_share, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: transactionsAsync.when(
        data: (transactions) {
          final filtered = transactions.where(
            (t) => _selectedType == 'Expense'
                ? t.type.toLowerCase() == 'expense'
                : t.type.toLowerCase() == 'income',
          );

          final total = filtered.fold(0.0, (s, t) => s + t.amount);
          final spots = _generateChartData(filtered.toList());

          /// ✅ FIX: Prevents "horizontalInterval couldn't be zero" crash
          final double maxVal = spots.isEmpty
              ? 0
              : spots.map((e) => e.y).reduce((a, b) => a > b ? a : b);
          final double maxY = maxVal == 0 ? 100.0 : maxVal * 1.3;

          final topSpendingList = filtered.toList()
            ..sort((a, b) => b.amount.compareTo(a.amount));

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// PERIOD SELECTOR
                Row(
                  children: List.generate(periods.length, (i) {
                    final selected = _selectedPeriod == i;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedPeriod = i),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: selected
                                ? const Color(0xFF2F7F78)
                                : Colors.grey.shade100,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            periods[i],
                            style: TextStyle(
                              color: selected ? Colors.white : Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 20),

                /// TYPE DROPDOWN
                Align(
                  alignment: Alignment.centerRight,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButton<String>(
                      value: _selectedType,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(
                          value: 'Expense',
                          child: Text('Expense'),
                        ),
                        DropdownMenuItem(
                          value: 'Income',
                          child: Text('Income'),
                        ),
                      ],
                      onChanged: (v) => setState(() => _selectedType = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                
                Center(
                  child: Text(
                    '₹${total.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2F7F78),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                
                SizedBox(
                  height: 220,
                  child: LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: maxY / 5, 
                      ),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        leftTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            getTitlesWidget: (value, meta) {
                              final labels = _getChartLabels();
                              if (value.toInt() < labels.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    labels[value.toInt()],
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      minX: 0,
                      maxX: spots.isEmpty ? 6 : (spots.length - 1).toDouble(),
                      minY: 0,
                      maxY: maxY,
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: const Color(0xFF2F7F78),
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                          belowBarData: BarAreaData(
                            show: true,
                            color: const Color(0xFF2F7F78).withOpacity(0.15),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),

               
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Top Spending',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text('See all', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                const SizedBox(height: 12),

               
                if (topSpendingList.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 20),
                      child: Text("No transactions found"),
                    ),
                  )
                else
                  ...topSpendingList.take(5).map((transaction) {
                    return Dismissible(
                      key: Key(transaction.id.toString()),
                      background: Container(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.only(left: 20),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade300,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.edit, color: Colors.white),
                      ),
                      secondaryBackground: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        decoration: BoxDecoration(
                          color: Colors.red.shade400,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        if (direction == DismissDirection.startToEnd) {
                          
                          context.push('/', extra: transaction);
                          return false;
                        }
                        return true; 
                      },
                      onDismissed: (direction) {
                        if (direction == DismissDirection.endToStart) {
                          deleteTransaction(transaction.id.toString());
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              height: 48,
                              width: 48,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                _getCategoryIcon(transaction.category),
                                color: const Color(0xFF2F7F78),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    transaction.category,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    DateFormat.yMMMd().format(transaction.date),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '${_selectedType == "Expense" ? "-" : "+"} ₹${transaction.amount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: _selectedType == "Expense"
                                    ? Colors.redAccent
                                    : Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
              ],
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text(e.toString())),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'starbucks':
        return Icons.coffee;
      case 'youtube':
        return Icons.play_circle_fill;
      case 'transfer':
        return Icons.swap_horiz;
      default:
        return Icons.shopping_bag;
    }
  }

  List<FlSpot> _generateChartData(List<dynamic> transactions) {
    final now = DateTime.now();
    final Map<int, double> data = {};
    switch (_selectedPeriod) {
      case 0:
        for (int i = 6; i >= 0; i--) {
          final day = now.subtract(Duration(days: i));
          data[6 - i] = transactions
              .where(
                (t) =>
                    t.date.year == day.year &&
                    t.date.month == day.month &&
                    t.date.day == day.day,
              )
              .fold(0.0, (s, t) => s + t.amount);
        }
        break;
      case 1:
        for (int i = 6; i >= 0; i--) {
          final start = now.subtract(Duration(days: now.weekday - 1 + i * 7));
          final end = start.add(const Duration(days: 6));
          data[6 - i] = transactions
              .where(
                (t) =>
                    t.date.isAfter(start.subtract(const Duration(days: 1))) &&
                    t.date.isBefore(end.add(const Duration(days: 1))),
              )
              .fold(0.0, (s, t) => s + t.amount);
        }
        break;
      case 2:
        for (int i = 6; i >= 0; i--) {
          final m = DateTime(now.year, now.month - i, 1);
          data[6 - i] = transactions
              .where((t) => t.date.year == m.year && t.date.month == m.month)
              .fold(0.0, (s, t) => s + t.amount);
        }
        break;
      case 3:
        for (int i = 6; i >= 0; i--) {
          final y = now.year - i;
          data[6 - i] = transactions
              .where((t) => t.date.year == y)
              .fold(0.0, (s, t) => s + t.amount);
        }
        break;
    }
    return data.entries.map((e) => FlSpot(e.key.toDouble(), e.value)).toList();
  }

  List<String> _getChartLabels() {
    final now = DateTime.now();
    switch (_selectedPeriod) {
      case 0:
        return List.generate(
          7,
          (i) => DateFormat('EEE').format(now.subtract(Duration(days: 6 - i))),
        );
      case 1:
        return List.generate(7, (i) => 'W${i + 1}');
      case 2:
        return List.generate(
          7,
          (i) => DateFormat(
            'MMM',
          ).format(DateTime(now.year, now.month - (6 - i), 1)),
        );
      case 3:
        return List.generate(7, (i) => (now.year - (6 - i)).toString());
      default:
        return [];
    }
  }
}
