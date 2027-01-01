import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const EmadFinancialApp());
}

class EmadFinancialApp extends StatelessWidget {
  const EmadFinancialApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'عماد حنا 2027',
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF0F766E),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF4F6F8),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainDashboardScreen(),
      ),
    );
  }
}

class FinancialEntry {
  final String id;
  final String date;
  final double amount;
  final String type;
  final String category;
  final String note;

  FinancialEntry({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.category,
    required this.note,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date,
        'amount': amount,
        'type': type,
        'category': category,
        'note': note,
      };

  factory FinancialEntry.fromJson(Map<String, dynamic> j) => FinancialEntry(
        id: j['id'].toString(),
        date: j['date'].toString(),
        amount: (j['amount'] as num).toDouble(),
        type: j['type'].toString(),
        category: j['category'].toString(),
        note: (j['note'] ?? '').toString(),
      );
}

class MainDashboardScreen extends StatefulWidget {
  const MainDashboardScreen({super.key});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  static const double incomeTarget = 600000;
  static const double maxExpenseTarget = 450000;
  static const double savingsTarget = 150000;
  static const int totalDays = 368;
  static final DateTime periodStart = DateTime(2026, 12, 29);

  final List<String> incomeCategories = [
    'راتب / دخل أساسي',
    'أوفر تايم',
    'عمولات',
    'عمل خاص / إضافي',
  ];

  final List<String> expenseCategories = [
    'مصاريف البيت',
    'مصاريف شخصية',
    'مصاريف السيارة',
    'مصاريف الأقساط',
    'أخرى / طوارئ',
    'سحب من السلفة',
  ];

  List<FinancialEntry> _entries = [];
  int _selectedIndex = 0;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('emad_2027_entries');
    if (raw != null && raw.isNotEmpty) {
      final list = jsonDecode(raw) as List;
      _entries = list
          .map((e) => FinancialEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _entries = [
        FinancialEntry(
            id: '1',
            date: '2026-12-29',
            amount: 650,
            type: 'دخل',
            category: 'راتب / دخل أساسي',
            note: 'راتب اكسيت'),
        FinancialEntry(
            id: '2',
            date: '2026-12-29',
            amount: 2000,
            type: 'مصروف',
            category: 'مصاريف شخصية',
            note: ''),
        FinancialEntry(
            id: '3',
            date: '2026-12-30',
            amount: 7820,
            type: 'مصروف',
            category: 'مصاريف الأقساط',
            note: 'قسط بنك CIB'),
        FinancialEntry(
            id: '4',
            date: '2026-12-30',
            amount: 650,
            type: 'دخل',
            category: 'راتب / دخل أساسي',
            note: 'راتب اكسيت'),
        FinancialEntry(
            id: '5',
            date: '2026-12-31',
            amount: 650,
            type: 'دخل',
            category: 'راتب / دخل أساسي',
            note: 'راتب اكسيت'),
        FinancialEntry(
            id: '6',
            date: '2027-01-01',
            amount: 650,
            type: 'دخل',
            category: 'راتب / دخل أساسي',
            note: 'راتب اكسيت'),
      ];
      await _saveData();
    }
    setState(() => _loading = false);
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'emad_2027_entries',
      jsonEncode(_entries.map((e) => e.toJson()).toList()),
    );
  }

  double get totalIncome => _entries
      .where((e) => e.type == 'دخل')
      .fold(0.0, (sum, e) => sum + e.amount);

  double get totalExpense => _entries
      .where((e) => e.type == 'مصروف')
      .fold(0.0, (sum, e) => sum + e.amount);

  double get netSavings => totalIncome - totalExpense;

  int get elapsedDays {
    final diff = DateTime.now().difference(periodStart).inDays + 1;
    if (diff < 1) return 1;
    if (diff > totalDays) return totalDays;
    return diff;
  }

  String _fmt(double v) {
    final rounded = v.toStringAsFixed(0);
    final reg = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    return '${rounded.replaceAllMapped(reg, (m) => '${m[1]},')} ج.م';
  }

