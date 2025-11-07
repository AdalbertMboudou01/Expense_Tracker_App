class Expense {
  final String title;
  final double amount;
  final DateTime date;
  final String category;

  Expense({
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'title': title,
        'amount': amount,
        'date': date.toIso8601String(),
        'category': category,
      };

  factory Expense.fromJson(Map<String, dynamic> json) {
    final rawAmount = json['amount'];
    double parsedAmount;

    if (rawAmount is int) {
      parsedAmount = rawAmount.toDouble();
    } else if (rawAmount is String) {
      parsedAmount = double.tryParse(rawAmount.replaceAll(',', '.')) ?? 0.0;
    } else if (rawAmount is double) {
      parsedAmount = rawAmount;
    } else {
      parsedAmount = 0.0;
    }

    return Expense(
      title: json['title'] ?? '',
      amount: parsedAmount,
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      category: json['category'] ?? 'Autre',
    );
  }
}
