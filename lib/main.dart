
import 'package:flutter/material.dart';

void main() {
  runApp(const EmadFinancialManagerApp());
}

class EmadFinancialManagerApp extends StatelessWidget {
  const EmadFinancialManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Emad Financial Manager 2027',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B5B),
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7F8),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: FinancialHomePage(),
      ),
    );
  }
}

class FinancialHomePage extends StatelessWidget {
  const FinancialHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'إدارة أموالي 2027',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            color: const Color(0xFFE5F2EE),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'لوحة المتابعة المالية',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text('الفترة: 25/12/2026 إلى 24/12/2027'),
                  SizedBox(height: 4),
                  Text('ابدأ بإضافة عمليات الدخل والمصروفات لمتابعة النتائج.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const SummaryCard(
            title: 'إجمالي الدخل المسجل',
            value: 'لا توجد بيانات مسجلة',
            icon: Icons.trending_up,
          ),
          const SummaryCard(
            title: 'إجمالي المصروفات المسجلة',
            value: 'لا توجد بيانات مسجلة',
            icon: Icons.receipt_long,
          ),
          const SummaryCard(
            title: 'صافي المدخرات',
            value: 'لا توجد بيانات مسجلة',
            icon: Icons.savings_outlined,
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'الأهداف السنوية',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 12),
                  GoalRow(
                    label: 'مستهدف الدخل',
                    amount: '600,000 جنيه',
                  ),
                  GoalRow(
                    label: 'الحد الأقصى للمصروفات',
                    amount: '450,000 جنيه',
                  ),
                  GoalRow(
                    label: 'مستهدف الادخار',
                    amount: '150,000 جنيه',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'هذه نسخة تأسيسية لواجهة التطبيق. لم تتم إضافة سجل معاملات أو تخزين بيانات بعد.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.black54,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(icon),
        ),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}

class GoalRow extends StatelessWidget {
  const GoalRow({
    super.key,
    required this.label,
    required this.amount,
  });

  final String label;
  final String amount;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(
            amount,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
