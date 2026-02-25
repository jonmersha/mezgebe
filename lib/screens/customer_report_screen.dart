import 'package:flutter/material.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';
import '../widgets/sale_tile.dart';

class CustomerReportScreen extends StatefulWidget {
  final String customerName;
  const CustomerReportScreen({super.key, required this.customerName});

  @override
  _CustomerReportScreenState createState() => _CustomerReportScreenState();
}

class _CustomerReportScreenState extends State<CustomerReportScreen> {
  List<Sale> _customerSales = [];
  double _pricePerUnit = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final data = await DatabaseHelper.instance.getSalesByCustomer(widget.customerName);
    setState(() {
      _customerSales = data;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // ያልተከፈለ ጠቅላላ የወተት መጠን ስሌት
    double totalUnpaidQty = _customerSales
        .where((s) => !s.isPaid)
        .fold(0.0, (sum, item) => sum + item.quantity);

    // በዋጋ ተባዝቶ የሚመጣ የገንዘብ መጠን
    double totalMoneyOwed = totalUnpaidQty * _pricePerUnit;

    return Scaffold(
      appBar: AppBar(
        // "የ[ደንበኛ ስም] የሂሳብ መዝገብ"
        title: Text("የ${widget.customerName} የሂሳብ መዝገብ",
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF5CB85C),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadData),
        ],
      ),
      body: Column(
        children: [
          _buildDebtHeader(totalUnpaidQty, totalMoneyOwed),
          const Divider(height: 1),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _customerSales.isEmpty
                ? const Center(child: Text("ምንም አይነት የዝውውር መረጃ የለም።"))
                : ListView.builder(
              itemCount: _customerSales.length,
              itemBuilder: (context, index) => SaleTile(
                sale: _customerSales[index],
                onChanged: _loadData,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDebtHeader(double qty, double money) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          TextField(
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: "የአንድ ሊትር ዋጋ ያስገቡ",
              prefixIcon: Icon(Icons.calculate_outlined, color: Color(0xFF5CB85C)),
              border: OutlineInputBorder(),
              suffixText: "ብር",
            ),
            onChanged: (val) {
              setState(() {
                _pricePerUnit = double.tryParse(val) ?? 0.0;
              });
            },
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem("ያልተከፈለ መጠን", "${qty.toStringAsFixed(1)} ሊትር", Colors.orange),
              _buildStatItem("ጠቅላላ ዕዳ", "${money.toStringAsFixed(2)} ብር", Colors.redAccent),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 14)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }
}