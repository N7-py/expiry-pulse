import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../models/expiry_item.dart';

class AddItemScreen extends StatefulWidget {
  final String? prefillName;
  final DateTime? prefillDate;
  final double? prefillPrice;

  const AddItemScreen({
    super.key,
    this.prefillName,
    this.prefillDate,
    this.prefillPrice,
  });

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  DateTime? _selectedDate;
  ItemCategory _category = ItemCategory.food;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.prefillName ?? '');
    _priceController = TextEditingController(
      text: widget.prefillPrice?.toStringAsFixed(2) ?? '',
    );
    _selectedDate = widget.prefillDate;

    // Auto-detect category from name if from OCR
    if (widget.prefillName != null) {
      _category = _guessCategory(widget.prefillName!);
    }
  }

  ItemCategory _guessCategory(String name) {
    final lower = name.toLowerCase();
    if (RegExp(r'netflix|spotify|apple|amazon|hulu|disney|subscription|premium').hasMatch(lower)) {
      return ItemCategory.subscription;
    }
    if (RegExp(r'passport|license|visa|insurance|permit|id\b|card').hasMatch(lower)) {
      return ItemCategory.document;
    }
    return ItemCategory.food;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 30)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 10)),
      builder: (ctx, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6C63FF),
            surface: Color(0xFF1E1E2E),
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an expiry date.')),
      );
      return;
    }

    final item = ExpiryItem(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      expiryDate: _selectedDate!,
      category: _category,
      price: _priceController.text.isNotEmpty
          ? double.tryParse(_priceController.text)
          : null,
      createdAt: DateTime.now(),
    );

    Navigator.pop(context, item);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F14),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F14),
        elevation: 0,
        title: const Text('Add Item', style: TextStyle(color: Colors.white)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          TextButton(
            onPressed: _submit,
            child: const Text(
              'Save',
              style: TextStyle(
                color: Color(0xFF6C63FF),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // OCR detected badge
              if (widget.prefillDate != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF6C63FF).withOpacity(0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.auto_fix_high, color: Color(0xFF6C63FF), size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Date extracted automatically — review below',
                        style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                      ),
                    ],
                  ),
                ),

              _label('Item Name'),
              const SizedBox(height: 8),
              _textField(
                controller: _nameController,
                hint: 'e.g. Netflix, Milk, Passport',
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Name is required' : null,
              ),

              const SizedBox(height: 20),
              _label('Category'),
              const SizedBox(height: 8),
              _categoryPicker(),

              const SizedBox(height: 20),
              _label('Expiry Date'),
              const SizedBox(height: 8),
              _datePicker(),

              if (_category == ItemCategory.subscription) ...[
                const SizedBox(height: 20),
                _label('Monthly Price (optional)'),
                const SizedBox(height: 8),
                _textField(
                  controller: _priceController,
                  hint: '9.99',
                  keyboardType: TextInputType.number,
                  prefix: const Text('\$ ', style: TextStyle(color: Colors.grey)),
                ),
              ],

              const SizedBox(height: 12),
              if (_selectedDate != null) _buildAlertPreview(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String text) {
    return Text(
      text,
      style: TextStyle(
        color: Colors.grey.shade400,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _textField({
    required TextEditingController controller,
    String? hint,
    TextInputType? keyboardType,
    Widget? prefix,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey.shade600),
        prefixIcon: prefix != null
            ? Padding(
                padding: const EdgeInsets.only(left: 16, top: 14),
                child: prefix,
              )
            : null,
        filled: true,
        fillColor: const Color(0xFF1E1E2E),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6C63FF)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400),
        ),
      ),
    );
  }

  Widget _categoryPicker() {
    return Row(
      children: ItemCategory.values.map((cat) {
        final selected = _category == cat;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _category = cat),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected ? const Color(0xFF6C63FF) : const Color(0xFF1E1E2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected ? const Color(0xFF6C63FF) : Colors.grey.shade800,
                ),
              ),
              child: Column(
                children: [
                  Text(cat.emoji, style: const TextStyle(fontSize: 22)),
                  const SizedBox(height: 4),
                  Text(
                    cat.label,
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.grey.shade400,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _datePicker() {
    final dateStr = _selectedDate != null
        ? DateFormat('MMMM d, yyyy').format(_selectedDate!)
        : 'Tap to select';

    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1E1E2E),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedDate != null
                ? const Color(0xFF6C63FF).withOpacity(0.5)
                : Colors.grey.shade800,
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.calendar_today, color: Color(0xFF6C63FF), size: 18),
            const SizedBox(width: 12),
            Text(
              dateStr,
              style: TextStyle(
                color: _selectedDate != null ? Colors.white : Colors.grey.shade600,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAlertPreview() {
    final alertDate = _selectedDate!.subtract(
      Duration(days: _category.alertDaysBeforeExpiry),
    );
    final alertStr = DateFormat('MMM d, yyyy').format(alertDate);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A2E),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade800),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_active_outlined,
              color: Color(0xFF6C63FF), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Alert will fire on $alertStr',
              style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }
}
