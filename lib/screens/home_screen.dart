import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart'; // SharedPreferences ለ first-time check
import 'package:showcaseview/showcaseview.dart'; // Showcase package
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
  // 1. የሾውኬዝ መለያ ቁልፎች (GlobalKeys)
  final GlobalKey _dashKey = GlobalKey();
  final GlobalKey _formKey = GlobalKey();
  final GlobalKey _refreshKey = GlobalKey();

  List<Sale> _recentSales = [];
  bool _isLoading = false;
  double _todayTotalMoney = 0;
  double _totalPendingMoney = 0;

  @override
  void initState() {
    super.initState();
    _refreshData();
    // 2. ገጹ እንደተከፈተ ሾውኬዙ እንዲጀምር ማድረግ
    WidgetsBinding.instance.addPostFrameCallback((_) => _startTutorial());
  }

  // መመሪያው ለመጀመሪያ ጊዜ ብቻ እንዲታይ የሚረዳ ተግባር
  Future<void> _startTutorial() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstTime = prefs.getBool('first_time_home') ?? true;

    if (isFirstTime) {
      ShowCaseWidget.of(
        context,
      ).startShowCase([_dashKey, _formKey, _refreshKey]);
      await prefs.setBool('first_time_home', false);
    }
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getRecentSales();
    final String todayDate = DateFormat('yyyy-MM-dd').format(DateTime.now());

    double todayMoney = 0;
    double pendingMoney = 0;

    for (var sale in data) {
      if (sale.date.trim() == todayDate) todayMoney += sale.totalPrice;
      if (!sale.isPaid) pendingMoney += sale.totalPrice;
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
        title: const Text(
          "መዝገቤ",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: const Color(0xFF5CB85C),
        elevation: 0,
        actions: [
          // 3. የሪፍሬሽ በተን ሾውኬዝ
          Showcase(
            key: _refreshKey,
            title: 'መረጃ ማደሻ',
            description: 'አዳዲስ መረጃዎችን ለማየት እዚህ ይጫኑ',
            child: IconButton(
              icon: const Icon(Icons.refresh, color: Colors.white),
              onPressed: _refreshData,
            ),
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
              // 4. የዳሽቦርድ ሾውኬዝ
              Showcase(
                key: _dashKey,
                title: 'የገንዘብ ማጠቃለያ',
                description: 'የዛሬ ሽያጭ እና አጠቃላይ ያለብዎትን ዕዳ እዚህ ማየት ይችላሉ',
                child: _buildDashboard(),
              ),

              const SizedBox(height: 25),

              const Text(
                "ሽያጭ መመዝገቢያ",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 10),

              // 5. የፎርም ሾውኬዝ
              Showcase(
                key: _formKey,
                title: 'ሽያጭ መመዝገቢያ',
                description: 'አዲስ የሽያጭ መረጃ እዚህ ይሙሉ እና ይመዝግቡ',
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.04),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                  child: EntryForm(onSave: _refreshData),
                ),
              ),

              const SizedBox(height: 30),
              const Text(
                "የቅርብ ጊዜ እንቅስቃሴዎች",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
              const SizedBox(height: 10),

              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: CircularProgressIndicator(),
                      ),
                    )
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

  // --- UI Widgets --- (ያልተለወጡ)
  Widget _buildDashboard() {
    return Row(
      children: [
        _statCard(
          "የዛሬ ሽያጭ",
          "${_todayTotalMoney.toStringAsFixed(2)} ብር",
          const Color(0xFF2E7D32),
          Icons.payments_outlined,
        ),
        const SizedBox(width: 12),
        _statCard(
          "ያልተከፈለ ዕዳ",
          "${_totalPendingMoney.toStringAsFixed(2)} ብር",
          const Color(0xFFC62828),
          Icons.money_off_csred_outlined,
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
            Text(
              value,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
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
            Icon(
              Icons.receipt_long_outlined,
              size: 50,
              color: Colors.grey.shade300,
            ),
            const SizedBox(height: 10),
            const Text(
              "ምንም የሽያጭ መረጃ አልተገኘም",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
