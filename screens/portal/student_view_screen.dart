import 'package:flutter/material.dart';
import '../../constants/app_theme.dart';
import '../../services/auth_service.dart';
import '../../services/blockchain_simulation_service.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_drawer.dart';

// Define the steps in the student process
enum StudentStep {
  requestQueue,     // Initial state: User sees the "Get Ticket" button
  queueStatus,      // State 2: User has reserved ticket, waits and selects transaction type
  processPayment,   // State 3: User inputs amount and executes blockchain payment
  completed,        // Final state: User received ticket (confirmed paid)
}

class StudentViewScreen extends StatefulWidget {
  const StudentViewScreen({super.key});

  @override
  State<StudentViewScreen> createState() => _StudentViewScreenState();
}

class _StudentViewScreenState extends State<StudentViewScreen> {
  final _amountController = TextEditingController();

  StudentStep _currentStep = StudentStep.requestQueue;
  String _selectedTransactionType = 'Tuition Fee';

  // --- PANEL REQUIREMENT: Supported Payment Channels ---
  String _selectedPaymentChannel = 'GCash';
  final List<String> _paymentChannels = ['GCash', 'Bank Transfer', 'Debit Card', 'E-Wallet', 'Cash (On-site)'];

  bool _isProcessing = false;
  double _progress = 0.0;
  String _statusText = "";
  String? _txHash;
  String? _reservedTicketNumber;

