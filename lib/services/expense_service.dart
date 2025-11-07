import 'package:flutter/foundation.dart';
import '../models/expense_model.dart';

class ExpenseService extends ChangeNotifier {
  final List<Expense> _expenses = [];

  List<Expense> get expenses => List.unmodifiable(_expenses);

  void setExpenses(List<Expense> expenses) {
    _expenses
      ..clear()
      ..addAll(expenses);
    notifyListeners();
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
    notifyListeners();
  }

  void removeExpense(Expense expense) {
    _expenses.remove(expense);
    notifyListeners();
  }

  void clearAllExpenses() {
    _expenses.clear();
    notifyListeners();
  }

  double totalExpenses() =>
      _expenses.fold<double>(0, (sum, e) => sum + e.amount);
}
