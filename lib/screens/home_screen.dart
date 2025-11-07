import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../data/local_storage.dart';
import 'add_expense_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final LocalStorage localStorage = LocalStorage();
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadExpenses();
    });
  }

  Future<void> _loadExpenses() async {
    final loaded = await localStorage.loadExpenses();
    final expenseService = context.read<ExpenseService>();
    expenseService.setExpenses(loaded);
    _controller.forward();
  }

  Future<void> _saveExpenses() async {
    final expenseService = context.read<ExpenseService>();
    await localStorage.saveExpenses(expenseService.expenses);
  }

  void _openAddExpenseForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(
          onAddExpense: (expense) async {
            final expenseService = context.read<ExpenseService>();
            expenseService.addExpense(expense);
            await _saveExpenses();
          },
        ),
      ),
    );
  }

  void _deleteExpense(Expense expense) async {
    final expenseService = context.read<ExpenseService>();
    expenseService.removeExpense(expense);
    await _saveExpenses();
  }

  // 🧊 Dialogue de confirmation modernisé
  void _confirmDeleteAll() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.white.withOpacity(0.15),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Supprimer toutes les dépenses",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "Êtes-vous sûr de vouloir supprimer toutes les dépenses ? Cette action est irréversible.",
                    style: TextStyle(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text(
                          "Annuler",
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                      TextButton(
                        onPressed: () async {
                          final expenseService = context.read<ExpenseService>();
                          expenseService.clearAllExpenses();
                          await _saveExpenses();
                          if (mounted) Navigator.pop(context);
                        },
                        child: const Text(
                          "Supprimer",
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Alimentation':
        return Icons.fastfood;
      case 'Transport':
        return Icons.directions_car;
      case 'Loisirs':
        return Icons.movie;
      default:
        return Icons.category;
    }
  }

  Widget _buildExpenseCard(Expense expense) {
    final formattedDate = DateFormat('dd MMM yyyy').format(expense.date);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white24, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.25),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          leading: CircleAvatar(
            radius: 26,
            backgroundColor: Colors.blueAccent.withOpacity(0.85),
            child: Icon(
              _getCategoryIcon(expense.category),
              color: Colors.white,
              size: 26,
            ),
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                expense.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.white,
                ),
              ),
              Text(
                "${expense.amount.toStringAsFixed(2)} \$",
                style: const TextStyle(
                  color: Colors.greenAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          subtitle: Text(
            "${expense.category} • $formattedDate",
            style: TextStyle(color: Colors.white.withOpacity(0.85)),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.redAccent, size: 22),
            onPressed: () => _deleteExpense(expense),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final expenseService = context.watch<ExpenseService>();
    final total = expenseService.totalExpenses();
    final formattedTotal =
        NumberFormat.currency(symbol: "\$", decimalDigits: 2).format(total);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        title: const Text(
          "Mes Dépenses",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          if (expenseService.expenses.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep, color: Colors.white),
              onPressed: _confirmDeleteAll,
              tooltip: "Supprimer toutes les dépenses",
            ),
        ],
      ),
      body: Stack(
        children: [
          // 🖼 Image de fond
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/depense.jpg'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black54, BlendMode.darken),
              ),
            ),
          ),
          // 🌫 Dégradé overlay
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.black26, Colors.transparent, Colors.black54],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
          ),
          // 🧾 Contenu principal
          FadeTransition(
            opacity: _fadeAnimation,
            child: Column(
              children: [
                const SizedBox(height: kToolbarHeight + 20),
                // Carte du total
                Container(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white30),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Icon(Icons.account_balance_wallet,
                          color: Colors.white, size: 32),
                      Text(
                        "Total : $formattedTotal",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                // Liste des dépenses
                Expanded(
                  child: expenseService.expenses.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.hourglass_empty,
                                  color: Colors.white70, size: 64),
                              SizedBox(height: 12),
                              Text(
                                "Aucune dépense enregistrée",
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 18),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 80),
                          itemCount: expenseService.expenses.length,
                          itemBuilder: (_, i) =>
                              _buildExpenseCard(expenseService.expenses[i]),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddExpenseForm,
        backgroundColor: Colors.white,
        foregroundColor: Colors.blueAccent,
        icon: const Icon(Icons.add),
        label: const Text("Ajouter"),
      ),
    );
  }
}
