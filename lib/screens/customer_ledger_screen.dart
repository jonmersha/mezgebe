import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';
import '../widgets/sale_tile.dart';

class CustomerLedgerScreen extends StatefulWidget {
  final String customerName;
  const CustomerLedgerScreen({super.key, required this.customerName});

  @override
  _CustomerLedgerScreenState createState() => _CustomerLedgerScreenState();
}

class _CustomerLedgerScreenState extends State<CustomerLedgerScreen> {
  List<Sale> _sales = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchSales();
  }

  void _fetchSales() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getSalesByCustomer(widget.customerName);
    setState(() {
      _sales = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ካልተከፈሉ ሽያጮች ላይ ብቻ የዕዳ ድምርን ማግኘት
    double totalOwed = _sales
        .where((s) => !s.isPaid)
        .fold(0.0, (sum, s) => sum + (s.totalPrice));

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        title: Text("${widget.customerName}", style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5CB85C),
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          // የሂሳብ ማጠቃለያ ካርድ (Header)
          _buildSummaryHeader(totalOwed),

          // የዝርዝር ሽያጭ ርዕስ
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Icon(Icons.history, size: 18, color: Colors.grey),
                SizedBox(width: 8),
                Text("የቅርብ ጊዜ እንቅስቃሴዎች", style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
              ],
            ),
          ),

          // የዝርዝር ሽያጭ ማሳያ
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF5CB85C)))
                : _sales.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
              padding: const EdgeInsets.only(bottom: 20),
              itemCount: _sales.length,
              itemBuilder: (context, index) => SaleTile(
                  sale: _sales[index],
                  onChanged: _fetchSales
              ),
            ),
          )
        ],
      ),
    );
  }

  // የላይኛው የማጠቃለያ ካርድ
  Widget _buildSummaryHeader(double totalOwed) {
    bool hasDebt = totalOwed > 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF5CB85C),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Column(
        children: [
          Text(
            hasDebt ? "ጠቅላላ ያለበት ዕዳ" : "ሂሳቡ ተዘግቷል",
            style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            "${totalOwed.toStringAsFixed(2)} ብር",
            style: const TextStyle(
              color: Colors.white,
              fontSize: 36,
              fontWeight: FontWeight.w900,
              letterSpacing: -1,
            ),
          ),
          if (hasDebt)
            Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                "ያልተከፈለ",
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.receipt_long_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          const Text("ምንም አይነት የሽያጭ መረጃ የለም", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}