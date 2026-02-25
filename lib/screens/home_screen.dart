import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';
import '../widgets/entry_form.dart';
import '../widgets/sale_tile.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Sale> _recentSales = [];
  bool _isLoading = false;

  // ለገንዘብ ስሌት ማጠቃለያ
  double _todayTotalMoney = 0; // የዛሬ ጠቅላላ ገቢ
  double _totalPendingMoney = 0; // ጠቅላላ ያልተከፈለ ዕዳ

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  // ዳታን የማደስ እና የገንዘብ ስሌቶችን የመስራት ተግባር
  Future<void> _refreshData() async {
    setState(() => _isLoading = true);

    final data = await DatabaseHelper.instance.getRecentSales();

    // የዛሬ ቀን በ yyyy-MM-dd (ከዳታቤዙ ጋር እንዲገጣጠም)
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    double todayMoney = 0;
    double pendingMoney = 0;

    for (var sale in data) {
      // 1. የዛሬ ሽያጭ ከሆነ የገንዘብ መጠኑን (totalPrice) ደምር
      if (sale.date.trim() == todayDate) {
        todayMoney += sale.totalPrice;
      }

      // 2. ያልተከፈለ ዕዳ (IsPaid == false) ከሆነ መጠኑን ደምር
      if (!sale.isPaid) {
        pendingMoney += sale.totalPrice;
      }
    }

    setState(() {
      _recentSales = data;
      _todayTotalMoney = todayMoney;
      _totalPendingMoney = pendingMoney;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        // አዲሱ የአፑ ርዕስ "መዝገቤ"
        title: const Text("መዝገቤ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: const Color(0xFF5CB85C),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: const Color(0xFF5CB85C),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. ዳሽቦርድ - የገንዘብ ስታቲስቲክስ
              _buildDashboard(),
              const SizedBox(height: 25),

              // 2. ሽያጭ መመዝገቢያ ፎርም
              const Text("ሽያጭ መመዝገቢያ", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10)],
                ),
                child: EntryForm(onSave: _refreshData),
              ),

              const SizedBox(height: 30),

              // 3. የቅርብ ጊዜ እንቅስቃሴዎች
              const Text("የቅርብ ጊዜ ዝውውሮች", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blueGrey)),
              const SizedBox(height: 10),
              _isLoading
                  ? const Center(child: Padding(padding: EdgeInsets.all(20), child: CircularProgressIndicator()))
                  : _recentSales.isEmpty
                  ? _buildEmptyState()
                  : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _recentSales.length,
                itemBuilder: (context, index) => SaleTile(
                  sale: _recentSales[index],
                  onChanged: _refreshData,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UI Widgets ---

  Widget _buildDashboard() {
    return Row(
      children: [
        // የዛሬ ገቢ ካርድ
        _statCard(
            "የዛሬ ሽያጭ",
            "${_todayTotalMoney.toStringAsFixed(2)} ብር",
            const Color(0xFF2E7D32),
            Icons.payments_outlined
        ),
        const SizedBox(width: 12),
        // ጠቅላላ ዕዳ ካርድ
        _statCard(
            "ያልተከፈለ ዕዳ",
            "${_totalPendingMoney.toStringAsFixed(2)} ብር",
            const Color(0xFFC62828),
            Icons.money_off_csred_outlined
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, Color color, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.1), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 18),
            ),
            const SizedBox(height: 12),
            Text(value, style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.receipt_long_outlined, size: 50, color: Colors.grey.shade300),
            const SizedBox(height: 10),
            const Text("ምንም የሽያጭ መረጃ አልተገኘም", style: TextStyle(color: Colors.grey)),
          ],
        ),
      ),
    );
  }
}