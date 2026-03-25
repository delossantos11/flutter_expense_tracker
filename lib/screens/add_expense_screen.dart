import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/expense.dart';
import '../providers/expense_provider.dart';

class AddExpenseScreen extends StatefulWidget {
  final Expense? existing;
  const AddExpenseScreen({super.key, this.existing});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey    = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _amountCtrl;
  late ExpenseCategory _category;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _titleCtrl  = TextEditingController(text: widget.existing?.title ?? '');
    _amountCtrl = TextEditingController(
      text: widget.existing != null
          ? widget.existing!.amount.toStringAsFixed(2)
          : '',
    );
    _category = widget.existing?.category ?? ExpenseCategory.other;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final provider = context.read<ExpenseProvider>();
    final amount   = double.parse(_amountCtrl.text);

    if (_isEditing) {
      provider.editExpense(widget.existing!.copyWith(
        title:    _titleCtrl.text.trim(),
        amount:   amount,
        category: _category,
      ));
    } else {
      provider.addExpense(Expense(
        title:    _titleCtrl.text.trim(),
        amount:   amount,
        category: _category,
        date:     DateTime.now(),
      ));
    }
    Navigator.of(context).pop();
  }

  // ── shared border helper ────────────────────────────────────────────────────
  OutlineInputBorder _border({
    Color color = const Color(0xFFD0E4FF),
    double width = 1,
  }) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF), // matches HomeScreen bg
      body: SafeArea(
        child: Column(
          children: [

            // ── Blue header — matches HomeScreen gradient ─────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0070E0), Color(0xFF00A3FF)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.only(
                  bottomLeft:  Radius.circular(28),
                  bottomRight: Radius.circular(28),
                ),
              ),
              child: Row(
                children: [
                  // Back button
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.arrow_back_ios_new,
                          color: Colors.white, size: 16),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isEditing ? 'Edit Expense' : 'New Expense',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Fill in the details below',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // ── Form ──────────────────────────────────────────────────────
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      // ── Title ─────────────────────────────────────────────
                      _label('Expense Title'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _titleCtrl,
                        decoration: InputDecoration(
                          hintText: 'e.g. Coffee, Groceries, Rent…',
                          hintStyle: const TextStyle(
                              color: Colors.black26, fontSize: 14),
                          prefixIcon: const Icon(
                              Icons.receipt_long_outlined,
                              color: Color(0xFF0070E0),
                              size: 20),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border:        _border(color: const Color(0xFF0070E0)),
                          enabledBorder: _border(color: const Color(0xFFD0E4FF)),
                          focusedBorder: _border(
                              color: const Color(0xFF0070E0), width: 2),
                          errorBorder:   _border(color: Colors.redAccent),
                          focusedErrorBorder:
                              _border(color: Colors.redAccent, width: 2),
                        ),
                        textCapitalization: TextCapitalization.sentences,
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter a title'
                            : null,
                      ),

                      const SizedBox(height: 20),

                      // ── Amount ────────────────────────────────────────────
                      _label('Amount'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _amountCtrl,
                        decoration: InputDecoration(
                          hintText: '0.00',
                          hintStyle: const TextStyle(
                              color: Colors.black38, fontSize: 14),
                          prefix: const Text(
                            '₱ ',
                            style: TextStyle(
                              color: Color(0xFF0070E0),
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border:        _border(),
                          enabledBorder: _border(),
                          focusedBorder: _border(
                              color: const Color(0xFF0070E0), width: 1.5),
                          errorBorder:   _border(color: Colors.redAccent),
                          focusedErrorBorder:
                              _border(color: Colors.redAccent, width: 1.5),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                            decimal: true),
                        inputFormatters: [
                          FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                          _DecimalTextFormatter(),
                        ],
                        validator: (v) {
                          if (v == null || v.isEmpty) {
                            return 'Please enter an amount';
                          }
                          final n = double.tryParse(v);
                          if (n == null || n <= 0) {
                            return 'Enter a valid amount greater than 0';
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 20),

                      // ── Category ──────────────────────────────────────────
                      _label('Category'),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<ExpenseCategory>(
                        value: _category,
                        dropdownColor: Colors.white,
                        icon: const Icon(Icons.keyboard_arrow_down,
                            color: Color(0xFF0070E0)),
                        onChanged: (v) {
                          if (v != null) setState(() => _category = v);
                        },
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 14),
                          border:        _border(),
                          enabledBorder: _border(),
                          focusedBorder: _border(
                              color: const Color(0xFF0070E0), width: 1.5),
                        ),
                        items: ExpenseCategory.values.map((cat) {
                          return DropdownMenuItem(
                            value: cat,
                            child: Text(
                              '${cat.emoji}  ${cat.label}',
                              style: const TextStyle(
                                  fontSize: 14, color: Color(0xFF1A1A2E)),
                            ),
                          );
                        }).toList(),
                      ),

                      const SizedBox(height: 36),

                      // ── Save button ───────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton.icon(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0070E0),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 0,
                          ),
                          icon: const Icon(Icons.save_outlined, size: 18),
                          label: const Text(
                            'Save Expense',
                            style: TextStyle(
                                fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ── Cancel button ─────────────────────────────────────
                      SizedBox(
                        width: double.infinity,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              color: Colors.black38,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Text(
        text,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A2E),
        ),
      );
}

// ── Decimal formatter ─────────────────────────────────────────────────────────
class _DecimalTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.indexOf('.') != text.lastIndexOf('.')) return oldValue;
    final dotIndex = text.indexOf('.');
    if (dotIndex != -1 && text.length - dotIndex - 1 > 2) return oldValue;
    return newValue;
  }
}