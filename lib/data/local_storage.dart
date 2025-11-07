import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense_model.dart';

class LocalStorage {
  Future<void> saveExpenses(List<Expense> expenses) async {
    final prefs = await SharedPreferences.getInstance();
    final data = expenses.map((e) => e.toJson()).toList();
    await prefs.setString('expenses', jsonEncode(data));
  }

  Future<List<Expense>> loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('expenses');
    if (data == null) return [];

    try {
      final decoded = jsonDecode(data) as List;
      return decoded.map((e) => Expense.fromJson(e)).toList();
    } catch (_) {
      await prefs.remove('expenses');
      return [];
    }
  }
}
