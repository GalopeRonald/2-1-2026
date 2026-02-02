import 'package:flutter/material.dart';
import '../../constants/app_theme.dart'; // Corrected import path
import '../../widgets/app_drawer.dart'; // Corrected import path

class StudentPaymentViewScreen extends StatelessWidget {
  const StudentPaymentViewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/student_payment'),
      appBar: AppBar(
        title: const Text('Student Payments', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 1. STATS CARDS ---
            _StatsCardRow(),
            SizedBox(height: 30),

            // --- 2. MAIN PAYMENT PANEL ---
            _PaymentHistoryPanel(),
          ],
        ),
      ),
    );
  }
}

// --- DATA STRUCTURES (Mock Data) ---
class PaymentHistoryItem {
  final String receiptType;
  final String receiptNo;
  final String date;
  final String semester;
  final String paymentMode;
  final double amount;
  final String paymentStatus;

  PaymentHistoryItem({
    required this.receiptType,
    required this.receiptNo,
    required this.date,
    required this.semester,
    required this.paymentMode,
    required this.amount,
    required this.paymentStatus,
  });
}

// --- PANEL REQUIREMENT: Realistic Data (Updated for Jan 2026) ---
final List<PaymentHistoryItem> mockHistory = [
  PaymentHistoryItem(
    receiptType: 'Assessment Fee',
    receiptNo: '1301045',
    date: '15/01/2026',
    semester: 'Y4S2',
    paymentMode: 'GCash',
    amount: 12500.00,
    paymentStatus: 'Active',
  ),
  PaymentHistoryItem(
    receiptType: 'Tuition Fee',
    receiptNo: '1299801',
    date: '10/01/2026',
    semester: 'Y4S2',
    paymentMode: 'Bank Transfer',
    amount: 32000.00,
    paymentStatus: 'Completed',
  ),
  PaymentHistoryItem(
    receiptType: 'Prelim Fee',
    receiptNo: '1285022',
    date: '05/12/2025',
    semester: 'Y4S1',
    paymentMode: 'Blockchain',
    amount: 15872.00,
    paymentStatus: 'Completed',
  ),
  PaymentHistoryItem(
    receiptType: 'Graduation Fee',
    receiptNo: '1281001',
    date: '10/11/2025',
    semester: 'Y4S1',
    paymentMode: 'On-site Cash',
    amount: 5000.00,
    paymentStatus: 'Completed',
  ),
];

// --- WIDGETS ---

class _StatsCardRow extends StatelessWidget {
  const _StatsCardRow();

  @override
  Widget build(BuildContext context) {
    // Stat Card Data matching the image, updated for realism
    final List<Map<String, dynamic>> stats = [
      {'label': 'Total Receivable', 'value': '75000', 'icon': Icons.account_balance_wallet_outlined, 'color': AppTheme.info},
      {'label': 'Paid Amount', 'value': '52872', 'icon': Icons.check_circle_outline, 'color': AppTheme.success},
      {'label': 'Scholarship Amt', 'value': '0', 'icon': Icons.school_outlined, 'color': Colors.blue},
      {'label': 'Balance Amount', 'value': '22128', 'icon': Icons.money_off_outlined, 'color': Colors.orange},
      {'label': 'Excess Amount', 'value': '0', 'icon': Icons.attach_money_outlined, 'color': AppTheme.danger, 'date': '31/05/2026'},
    ];

    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: stats.map((stat) => _PaymentStatCard(
        label: stat['label'],
        value: stat['value'],
        icon: stat['icon'],
        color: stat['color'],
        dateLabel: stat['date'],
      )).toList(),
    );
  }
}

class _PaymentStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? dateLabel;

  const _PaymentStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.dateLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        width: 160, // Fixed width for small cards
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(6)),
                  child: Icon(icon, size: 20, color: color),
                ),
                if (dateLabel != null)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Due Date', style: TextStyle(fontSize: 9, color: AppTheme.textMuted)),
                      Text(dateLabel!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                    ],
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 12, color: AppTheme.textMuted)),
          ],
        ),
      ),
    );
  }
}

class _PaymentHistoryPanel extends StatelessWidget {
  const _PaymentHistoryPanel();

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: DefaultTabController(
        length: 2,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.receipt_long, color: AppTheme.textMain),
                      const SizedBox(width: 8),
                      const Text('Student Payment View', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.arrow_upward, size: 16),
                    label: const Text('Payment Plan'),
                  ),
                ],
              ),
            ),

            // Tab Bar
            Container(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: TabBar(
                isScrollable: true,
                labelColor: AppTheme.lpuRed,
                unselectedLabelColor: AppTheme.textMuted,
                indicatorColor: AppTheme.lpuRed,
                indicatorSize: TabBarIndicatorSize.label,
                tabs: const [
                  Tab(text: 'Payments'),
                  Tab(text: 'History'),
                ],
              ),
            ),

            // Tab Content
            Container(
              height: 400, // Fixed height for demo content
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              child: TabBarView(
                children: [
                  // Tab 1: Payments (Mock Current Balance View)
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text('Total Balance Due: \u20B1 22,128.00', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: () {},
                              icon: const Icon(Icons.payment),
                              label: const Text('Pay Now'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.lpuRed,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              onPressed: () {},
                              child: const Text('View Statement'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Tab 2: History
                  _PaymentHistoryTable(history: mockHistory),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaymentHistoryTable extends StatelessWidget {
  final List<PaymentHistoryItem> history;

  const _PaymentHistoryTable({required this.history});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columnSpacing: 20,
        dataRowMinHeight: 50,
        dataRowMaxHeight: 60,
        columns: const [
          DataColumn(label: Text('Receipt Type', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Receipt No', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Semester', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Payment Mode', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Amount', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Payment Status', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Action', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: history.map((item) {
          return DataRow(
            cells: [
              DataCell(Text(item.receiptType)),
              DataCell(Text(item.receiptNo)),
              DataCell(Text(item.date)),
              DataCell(Text(item.semester)),
              DataCell(_StatusPill(text: item.paymentMode, isSuccess: item.paymentMode == 'Blockchain' || item.paymentMode == 'GCash')),
              DataCell(Text('₱ ${item.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w600))),
              DataCell(_StatusPill(text: item.paymentStatus, isSuccess: item.paymentStatus == 'Completed' || item.paymentStatus == 'Active')),
              DataCell(
                IconButton(
                  icon: const Icon(Icons.print_outlined, color: AppTheme.info),
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Printing Receipt ${item.receiptNo}')));
                  },
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String text;
  final bool isSuccess;

  const _StatusPill({required this.text, required this.isSuccess});

  @override
  Widget build(BuildContext context) {
    Color color = isSuccess ? AppTheme.success : AppTheme.info;
    Color bgColor = isSuccess ? const Color(0xFFf0fff4) : const Color(0xFFebf8ff);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}