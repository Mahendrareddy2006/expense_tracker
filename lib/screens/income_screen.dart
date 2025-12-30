import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AddIncomeScreen extends StatefulWidget {
  const AddIncomeScreen({super.key});

  @override
  State<AddIncomeScreen> createState() => _AddIncomeScreenState();
}

class _AddIncomeScreenState extends State<AddIncomeScreen> {
  final supabase = Supabase.instance.client;

  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String _category = 'Salary';
  bool _loading = false;

  final List<String> categories = [
    'Salary',
    'Freelance',
    'Business',
    'Investment',
    'Others',
  ];

  
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  
  Future<void> _saveIncome() async {
    if (_nameCtrl.text.trim().isEmpty ||
        _amountCtrl.text.trim().isEmpty) {
      _showError('Please fill all fields');
      return;
    }

    final user = supabase.auth.currentUser;
    if (user == null) {
      _showError('User not logged in');
      return;
    }

    setState(() => _loading = true);

    try {
      await supabase.from('transactions').insert({
        'user_id': user.id,
        'title': _nameCtrl.text.trim(),
        'amount': double.parse(_amountCtrl.text),
        'type': 'income', 
        'category': _category,
        'created_at': _selectedDate.toIso8601String(),
      });

      if (!mounted) return;

     
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Income added successfully'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      
      _nameCtrl.clear();
      _amountCtrl.clear();
      setState(() {
        _category = 'Salary';
        _selectedDate = DateTime.now();
      });
    } catch (e) {
      _showError(e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF3A8F87),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Add Income'),
      ),
      body: SafeArea(
        child: Container(
          margin: const EdgeInsets.only(top: 24),
          padding: const EdgeInsets.all(20),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _label('NAME'),
              _textField(_nameCtrl, 'Income source'),

              const SizedBox(height: 16),

              _label('AMOUNT'),
              _amountField(),

              const SizedBox(height: 16),

              _label('DATE'),
              _dateField(),

              const SizedBox(height: 16),

              _label('CATEGORY'),
              _categoryField(),

              const Spacer(),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _loading ? null : _saveIncome,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF22C55E),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: _loading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Save Income',
                          style: TextStyle(fontSize: 18),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

 

  Widget _label(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _textField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        hintText: hint,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _amountField() {
    return TextField(
      controller: _amountCtrl,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        prefixText: '\$ ',
        suffixText: 'Clear',
        suffixStyle: const TextStyle(color: Colors.green),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _dateField() {
    return InkWell(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(DateFormat('EEE, dd MMM yyyy').format(_selectedDate)),
            const Icon(Icons.calendar_today, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _categoryField() {
    return DropdownButtonFormField<String>(
      value: _category,
      items: categories
          .map(
            (c) => DropdownMenuItem(
              value: c,
              child: Text(c),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => _category = value!),
      decoration: InputDecoration(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
