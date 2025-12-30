import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:go_router/go_router.dart';

class EditExpenseScreen extends StatefulWidget {
  final Map<String, dynamic> transaction;

  const EditExpenseScreen({
    super.key,
    required this.transaction,
  });

  @override
  State<EditExpenseScreen> createState() => _EditExpenseScreenState();
}

class _EditExpenseScreenState extends State<EditExpenseScreen> {
  final supabase = Supabase.instance.client;

  late TextEditingController titleCtrl;
  late TextEditingController amountCtrl;

  late String type;
  late DateTime selectedDate;

  bool _saving = false;

  @override
  void initState() {
    super.initState();

    titleCtrl = TextEditingController(text: widget.transaction['title']);
    amountCtrl =
        TextEditingController(text: widget.transaction['amount'].toString());
    type = widget.transaction['type'];
    selectedDate = DateTime.parse(widget.transaction['created_at']);
  }

  Future<void> _updateTransaction() async {
    setState(() => _saving = true);

    try {
      await supabase.from('transactions').update({
        'title': titleCtrl.text.trim(),
        'amount': double.parse(amountCtrl.text),
        'type': type,
        'created_at': selectedDate.toIso8601String(),
      }).eq('id', widget.transaction['id']);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Transaction updated')),
      );
      context.pop(true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Amount',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            
            DropdownButtonFormField<String>(
              value: type,
              items: const [
                DropdownMenuItem(value: 'income', child: Text('Income')),
                DropdownMenuItem(value: 'expense', child: Text('Expense')),
              ],
              onChanged: (v) => setState(() => type = v!),
              decoration: const InputDecoration(
                labelText: 'Type',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

           
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              title: Text(
                'Date: ${selectedDate.toLocal().toString().split(' ')[0]}',
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now(),
                );
                if (picked != null) {
                  setState(() => selectedDate = picked);
                }
              },
            ),

            const Spacer(),

            
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _saving ? null : _updateTransaction,
                child: _saving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Update'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