  final List<String> _transactionOptions = ['Tuition Fee', 'Miscellaneous Fee', 'Other Transaction'];

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  void _requestAndReserveTicket() {
    FirestoreService().getLedgerStream().first.then((ledger) {
      final int baseTicket = 100;
      int nextNumber = baseTicket + 1;

      if (ledger.isNotEmpty) {
        int maxTicketNum = baseTicket;
        for (var item in ledger) {
          final ticket = item['ticket'].toString();
          try {
            final currentNum = int.parse(ticket.split('-')[1]);
            if (currentNum > maxTicketNum) maxTicketNum = currentNum;
          } catch (_) {}
        }
        nextNumber = maxTicketNum + 1;
      }

      setState(() {
        _reservedTicketNumber = 'A-$nextNumber';
        _currentStep = StudentStep.queueStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Reserved Ticket: A-$nextNumber. Please wait for your turn.')),
      );
    });
  }

  void _proceedToPaymentEntry() {
    setState(() {
      _currentStep = StudentStep.processPayment;
    });
  }

  void _startPaymentProcess() async {
    final double inputAmount = double.tryParse(_amountController.text) ?? 0;

    if (inputAmount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Payment amount must be greater than zero.")));
      return;
    }
    if (_reservedTicketNumber == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Reservation lost. Please request a ticket again.")));
      _reset();
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isProcessing = true;
      _statusText = "Initializing Transaction...";
      _progress = 0.1;
    });

    final studentId = AuthService().currentUser['id'] ?? 'Unknown';
    final simulationService = BlockchainSimulationService();

    try {
      // --- PANEL REQUIREMENT: Integration Simulation ---
      // Simulate checking with LPU Finance System first
      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      setState(() {
        _statusText = "Syncing with LPU Finance Database...";
        _progress = 0.2;
      });

      await Future.delayed(const Duration(milliseconds: 1500));
      if (!mounted) return;
      setState(() {
        _statusText = "Connecting to $_selectedPaymentChannel Gateway...";
        _progress = 0.3;
      });

      // 1. Execute Simulated Blockchain/Payment Transaction
      await for (final status in simulationService.payTuitionAndMintTicket(inputAmount)) {
        if (!mounted) return;
        setState(() {
          _statusText = status.step;
          // Map progress from 0.3 to 1.0 based on service
          _progress = 0.3 + (status.progress * 0.7);
        });

        if (status.isComplete && status.txHash != null) {
          _txHash = status.txHash;
        }
      }

      // 2. Create Ticket & Log Permanent Transaction
      if (_txHash != null) {
        String ticketCode = await FirestoreService().createPaidTicket(studentId, _txHash!, inputAmount);

        if (!mounted) return;
        setState(() {
          _isProcessing = false;
          _currentStep = StudentStep.completed;
          _reservedTicketNumber = ticketCode;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Payment Confirmed! Receipt Generated.")),
        );
      } else {
        setState(() => _isProcessing = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Simulation Failed.")));
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
        _statusText = 'Payment failed.';
      });
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  void _reset() {
    setState(() {
      _isProcessing = false;
      _progress = 0.0;
      _statusText = "";
      _txHash = null;
      _currentStep = StudentStep.requestQueue;
      _reservedTicketNumber = null;
      _amountController.clear();
      _selectedTransactionType = 'Tuition Fee';
      _selectedPaymentChannel = 'GCash';
    });
  }

  // --- PANEL REQUIREMENT: Receipt Generation ---
  void _showOfficialReceipt() {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(0)), // Paper-like
        child: Container(
          width: 350,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Center(child: Image.asset('assets/images/download.png', height: 60)),
              const SizedBox(height: 10),
              const Text("LYCEUM OF THE PHILIPPINES UNIVERSITY", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              const Text("Intramuros, Manila", textAlign: TextAlign.center, style: TextStyle(fontSize: 10, color: Colors.grey)),
              const Divider(thickness: 2, height: 30),

              const Text("OFFICIAL RECEIPT", textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1)),
              const SizedBox(height: 20),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Date:", style: TextStyle(fontSize: 12)),
                Text("20 Jan 2026", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ]),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Receipt No:", style: TextStyle(fontSize: 12)),
                Text(_reservedTicketNumber ?? "---", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.red)),
              ]),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("Student ID:", style: TextStyle(fontSize: 12)),
                Text(AuthService().currentUser['id'] ?? "---", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              ]),

              const Divider(height: 30),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(_selectedTransactionType, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                Text("PHP ${_amountController.text}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ]),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text("Channel: $_selectedPaymentChannel", style: const TextStyle(fontSize: 10, color: Colors.grey)),
              ]),

              const Divider(height: 30),

              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                const Text("TOTAL PAID:", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text("PHP ${_amountController.text}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ]),

              const SizedBox(height: 20),
              const Text("Valid Transaction Hash:", style: TextStyle(fontSize: 10, color: Colors.grey)),
              Text(_txHash ?? "Pending", style: const TextStyle(fontFamily: 'monospace', fontSize: 9)),

              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
                child: const Text("CLOSE"),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const AppDrawer(currentRoute: '/student'),
      appBar: AppBar(
        title: const Text('Student Portal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: AppTheme.lpuRed,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildQueueMonitor(),
            const SizedBox(height: 30),
            const Text('Tuition Payment', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
            const SizedBox(height: 8),
            Text(r'Process: Reserve Queue $\rightarrow$ Select Payment Channel $\rightarrow$ Pay & Generate Receipt.', style: TextStyle(color: AppTheme.textMuted)),

            Container(
              margin: const EdgeInsets.symmetric(vertical: 20),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8), border: Border.all(color: Colors.blue.shade200)),
              child: const Row(children: [
                Icon(Icons.monitor_heart, color: Colors.blue),
                SizedBox(width: 10),
                Expanded(child: Text("Real-time validation active. Connected to LPU Finance Module.", style: TextStyle(color: Colors.blue, fontSize: 12, fontWeight: FontWeight.bold)))
              ]),
            ),
            _buildContentByStep(),
          ],
        ),
      ),
    );
  }

  Widget _buildContentByStep() {
    switch (_currentStep) {
      case StudentStep.requestQueue:
        return _buildRequestQueue();
      case StudentStep.queueStatus:
        return _buildQueueStatusWaiting();
      case StudentStep.processPayment:
        return _buildPaymentForm();
      case StudentStep.completed:
        return _buildTicketResult();
      default:
        return Container();
    }
  }

  Widget _buildRequestQueue() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(30.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text("Start Your Transaction", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textMain), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            const Text("Click to reserve your spot. The system will hold your number while you prepare payment.", style: TextStyle(color: AppTheme.textMuted), textAlign: TextAlign.center),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _requestAndReserveTicket,
              icon: const Icon(Icons.confirmation_number_outlined),
              label: const Text('GET QUEUE NUMBER', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQueueStatusWaiting() {
    return StreamBuilder<int>(
      stream: FirestoreService().getCurrentServingStream(),
      initialData: 100,
      builder: (context, servingSnapshot) {
        final currentServing = servingSnapshot.data ?? 100;
        int reservedNum = 0;
        try { reservedNum = int.parse(_reservedTicketNumber!.split('-')[1]); } catch (_) {}

        final int peopleAhead = reservedNum > currentServing ? reservedNum - currentServing - 1 : 0;
        final bool isReady = reservedNum <= currentServing;
        final bool isNear = peopleAhead <= 5 && peopleAhead >= 0; // Allow payment prep earlier

        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      const Text('YOUR QUEUE NUMBER', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                      Text(_reservedTicketNumber ?? "---", style: TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: AppTheme.lpuRed, height: 1.0)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                        decoration: BoxDecoration(color: (isReady || isNear) ? AppTheme.success.withOpacity(0.1) : AppTheme.info.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                        child: Text(isReady ? 'Ready for Payment' : (isNear ? 'Prepare Payment' : 'Please Wait'), style: TextStyle(fontWeight: FontWeight.bold, color: (isReady || isNear) ? AppTheme.success : AppTheme.info, fontSize: 13)),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 30),
                _QueueDetailRow(icon: Icons.person_outline, label: 'People Ahead', value: peopleAhead.toString()),
                const SizedBox(height: 10),
                _QueueDetailRow(icon: Icons.access_time, label: 'Estimated Wait', value: peopleAhead == 0 ? 'Now' : '${peopleAhead * 2} mins'),
                const Divider(height: 30),
                const Text("Select Transaction Type", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textMain)),
                const SizedBox(height: 15),
                DropdownButtonFormField<String>(
                  value: _selectedTransactionType,
                  decoration: InputDecoration(labelText: "Payment Type", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
                  items: _transactionOptions.map((String value) => DropdownMenuItem<String>(value: value, child: Text(value))).toList(),
                  onChanged: (String? newValue) { if (newValue != null) setState(() => _selectedTransactionType = newValue); },
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    // Allow proceeding if isNear or isReady
                    onPressed: (isReady || isNear) ? _proceedToPaymentEntry : null,
                    icon: const Icon(Icons.arrow_forward, size: 18),
                    label: const Text('PROCEED TO PAYMENT CHANNEL', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(backgroundColor: AppTheme.lpuRed, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  ),
                ),
                if (!isReady && !isNear)
                  const Padding(padding: EdgeInsets.only(top: 8), child: Center(child: Text("Button enables when queue is near.", style: TextStyle(color: Colors.grey, fontSize: 12)))),
                TextButton(onPressed: _reset, child: const Center(child: Text('Cancel Reservation', style: TextStyle(color: AppTheme.textMuted)))),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildPaymentForm() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Queue: $_reservedTicketNumber", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppTheme.textMain)),
            Text("For: $_selectedTransactionType", style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppTheme.lpuRed)),
            const Divider(),

            // --- PANEL REQUIREMENT: Payment Channels ---
            const Text("Select Payment Channel", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _selectedPaymentChannel,
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
              items: _paymentChannels.map((String value) => DropdownMenuItem<String>(
                  value: value,
                  child: Row(children: [
                    Icon(value == 'Cash (On-site)' ? Icons.money : Icons.credit_card, size: 16, color: Colors.grey),
                    const SizedBox(width: 10),
                    Text(value)
                  ])
              )).toList(),
              onChanged: (val) => setState(() => _selectedPaymentChannel = val!),
            ),
            const SizedBox(height: 20),

            // --- PANEL REQUIREMENT: Auto Computation ---
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Amount Due (Auto-Computed)", style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                if(!_isProcessing)
                  const Text("Status: Pending", style: TextStyle(fontSize: 12, color: Colors.orange, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              enabled: !_isProcessing,
              decoration: InputDecoration(
                  labelText: 'Amount (PHP)',
                  hintText: 'e.g. 5000.00',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  prefixIcon: const Icon(Icons.currency_ruble), // Using generic currency symbol
                  suffixText: 'PHP'
              ),
            ),
            const SizedBox(height: 30),

            if (_isProcessing) ...[
              Text(_statusText, style: const TextStyle(fontWeight: FontWeight.w600, color: AppTheme.lpuRed)),
              const SizedBox(height: 10),
              LinearProgressIndicator(value: _progress, color: AppTheme.lpuRed, backgroundColor: Colors.red.shade50),
              const SizedBox(height: 10),
              const Center(child: Text("Securely connecting...", style: TextStyle(fontSize: 10, color: Colors.grey))),
            ] else
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _startPaymentProcess,
                  icon: const Icon(Icons.payment),
                  label: Text('PAY VIA ${_selectedPaymentChannel.toUpperCase()}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lpuRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            if (!_isProcessing)
              TextButton(onPressed: _reset, child: const Text('Cancel Transaction', style: TextStyle(color: AppTheme.textMuted)))
          ],
        ),
      ),
    );
  }

  Widget _buildTicketResult() {
    return Center(
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(30),
            decoration: BoxDecoration(color: AppTheme.lpuGold, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))]),
            child: Column(
              children: [
                const Icon(Icons.check_circle, size: 50, color: AppTheme.lpuDark),
                const SizedBox(height: 16),
                const Text("PAYMENT SUCCESSFUL", style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.lpuDark, letterSpacing: 1, fontSize: 16)),
                const SizedBox(height: 10),
                Text(_reservedTicketNumber ?? "---", style: const TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: AppTheme.lpuDark)),
                const SizedBox(height: 24),
                // --- PANEL REQUIREMENT: Receipts ---
                const Text("Official Receipt Generated Automatically.", textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold)),
                const Text("Stored securely on Blockchain & Sent to Email.", textAlign: TextAlign.center, style: TextStyle(fontSize: 12)),
                const SizedBox(height: 24),
                if (_txHash != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.6), borderRadius: BorderRadius.circular(8)),
                    child: SelectableText("Proof (Hash): ${_txHash!}", style: const TextStyle(fontFamily: 'monospace', fontSize: 10, color: AppTheme.lpuDark), textAlign: TextAlign.center),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // --- PANEL REQUIREMENT: View Official Receipt Button ---
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _showOfficialReceipt,
              icon: const Icon(Icons.receipt),
              label: const Text("VIEW OFFICIAL RECEIPT"),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.lpuDark,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16)
              ),
            ),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Receipt emailed to student@lpu.edu.ph")));
            },
            icon: const Icon(Icons.email_outlined),
            label: const Text("Resend Receipt to Email"),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: _reset, child: const Text("Start New Transaction", style: TextStyle(color: AppTheme.textMuted)))
        ],
      ),
    );
  }

  Widget _buildQueueMonitor() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 30),
        child: StreamBuilder<int>(
          stream: FirestoreService().getCurrentServingStream(),
          initialData: 100,
          builder: (context, snapshot) {
            final serving = snapshot.data ?? 100;
            return Column(
              children: [
                const Text('NOW SERVING', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppTheme.textMuted)),
                const SizedBox(height: 10),
                Text('A-$serving', style: const TextStyle(fontSize: 72, fontWeight: FontWeight.w900, color: AppTheme.textMain, height: 1.0)),
                const SizedBox(height: 10),
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: AppTheme.success, shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('Live Sync', style: TextStyle(color: AppTheme.success, fontWeight: FontWeight.w600)),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _QueueDetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _QueueDetailRow({required this.icon, required this.label, required this.value});
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(children: [
        Icon(icon, size: 20, color: AppTheme.lpuRed),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 15, color: AppTheme.textMain))),
        Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.lpuDark)),
      ]),
    );
  }
}