  void _showAddEntrySheet() {
    String type = 'مصروف';
    String category = expenseCategories.first;
    final amountCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    final dateCtrl = TextEditingController(
      text: DateTime.now().toIso8601String().split('T').first,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModal) {
          final cats = type == 'دخل' ? incomeCategories : expenseCategories;
          if (!cats.contains(category)) category = cats.first;

          return Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: EdgeInsets.only(
                left: 16,
                right: 16,
                top: 16,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'إضافة حركة جديدة',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('مصروف')),
                          selected: type == 'مصروف',
                          selectedColor: Colors.red.shade100,
                          onSelected: (_) => setModal(() => type = 'مصروف'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ChoiceChip(
                          label: const Center(child: Text('دخل')),
                          selected: type == 'دخل',
                          selectedColor: Colors.green.shade100,
                          onSelected: (_) => setModal(() => type = 'دخل'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: category,
                    decoration: const InputDecoration(
                      labelText: 'البند / التصنيف',
                      border: OutlineInputBorder(),
                    ),
                    items: cats
                        .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setModal(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'القيمة (ج.م)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: dateCtrl,
                    decoration: const InputDecoration(
                      labelText: 'التاريخ (YYYY-MM-DD)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteCtrl,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      backgroundColor: const Color(0xFF0F766E),
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.save),
                    label: const Text('حفظ الحركة',
                        style: TextStyle(fontSize: 16)),
                    onPressed: () async {
                      final amount = double.tryParse(amountCtrl.text.trim());
                      if (amount == null || amount <= 0) return;
                      final entry = FinancialEntry(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        date: dateCtrl.text.trim(),
                        amount: amount,
                        type: type,
                        category: category,
                        note: noteCtrl.text.trim(),
                      );
                      setState(() => _entries.insert(0, entry));
                      await _saveData();
                      if (ctx.mounted) Navigator.pop(ctx);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildOverviewTab() {
    final targetIncomeToDate = (incomeTarget / totalDays) * elapsedDays;
    final targetExpenseToDate = (maxExpenseTarget / totalDays) * elapsedDays;
    final isExpenseExceeded = totalExpense > targetExpenseToDate;
    final expenseRatio = (totalExpense / maxExpenseTarget).clamp(0.0, 1.0);
    final incomeRatio = (totalIncome / incomeTarget).clamp(0.0, 1.0);

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'الموقف المالي حتى اليوم',
                      style:
                          TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                    ),
                    Chip(
                      backgroundColor: isExpenseExceeded
                          ? Colors.red.shade50
                          : Colors.green.shade50,
                      label: Text(
                        isExpenseExceeded ? 'تجاوز السقف ⚠️' : 'ضمن الحدود ✓',
                        style: TextStyle(
                          color: isExpenseExceeded
                              ? Colors.red.shade800
                              : Colors.green.shade800,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                Text(
                  'اليوم $elapsedDays من $totalDays (بداية 2026-12-29)',
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
                const Divider(height: 24),
                _kpiRow(
                    'إجمالي الدخل', _fmt(totalIncome), Colors.green.shade700),
                const SizedBox(height: 8),
                _kpiRow('إجمالي المصروفات', _fmt(totalExpense),
                    Colors.red.shade700),
                const SizedBox(height: 8),
                _kpiRow(
                  'صافي الادخار',
                  _fmt(netSavings),
                  netSavings >= 0 ? Colors.teal.shade700 : Colors.red.shade800,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _progressCard(
          title: 'الدخل مقابل المستهدف السنوي (${_fmt(incomeTarget)})',
          actual: totalIncome,
          target: incomeTarget,
          ratio: incomeRatio,
          color: Colors.blue.shade700,
          subtext:
              'المستهدف حتى اليوم: ${_fmt(targetIncomeToDate)} | الفارق: ${_fmt(totalIncome - targetIncomeToDate)}',
        ),
        const SizedBox(height: 12),
        _progressCard(
          title: 'المصروفات مقابل السقف السنوي (${_fmt(maxExpenseTarget)})',
          actual: totalExpense,
          target: maxExpenseTarget,
          ratio: expenseRatio,
          color: isExpenseExceeded ? Colors.red.shade700 : Colors.green.shade700,
          subtext:
              'السقف حتى اليوم: ${_fmt(targetExpenseToDate)} | المتاح يومياً: ${_fmt(maxExpenseTarget / totalDays)}',
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 1,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'مستهدف الادخار السنوي',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                Text(
                  'الهدف: ${_fmt(savingsTarget)} | المتبقي: ${_fmt(savingsTarget - netSavings)}',
                  style: TextStyle(color: Colors.grey.shade800),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLogTab() {
    if (_entries.isEmpty) {
      return const Center(child: Text('لا توجد حركات مسجلة بعد'));
    }
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: _entries.length,
      itemBuilder: (ctx, i) {
        final e = _entries[i];
        final isIncome = e.type == 'دخل';
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor:
                  isIncome ? Colors.green.shade50 : Colors.red.shade50,
              child: Icon(
                isIncome ? Icons.arrow_downward : Icons.arrow_upward,
                color: isIncome ? Colors.green.shade700 : Colors.red.shade700,
              ),
            ),
            title: Text(e.category,
                style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle:
                Text('${e.date}${e.note.isNotEmpty ? ' • ${e.note}' : ''}'),
            trailing: Text(
              '${isIncome ? '+' : '-'} ${_fmt(e.amount)}',
              style: TextStyle(
                color: isIncome ? Colors.green.shade700 : Colors.red.shade700,
                fontWeight: FontWeight.bold,
              ),
            ),
            onLongPress: () async {
              setState(() => _entries.removeAt(i));
              await _saveData();
            },
          ),
        );
      },
    );
  }

  Widget _buildInstallmentsTab() {
    final installments = [
      {'name': 'قسط بنك CIB (24 شهراً)', 'amount': 7820.0, 'day': '30'},
      {'name': 'بنك مصر', 'amount': 2280.0, 'day': '5'},
    ];
    final totalMonthly =
        installments.fold<double>(0, (s, e) => s + (e['amount'] as double));

    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          color: const Color(0xFF0F766E),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('إجمالي الأقساط الشهرية',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                Text(
                  _fmt(totalMonthly),
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  'المخصص اليومي لتجميعها: ${_fmt(totalMonthly / 30)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        ...installments.map((ins) {
          final amt = ins['amount'] as double;
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading:
                  const Icon(Icons.account_balance, color: Color(0xFF0F766E)),
              title: Text(ins['name'] as String,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                  'يوم الاستحقاق: ${ins['day']} | يومياً: ${_fmt(amt / 30)}'),
              trailing: Text(_fmt(amt),
                  style: const TextStyle(fontWeight: FontWeight.bold)),
            ),
          );
        }),
      ],
    );
  }

  Widget _kpiRow(String label, String val, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontSize: 15)),
        Text(val,
            style: TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _progressCard({
    required String title,
    required double actual,
    required double target,
    required double ratio,
    required Color color,
    required String subtext,
  }) {
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: ratio,
                minHeight: 12,
                backgroundColor: Colors.grey.shade200,
                valueColor: AlwaysStoppedAnimation(color),
              ),
            ),
            const SizedBox(height: 6),
            Text(subtext,
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildOverviewTab(),
      _buildLogTab(),
      _buildInstallmentsTab(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('عماد حنا 2027 — الإدارة المالية'),
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : pages[_selectedIndex],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddEntrySheet,
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('إضافة حركة'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard), label: 'المتابعة'),
          NavigationDestination(icon: Icon(Icons.list_alt), label: 'اليومي'),
          NavigationDestination(
              icon: Icon(Icons.account_balance), label: 'الأقساط'),
        ],
      ),
    );
  }
}
