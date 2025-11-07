import 'package:flutter/material.dart';
import '../models/expense_model.dart';

class AddExpenseScreen extends StatefulWidget {
  final Function(Expense) onAddExpense;

  const AddExpenseScreen({super.key, required this.onAddExpense});

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  String _category = "Alimentation";

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final amountText = _amountController.text.replaceAll(',', '.');
      final expense = Expense(
        title: _titleController.text.trim(),
        amount: double.tryParse(amountText) ?? 0.0,
        date: DateTime.now(),
        category: _category,
      );
      widget.onAddExpense(expense);
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ajouter une dépense")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(labelText: "Titre"),
                validator: (v) =>
                    v == null || v.isEmpty ? "Entrez un titre" : null,
              ),
              TextFormField(
                controller: _amountController,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: "Montant"),
                validator: (v) {
                  final cleaned = v!.replaceAll(',', '.');
                  if (double.tryParse(cleaned) == null) {
                    return "Entrez un nombre valide";
                  }
                  return null;
                },
              ),
              DropdownButtonFormField<String>(
                value: _category,
                items: const [
                  DropdownMenuItem(
                    value: "Alimentation",
                    child: Text("Alimentation"),
                  ),
                  DropdownMenuItem(
                    value: "Transport",
                    child: Text("Transport"),
                  ),
                  DropdownMenuItem(
                    value: "Loisirs",
                    child: Text("Loisirs"),
                  ),
                  DropdownMenuItem(
                    value: "Autre",
                    child: Text("Autre"),
                  ),
                ],
                onChanged: (value) => setState(() => _category = value!),
                decoration: const InputDecoration(labelText: "Catégorie"),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _submitForm,
                icon: const Icon(Icons.add),
                label: const Text("Ajouter"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
