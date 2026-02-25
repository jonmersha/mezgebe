// // // // import 'package:flutter/material.dart';
// // // // import 'package:intl/intl.dart';
// // // // import 'package:share_plus/share_plus.dart'; // ሼር ለማድረግ
// // // // import '../data/database_helper.dart';
// // // // import '../models/sale_model.dart';
// // // // import '../widgets/sale_tile.dart';
// // // //
// // // // class AllSalesLedgerScreen extends StatefulWidget {
// // // //   @override
// // // //   _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
// // // // }
// // // //
// // // // class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
// // // //   List<Sale> _allSales = [];
// // // //   List<Sale> _filteredSales = [];
// // // //   List<String> _customers = [];
// // // //
// // // //   String? _selectedCustomer;
// // // //   DateTime? _selectedDate;
// // // //   int _paymentFilter = 0; // 0 = Unpaid, 1 = Paid, 2 = All
// // // //
// // // //   @override
// // // //   void initState() {
// // // //     super.initState();
// // // //     _loadInitialData();
// // // //   }
// // // //
// // // //   Future<void> _loadInitialData() async {
// // // //     final sales = await DatabaseHelper.instance.getRecentSales();
// // // //     final customers = await DatabaseHelper.instance.getCustomers();
// // // //     setState(() {
// // // //       _allSales = sales;
// // // //       _customers = customers;
// // // //       _applyFilters();
// // // //     });
// // // //   }
// // // //
// // // //   void _applyFilters() {
// // // //     setState(() {
// // // //       _filteredSales = _allSales.where((sale) {
// // // //         bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
// // // //         bool matchDate = _selectedDate == null || sale.date == DateFormat('yyyy-MM-dd').format(_selectedDate!);
// // // //
// // // //         bool matchPayment = true;
// // // //         if (_paymentFilter == 0) matchPayment = !sale.isPaid;
// // // //         if (_paymentFilter == 1) matchPayment = sale.isPaid;
// // // //
// // // //         return matchCustomer && matchDate && matchPayment;
// // // //       }).toList();
// // // //     });
// // // //   }
// // // //
// // // //   // --- አዲስ የሼር ተግባር ---
// // // //   void _shareReport() {
// // // //     if (_filteredSales.isEmpty) {
// // // //       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("የሚላክ መረጃ የለም")));
// // // //       return;
// // // //     }
// // // //
// // // //     double totalMoney = _filteredSales.fold(0, (sum, item) => sum + item.totalPrice);
// // // //     String customerName = _selectedCustomer ?? "ክቡር ደንበኛ";
// // // //
// // // //     String message = "የሂሳብ መግለጫ መረጃ ለ $customerName\n";
// // // //     message += "--------------------------\n";
// // // //     for (var s in _filteredSales) {
// // // //       message += "${s.date}: ${s.productName} (${s.quantity}${s.unit}) - ${s.totalPrice} ብር\n";
// // // //     }
// // // //     message += "--------------------------\n";
// // // //     message += "ጠቅላላ ሂሳብ፡ ${totalMoney.toStringAsFixed(2)} ብር\n";
// // // //     message += "እናመሰግናለን!";
// // // //
// // // //     Share.share(message);
// // // //   }
// // // //
// // // //   void _clearFilters() {
// // // //     setState(() {
// // // //       _selectedCustomer = null;
// // // //       _selectedDate = null;
// // // //       _paymentFilter = 0;
// // // //       _applyFilters();
// // // //     });
// // // //   }
// // // //
// // // //   @override
// // // //   Widget build(BuildContext context) {
// // // //     return Scaffold(
// // // //       backgroundColor: const Color(0xFFF4F7F6),
// // // //       appBar: AppBar(
// // // //         title: const Text("ጠቅላላ መዝገብ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
// // // //         backgroundColor: const Color(0xFF5CB85C),
// // // //         elevation: 0,
// // // //         actions: [
// // // //           IconButton(
// // // //             icon: const Icon(Icons.share, color: Colors.white),
// // // //             onPressed: _shareReport,
// // // //             tooltip: "ለደንበኛው ላክ",
// // // //           ),
// // // //           IconButton(
// // // //             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
// // // //             onPressed: () {
// // // //               String title = _selectedCustomer != null ? "የ${_selectedCustomer} ሪፖርት" : "ጠቅላላ የሽያጭ ሪፖርት";
// // // //               DatabaseHelper.instance.exportSalesToPDF(_filteredSales, title);
// // // //             },
// // // //             tooltip: "ወደ PDF ቀይር",
// // // //           ),
// // // //           IconButton(
// // // //             icon: const Icon(Icons.filter_alt_off, color: Colors.white),
// // // //             onPressed: _clearFilters,
// // // //           ),
// // // //         ],
// // // //       ),
// // // //       body: Column(
// // // //         children: [
// // // //           _buildTopFilterBar(),
// // // //           _buildPaymentToggle(),
// // // //           Expanded(
// // // //             child: _filteredSales.isEmpty
// // // //                 ? const Center(child: Text("ምንም አይነት መረጃ አልተገኘም"))
// // // //                 : ListView.builder(
// // // //               padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// // // //               itemCount: _filteredSales.length,
// // // //               itemBuilder: (context, index) => SaleTile(
// // // //                 sale: _filteredSales[index],
// // // //                 onChanged: _loadInitialData,
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           _buildBottomSummary(),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // //
// // // //   // --- የቀሩት UI Widgets (ተመሳሳይ ናቸው) ---
// // // //   Widget _buildTopFilterBar() {
// // // //     return Container(
// // // //       padding: const EdgeInsets.all(12),
// // // //       color: const Color(0xFF5CB85C),
// // // //       child: Row(
// // // //         children: [
// // // //           Expanded(
// // // //             child: Container(
// // // //               padding: const EdgeInsets.symmetric(horizontal: 12),
// // // //               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
// // // //               child: DropdownButtonHideUnderline(
// // // //                 child: DropdownButton<String>(
// // // //                   value: _selectedCustomer,
// // // //                   hint: const Text("ሁሉንም ደንበኞች"),
// // // //                   isExpanded: true,
// // // //                   items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
// // // //                   onChanged: (val) {
// // // //                     setState(() { _selectedCustomer = val; _applyFilters(); });
// // // //                   },
// // // //                 ),
// // // //               ),
// // // //             ),
// // // //           ),
// // // //           const SizedBox(width: 8),
// // // //           InkWell(
// // // //             onTap: () async {
// // // //               DateTime? picked = await showDatePicker(
// // // //                 context: context,
// // // //                 initialDate: DateTime.now(),
// // // //                 firstDate: DateTime(2024),
// // // //                 lastDate: DateTime.now(),
// // // //               );
// // // //               if (picked != null) {
// // // //                 setState(() => _selectedDate = picked);
// // // //                 _applyFilters();
// // // //               }
// // // //             },
// // // //             child: Container(
// // // //               padding: const EdgeInsets.all(10),
// // // //               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
// // // //               child: const Icon(Icons.calendar_month, color: Color(0xFF5CB85C)),
// // // //             ),
// // // //           ),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // //
// // // //   Widget _buildPaymentToggle() {
// // // //     return Container(
// // // //       padding: const EdgeInsets.symmetric(vertical: 12),
// // // //       decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
// // // //       child: Row(
// // // //         mainAxisAlignment: MainAxisAlignment.center,
// // // //         children: [
// // // //           _statusChip("ያልከፈሉ", 0, Colors.red),
// // // //           const SizedBox(width: 12),
// // // //           _statusChip("የከፈሉ", 1, Colors.green),
// // // //           const SizedBox(width: 12),
// // // //           _statusChip("ሁሉንም", 2, Colors.blueGrey),
// // // //         ],
// // // //       ),
// // // //     );
// // // //   }
// // // //
// // // //   Widget _statusChip(String label, int value, Color color) {
// // // //     bool isSelected = _paymentFilter == value;
// // // //     return GestureDetector(
// // // //       onTap: () { setState(() { _paymentFilter = value; _applyFilters(); }); },
// // // //       child: Container(
// // // //         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
// // // //         decoration: BoxDecoration(
// // // //           color: isSelected ? color : color.withOpacity(0.1),
// // // //           borderRadius: BorderRadius.circular(20),
// // // //         ),
// // // //         child: Text(label, style: TextStyle(color: isSelected ? Colors.white : color, fontWeight: FontWeight.bold)),
// // // //       ),
// // // //     );
// // // //   }
// // // //
// // // //   Widget _buildBottomSummary() {
// // // //     double totalQty = _filteredSales.fold(0, (sum, item) => sum + item.quantity);
// // // //     double totalMoney = _filteredSales.fold(0, (sum, item) => sum + item.totalPrice);
// // // //     return Container(
// // // //       padding: const EdgeInsets.all(20),
// // // //       decoration: BoxDecoration(
// // // //         color: Colors.white,
// // // //         borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
// // // //         boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
// // // //       ),
// // // //       child: SafeArea(
// // // //         child: Row(
// // // //           mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // // //           children: [
// // // //             Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
// // // //               const Text("ጠቅላላ መጠን", style: TextStyle(color: Colors.grey, fontSize: 12)),
// // // //               Text("${totalQty.toStringAsFixed(1)} ዩኒት", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
// // // //             ]),
// // // //             Column(crossAxisAlignment: CrossAxisAlignment.end, mainAxisSize: MainAxisSize.min, children: [
// // // //               Text(_paymentFilter == 0 ? "ጠቅላላ እዳ" : "ጠቅላላ ሂሳብ", style: const TextStyle(color: Colors.grey, fontSize: 12)),
// // // //               Text("${totalMoney.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Color(0xFF5CB85C))),
// // // //             ]),
// // // //           ],
// // // //         ),
// // // //       ),
// // // //     );
// // // //   }
// // // // }
// // // import 'package:flutter/material.dart';
// // // import 'package:intl/intl.dart';
// // // import 'package:share_plus/share_plus.dart';
// // // import '../data/database_helper.dart';
// // // import '../models/sale_model.dart';
// // //
// // // class AllSalesLedgerScreen extends StatefulWidget {
// // //   @override
// // //   _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
// // // }
// // //
// // // class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
// // //   List<Sale> _allSales = [];
// // //   Map<String, List<Sale>> _groupedSales = {};
// // //   List<String> _customers = [];
// // //
// // //   String? _selectedCustomer;
// // //   DateTime? _selectedDate;
// // //   int _paymentFilter = 0; // 0 = Unpaid, 1 = Paid, 2 = All
// // //
// // //   @override
// // //   void initState() {
// // //     super.initState();
// // //     _loadInitialData();
// // //   }
// // //
// // //   Future<void> _loadInitialData() async {
// // //     final sales = await DatabaseHelper.instance.getRecentSales();
// // //     final customers = await DatabaseHelper.instance.getCustomers();
// // //     setState(() {
// // //       _allSales = sales;
// // //       _customers = customers;
// // //       _applyFilters();
// // //     });
// // //   }
// // //
// // //   void _applyFilters() {
// // //     setState(() {
// // //       // 1. መጀመሪያ ዳታውን በፈለግነው ማጣሪያ እናጥራዋለን
// // //       final filteredList = _allSales.where((sale) {
// // //         bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
// // //         bool matchDate = _selectedDate == null || sale.date == DateFormat('yyyy-MM-dd').format(_selectedDate!);
// // //         bool matchPayment = (_paymentFilter == 0) ? !sale.isPaid : (_paymentFilter == 1) ? sale.isPaid : true;
// // //         return matchCustomer && matchDate && matchPayment;
// // //       }).toList();
// // //
// // //       // 2. የተጣራውን ዳታ በደንበኛ ስም ግሩፕ እናደርገዋለን
// // //       _groupedSales = {};
// // //       for (var sale in filteredList) {
// // //         _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
// // //       }
// // //     });
// // //   }
// // //
// // //   // --- ክፍያን ወደ Paid የመቀየር ተግባር ---
// // //   Future<void> _markAsPaid(Sale sale) async {
// // //     final updatedSale = Sale(
// // //       id: sale.id,
// // //       customerName: sale.customerName,
// // //       productId: sale.productId,
// // //       productName: sale.productName,
// // //       unit: sale.unit,
// // //       quantity: sale.quantity,
// // //       unitPrice: sale.unitPrice,
// // //       totalPrice: sale.totalPrice,
// // //       isPaid: true,
// // //       date: sale.date,
// // //     );
// // //     await DatabaseHelper.instance.updateSale(updatedSale);
// // //     _loadInitialData();
// // //   }
// // //
// // //   // --- መዝገብ የመሰረዝ ተግባር ---
// // //   Future<void> _deleteRecord(int id) async {
// // //     bool? confirm = await showDialog(
// // //       context: context,
// // //       builder: (ctx) => AlertDialog(
// // //         title: const Text("ይሰረዝ?"),
// // //         actions: [
// // //           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("አይ")),
// // //           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("አዎ ሰርዝ", style: TextStyle(color: Colors.red))),
// // //         ],
// // //       ),
// // //     );
// // //     if (confirm == true) {
// // //       await DatabaseHelper.instance.deleteSale(id);
// // //       _loadInitialData();
// // //     }
// // //   }
// // //
// // //   // --- የሼር ተግባር ---
// // //   void _shareReport() {
// // //     if (_groupedSales.isEmpty) return;
// // //     String message = "የሂሳብ መግለጫ መረጃ\n--------------------------\n";
// // //     _groupedSales.forEach((customer, sales) {
// // //       message += "ደንበኛ፡ $customer\n";
// // //       for (var s in sales) {
// // //         message += "${s.date}: ${s.productName} - ${s.totalPrice} ብር\n";
// // //       }
// // //       double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
// // //       message += "ጠቅላላ፡ $total ብር\n\n";
// // //     });
// // //     Share.share(message);
// // //   }
// // //
// // //   @override
// // //   Widget build(BuildContext context) {
// // //     return Scaffold(
// // //       backgroundColor: const Color(0xFFF4F7F6),
// // //       appBar: AppBar(
// // //         title: const Text("ጠቅላላ መዝገብ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
// // //         backgroundColor: const Color(0xFF5CB85C),
// // //         actions: [
// // //           IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _shareReport),
// // //           IconButton(
// // //             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
// // //             onPressed: () {
// // //               List<Sale> allFiltered = _groupedSales.values.expand((x) => x).toList();
// // //               DatabaseHelper.instance.exportSalesToPDF(allFiltered, "የሽያጭ ሪፖርት");
// // //             },
// // //           ),
// // //         ],
// // //       ),
// // //       body: Column(
// // //         children: [
// // //           _buildTopFilterBar(),
// // //           _buildPaymentToggle(),
// // //           Expanded(
// // //             child: ListView.builder(
// // //               itemCount: _groupedSales.length,
// // //               itemBuilder: (context, index) {
// // //                 String customer = _groupedSales.keys.elementAt(index);
// // //                 List<Sale> sales = _groupedSales[customer]!;
// // //                 double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
// // //                 return _buildCustomerTable(customer, total, sales);
// // //               },
// // //             ),
// // //           ),
// // //           _buildBottomSummary(),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildCustomerTable(String name, double total, List<Sale> sales) {
// // //     return Card(
// // //       margin: const EdgeInsets.all(10),
// // //       child: Column(
// // //         children: [
// // //           ListTile(
// // //             title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
// // //             trailing: Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
// // //           ),
// // //           SingleChildScrollView(
// // //             scrollDirection: Axis.horizontal,
// // //             child: DataTable(
// // //               columnSpacing: 15,
// // //               columns: const [
// // //                 DataColumn(label: Text('ቀን')),
// // //                 DataColumn(label: Text('ምርት')),
// // //                 DataColumn(label: Text('ዋጋ')),
// // //                 DataColumn(label: Text('Status')),
// // //                 DataColumn(label: Text('Pay')),
// // //                 DataColumn(label: Text('Delete')),
// // //               ],
// // //               rows: sales.map((sale) => DataRow(cells: [
// // //                 DataCell(Text(DateFormat('MM/dd').format(DateTime.parse(sale.date)))),
// // //                 DataCell(Text(sale.productName)),
// // //                 DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
// // //                 DataCell(Text(sale.isPaid ? "Paid" : "Unpaid", style: TextStyle(color: sale.isPaid ? Colors.green : Colors.red, fontWeight: FontWeight.bold))),
// // //                 DataCell(
// // //                     sale.isPaid
// // //                         ? const Icon(Icons.check_circle, color: Colors.green)
// // //                         : IconButton(icon: const Icon(Icons.payment, color: Colors.blue), onPressed: () => _markAsPaid(sale))
// // //                 ),
// // //                 DataCell(IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteRecord(sale.id!))),
// // //               ])).toList(),
// // //             ),
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   // --- Filter Widgets ---
// // //   Widget _buildTopFilterBar() {
// // //     return Container(
// // //       padding: const EdgeInsets.all(12),
// // //       color: const Color(0xFF5CB85C),
// // //       child: Row(
// // //         children: [
// // //           Expanded(
// // //             child: Container(
// // //               padding: const EdgeInsets.symmetric(horizontal: 12),
// // //               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
// // //               child: DropdownButtonHideUnderline(
// // //                 child: DropdownButton<String>(
// // //                   value: _selectedCustomer,
// // //                   hint: const Text("ሁሉንም ደንበኞች"),
// // //                   isExpanded: true,
// // //                   items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
// // //                   onChanged: (val) { setState(() { _selectedCustomer = val; _applyFilters(); }); },
// // //                 ),
// // //               ),
// // //             ),
// // //           ),
// // //           const SizedBox(width: 8),
// // //           IconButton(
// // //             icon: const Icon(Icons.calendar_month, color: Colors.white),
// // //             onPressed: () async {
// // //               DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime.now());
// // //               if (picked != null) { setState(() { _selectedDate = picked; _applyFilters(); }); }
// // //             },
// // //           ),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildPaymentToggle() {
// // //     return Row(
// // //       children: [
// // //         _toggleItem("ያልከፈሉ", 0),
// // //         _toggleItem("የከፈሉ", 1),
// // //         _toggleItem("ሁሉንም", 2),
// // //       ],
// // //     );
// // //   }
// // //
// // //   Widget _toggleItem(String label, int val) {
// // //     bool active = _paymentFilter == val;
// // //     return Expanded(
// // //       child: InkWell(
// // //         onTap: () { setState(() { _paymentFilter = val; _applyFilters(); }); },
// // //         child: Container(
// // //           padding: const EdgeInsets.symmetric(vertical: 12),
// // //           decoration: BoxDecoration(color: active ? Colors.white : Colors.grey[200], border: Border(bottom: BorderSide(color: active ? Colors.green : Colors.transparent, width: 3))),
// // //           child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.green : Colors.grey)),
// // //         ),
// // //       ),
// // //     );
// // //   }
// // //
// // //   Widget _buildBottomSummary() {
// // //     double total = _groupedSales.values.expand((x) => x).fold(0, (sum, item) => sum + item.totalPrice);
// // //     return Container(
// // //       height: 70,
// // //       padding: const EdgeInsets.symmetric(horizontal: 20),
// // //       decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)]),
// // //       child: Row(
// // //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// // //         children: [
// // //           const Text("ድምር", style: TextStyle(fontWeight: FontWeight.bold)),
// // //           Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF5CB85C))),
// // //         ],
// // //       ),
// // //     );
// // //   }
// // // }
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:share_plus/share_plus.dart';
// // import '../data/database_helper.dart';
// // import '../models/sale_model.dart';
// //
// // class AllSalesLedgerScreen extends StatefulWidget {
// //   @override
// //   _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
// // }
// //
// // class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
// //   List<Sale> _allSales = [];
// //   Map<String, List<Sale>> _groupedSales = {};
// //   List<String> _customers = [];
// //
// //   String? _selectedCustomer;
// //   DateTime? _selectedDate;
// //   int _paymentFilter = 0; // 0=Unpaid, 1=Paid, 2=All
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadInitialData();
// //   }
// //
// //   Future<void> _loadInitialData() async {
// //     final sales = await DatabaseHelper.instance.getRecentSales();
// //     final customers = await DatabaseHelper.instance.getCustomers();
// //     setState(() {
// //       _allSales = sales;
// //       _customers = customers;
// //       _applyFilters();
// //     });
// //   }
// //
// //   void _applyFilters() {
// //     setState(() {
// //       final filteredList = _allSales.where((sale) {
// //         bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
// //         bool matchDate = _selectedDate == null || sale.date == DateFormat('yyyy-MM-dd').format(_selectedDate!);
// //         bool matchPayment = (_paymentFilter == 0) ? !sale.isPaid : (_paymentFilter == 1) ? sale.isPaid : true;
// //         return matchCustomer && matchDate && matchPayment;
// //       }).toList();
// //
// //       _groupedSales = {};
// //       for (var sale in filteredList) {
// //         _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
// //       }
// //     });
// //   }
// //
// //   // --- የተስተካከለ የክፍያ ማዘመኛ (Corrected Pay Function) ---
// //   Future<void> _markAsPaid(Sale sale) async {
// //     if (sale.id == null) return;
// //
// //     final updatedSale = Sale(
// //       id: sale.id,
// //       customerName: sale.customerName,
// //       productId: sale.productId,
// //       productName: sale.productName,
// //       unit: sale.unit,
// //       quantity: sale.quantity,
// //       unitPrice: sale.unitPrice,
// //       totalPrice: sale.totalPrice,
// //       isPaid: true, // ሁኔታውን ይቀይራል
// //       date: sale.date,
// //     );
// //
// //     int result = await DatabaseHelper.instance.updateSale(updatedSale);
// //     if (result > 0) {
// //       await _loadInitialData(); // UIው እንዲታደስ
// //       ScaffoldMessenger.of(context).showSnackBar(
// //         const SnackBar(content: Text("ክፍያ ተረጋግጧል!"), backgroundColor: Colors.green),
// //       );
// //     }
// //   }
// //
// //   Future<void> _deleteRecord(int id) async {
// //     bool? confirm = await showDialog(
// //       context: context,
// //       builder: (ctx) => AlertDialog(
// //         title: const Text("ይሰረዝ?"),
// //         actions: [
// //           TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("አይ")),
// //           TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text("አዎ", style: TextStyle(color: Colors.red))),
// //         ],
// //       ),
// //     );
// //     if (confirm == true) {
// //       await DatabaseHelper.instance.deleteSale(id);
// //       _loadInitialData();
// //     }
// //   }
// //
// //   void _shareReport() {
// //     if (_groupedSales.isEmpty) return;
// //     String message = "የሂሳብ መግለጫ\n--------------------\n";
// //     _groupedSales.forEach((name, sales) {
// //       message += "ደንበኛ: $name\n";
// //       for (var s in sales) {
// //         message += "${s.date}: ${s.productName} - ${s.totalPrice} ብር\n";
// //       }
// //       message += "----\n";
// //     });
// //     Share.share(message);
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF4F7F6),
// //       appBar: AppBar(
// //         title: const Text("ጠቅላላ መዝገብ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
// //         backgroundColor: const Color(0xFF5CB85C),
// //         actions: [
// //           IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _shareReport),
// //           IconButton(
// //             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
// //             onPressed: () {
// //               List<Sale> allFiltered = _groupedSales.values.expand((x) => x).toList();
// //               DatabaseHelper.instance.exportSalesToPDF(allFiltered, "የሽያጭ ሪፖርት");
// //             },
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           _buildFilterBar(),
// //           _buildPaymentToggle(),
// //           Expanded(
// //             child: ListView.builder(
// //               itemCount: _groupedSales.length,
// //               itemBuilder: (context, index) {
// //                 String customer = _groupedSales.keys.elementAt(index);
// //                 List<Sale> sales = _groupedSales[customer]!;
// //                 double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
// //                 return _buildCustomerCard(customer, total, sales);
// //               },
// //             ),
// //           ),
// //           _buildBottomSummary(),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildCustomerCard(String name, double total, List<Sale> sales) {
// //     return Card(
// //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //       child: Column(
// //         children: [
// //           ListTile(
// //             title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
// //             trailing: Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
// //           ),
// //           SingleChildScrollView(
// //             scrollDirection: Axis.horizontal,
// //             child: DataTable(
// //               columns: const [
// //                 DataColumn(label: Text('ቀን')),
// //                 DataColumn(label: Text('ምርት')),
// //                 DataColumn(label: Text('ዋጋ')),
// //                 DataColumn(label: Text('Pay')),
// //                 DataColumn(label: Text('Del')),
// //               ],
// //               rows: sales.map((sale) => DataRow(cells: [
// //                 DataCell(Text(DateFormat('MM/dd').format(DateTime.parse(sale.date)))),
// //                 DataCell(Text(sale.productName)),
// //                 DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
// //                 DataCell(
// //                     sale.isPaid
// //                         ? const Icon(Icons.check_circle, color: Colors.green)
// //                         : IconButton(icon: const Icon(Icons.payment, color: Colors.blue), onPressed: () => _markAsPaid(sale))
// //                 ),
// //                 DataCell(IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _deleteRecord(sale.id!))),
// //               ])).toList(),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildFilterBar() {
// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       color: const Color(0xFF5CB85C),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12),
// //               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
// //               child: DropdownButtonHideUnderline(
// //                 child: DropdownButton<String>(
// //                   value: _selectedCustomer,
// //                   hint: const Text("ሁሉንም ደንበኞች"),
// //                   isExpanded: true,
// //                   items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
// //                   onChanged: (val) { setState(() { _selectedCustomer = val; _applyFilters(); }); },
// //                 ),
// //               ),
// //             ),
// //           ),
// //           IconButton(
// //             icon: const Icon(Icons.calendar_month, color: Colors.white),
// //             onPressed: () async {
// //               DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime.now());
// //               if (picked != null) { setState(() { _selectedDate = picked; _applyFilters(); }); }
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildPaymentToggle() {
// //     return Container(
// //       color: Colors.white,
// //       child: Row(
// //         children: [
// //           _toggleBtn("ያልከፈሉ", 0),
// //           _toggleBtn("የከፈሉ", 1),
// //           _toggleBtn("ሁሉንም", 2),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _toggleBtn(String label, int val) {
// //     bool active = _paymentFilter == val;
// //     return Expanded(
// //       child: InkWell(
// //         onTap: () { setState(() { _paymentFilter = val; _applyFilters(); }); },
// //         child: Container(
// //           padding: const EdgeInsets.symmetric(vertical: 12),
// //           decoration: BoxDecoration(border: Border(bottom: BorderSide(color: active ? Colors.green : Colors.transparent, width: 3))),
// //           child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.green : Colors.grey)),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBottomSummary() {
// //     double total = _groupedSales.values.expand((x) => x).fold(0, (sum, item) => sum + item.totalPrice);
// //     return Container(
// //       height: 70,
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 20),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           const Text("ድምር", style: TextStyle(fontWeight: FontWeight.bold)),
// //           Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF5CB85C))),
// //         ],
// //       ),
// //     );
// //   }
// // }
// // import 'package:flutter/material.dart';
// // import 'package:intl/intl.dart';
// // import 'package:share_plus/share_plus.dart';
// // import '../data/database_helper.dart';
// // import '../models/sale_model.dart';
// //
// // class AllSalesLedgerScreen extends StatefulWidget {
// //   @override
// //   _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
// // }
// //
// // class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
// //   List<Sale> _allSales = [];
// //   Map<String, List<Sale>> _groupedSales = {};
// //   List<String> _customers = [];
// //
// //   String? _selectedCustomer;
// //   DateTime? _selectedDate;
// //   int _paymentFilter = 0; // 0 = Unpaid, 1 = Paid, 2 = All
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadInitialData();
// //   }
// //
// //   // ዳታውን ከዳታቤዝ መጫኛ
// //   Future<void> _loadInitialData() async {
// //     final sales = await DatabaseHelper.instance.getRecentSales();
// //     final customers = await DatabaseHelper.instance.getCustomers();
// //     setState(() {
// //       _allSales = sales;
// //       _customers = customers;
// //       _applyFilters();
// //     });
// //   }
// //
// //   // ማጣሪያዎችን ተግባራዊ ማድረጊያ
// //   void _applyFilters() {
// //     setState(() {
// //       final filteredList = _allSales.where((sale) {
// //         bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
// //         bool matchDate = _selectedDate == null || sale.date == DateFormat('yyyy-MM-dd').format(_selectedDate!);
// //         bool matchPayment = (_paymentFilter == 0) ? !sale.isPaid : (_paymentFilter == 1) ? sale.isPaid : true;
// //         return matchCustomer && matchDate && matchPayment;
// //       }).toList();
// //
// //       _groupedSales = {};
// //       for (var sale in filteredList) {
// //         _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
// //       }
// //     });
// //   }
// //
// //   // --- ክፍያን ወደ Paid መቀየር (The Functional Fix) ---
// //   // Future<void> _markAsPaid(Sale sale) async {
// //   //   if (sale.id == null) return;
// //   //
// //   //   final updatedSale = Sale(
// //   //     id: sale.id,
// //   //     customerName: sale.customerName,
// //   //     productId: sale.productId,
// //   //     productName: sale.productName,
// //   //     unit: sale.unit,
// //   //     quantity: sale.quantity,
// //   //     unitPrice: sale.unitPrice,
// //   //     totalPrice: sale.totalPrice,
// //   //     isPaid: true, // ሁኔታውን ይቀይራል
// //   //     date: sale.date,
// //   //   );
// //   //
// //   //   // 1. ዳታቤዙን ማዘመን
// //   //   await DatabaseHelper.instance.updateSale(updatedSale);
// //   //   // 2. በስክሪኑ ላይ ያለውን ዳታ ወዲያውኑ ዳግም መጫን
// //   //   await _loadInitialData();
// //   // }
// //   Future<void> _markAsPaid(Sale sale) async {
// //     if (sale.id == null) return;
// //
// //     try {
// //       // ቀጥታ የክፍያ ሁኔታውን ብቻ በ ID የሚያዘምነውን DatabaseHelper ተግባር መጠቀም
// //       int result = await DatabaseHelper.instance.updatePaymentStatus(sale.id!, true);
// //
// //       if (result > 0) {
// //         // ስክሪኑ ላይ ያለውን ዳታ ወዲያውኑ ዳግም መጫን
// //         await _loadInitialData();
// //
// //         if (mounted) {
// //           ScaffoldMessenger.of(context).showSnackBar(
// //             const SnackBar(
// //               content: Text("ክፍያ ተረጋግጧል!"),
// //               backgroundColor: Colors.green,
// //               duration: Duration(seconds: 1),
// //             ),
// //           );
// //         }
// //       }
// //     } catch (e) {
// //       print("Update Error: $e");
// //       if (mounted) {
// //         ScaffoldMessenger.of(context).showSnackBar(
// //           SnackBar(content: Text("ስህተት፡ $e"), backgroundColor: Colors.red),
// //         );
// //       }
// //     }
// //   }
// //   // --- መሰረዝ ---
// //   Future<void> _deleteRecord(int id) async {
// //     await DatabaseHelper.instance.deleteSale(id);
// //     await _loadInitialData();
// //   }
// //
// //   // --- ሼር የማድረግ ተግባር ---
// //   void _shareReport() {
// //     if (_groupedSales.isEmpty) return;
// //     String message = "የሂሳብ መግለጫ\n--------------------\n";
// //     _groupedSales.forEach((name, sales) {
// //       message += "ደንበኛ: $name\n";
// //       for (var s in sales) {
// //         message += "${s.date}: ${s.productName} - ${s.totalPrice} ብር\n";
// //       }
// //     });
// //     Share.share(message);
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     return Scaffold(
// //       backgroundColor: const Color(0xFFF4F7F6),
// //       appBar: AppBar(
// //         title: const Text("ጠቅላላ መዝገብ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
// //         backgroundColor: const Color(0xFF5CB85C),
// //         actions: [
// //           IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _shareReport),
// //           IconButton(
// //             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
// //             onPressed: () {
// //               List<Sale> allFiltered = _groupedSales.values.expand((x) => x).toList();
// //               DatabaseHelper.instance.exportSalesToPDF(allFiltered, "ሪፖርት");
// //             },
// //           ),
// //         ],
// //       ),
// //       body: Column(
// //         children: [
// //           _buildFilterBar(),
// //           _buildPaymentToggle(),
// //           Expanded(
// //             child: ListView.builder(
// //               itemCount: _groupedSales.length,
// //               itemBuilder: (context, index) {
// //                 String customer = _groupedSales.keys.elementAt(index);
// //                 List<Sale> sales = _groupedSales[customer]!;
// //                 double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
// //                 return _buildCustomerCard(customer, total, sales);
// //               },
// //             ),
// //           ),
// //           _buildBottomSummary(),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildCustomerCard(String name, double total, List<Sale> sales) {
// //     return Card(
// //       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
// //       child: Column(
// //         children: [
// //           ListTile(
// //             title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
// //             trailing: Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
// //           ),
// //           SingleChildScrollView(
// //             scrollDirection: Axis.horizontal,
// //             child: DataTable(
// //               columns: const [
// //                 DataColumn(label: Text('ቀን')),
// //                 DataColumn(label: Text('ምርት')),
// //                 DataColumn(label: Text('ዋጋ')),
// //                 DataColumn(label: Text('Pay')),
// //                 DataColumn(label: Text('Del')),
// //               ],
// //               rows: sales.map((sale) => DataRow(cells: [
// //                 DataCell(Text(DateFormat('MM/dd').format(DateTime.parse(sale.date)))),
// //                 DataCell(Text(sale.productName)),
// //                 DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
// //                 DataCell(
// //                   sale.isPaid
// //                       ? const Icon(Icons.check_circle, color: Colors.green)
// //                       : IconButton(
// //                     icon: const Icon(Icons.payment, color: Colors.blue),
// //                     onPressed: () => _markAsPaid(sale), // Update Function
// //                   ),
// //                 ),
// //                 DataCell(
// //                   IconButton(
// //                     icon: const Icon(Icons.delete_outline, color: Colors.red),
// //                     onPressed: () => _deleteRecord(sale.id!), // Delete Function
// //                   ),
// //                 ),
// //               ])).toList(),
// //             ),
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   // ማጣሪያዎች
// //   Widget _buildFilterBar() {
// //     return Container(
// //       padding: const EdgeInsets.all(12),
// //       color: const Color(0xFF5CB85C),
// //       child: Row(
// //         children: [
// //           Expanded(
// //             child: Container(
// //               padding: const EdgeInsets.symmetric(horizontal: 12),
// //               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
// //               child: DropdownButtonHideUnderline(
// //                 child: DropdownButton<String>(
// //                   value: _selectedCustomer,
// //                   hint: const Text("ደንበኛ ምረጥ"),
// //                   isExpanded: true,
// //                   items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
// //                   onChanged: (val) { setState(() { _selectedCustomer = val; _applyFilters(); }); },
// //                 ),
// //               ),
// //             ),
// //           ),
// //           IconButton(
// //             icon: const Icon(Icons.calendar_month, color: Colors.white),
// //             onPressed: () async {
// //               DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime.now());
// //               if (picked != null) { setState(() { _selectedDate = picked; _applyFilters(); }); }
// //             },
// //           ),
// //         ],
// //       ),
// //     );
// //   }
// //
// //   Widget _buildPaymentToggle() {
// //     return Row(
// //       children: [
// //         _toggleBtn("ያልከፈሉ", 0),
// //         _toggleBtn("የከፈሉ", 1),
// //         _toggleBtn("ሁሉንም", 2),
// //       ],
// //     );
// //   }
// //
// //   Widget _toggleBtn(String label, int val) {
// //     bool active = _paymentFilter == val;
// //     return Expanded(
// //       child: InkWell(
// //         onTap: () { setState(() { _paymentFilter = val; _applyFilters(); }); },
// //         child: Container(
// //           padding: const EdgeInsets.symmetric(vertical: 12),
// //           decoration: BoxDecoration(color: active ? Colors.white : Colors.grey[200], border: Border(bottom: BorderSide(color: active ? Colors.green : Colors.transparent, width: 3))),
// //           child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.green : Colors.grey)),
// //         ),
// //       ),
// //     );
// //   }
// //
// //   Widget _buildBottomSummary() {
// //     double total = _groupedSales.values.expand((x) => x).fold(0, (sum, item) => sum + item.totalPrice);
// //     return Container(
// //       height: 70,
// //       color: Colors.white,
// //       padding: const EdgeInsets.symmetric(horizontal: 20),
// //       child: Row(
// //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
// //         children: [
// //           const Text("ድምር", style: TextStyle(fontWeight: FontWeight.bold)),
// //           Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF5CB85C))),
// //         ],
// //       ),
// //     );
// //   }
// // }
// import 'package:flutter/material.dart';
// import 'package:intl/intl.dart';
// import 'package:share_plus/share_plus.dart';
// import '../data/database_helper.dart';
// import '../models/sale_model.dart';
//
// class AllSalesLedgerScreen extends StatefulWidget {
//   @override
//   _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
// }
//
// class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
//   List<Sale> _allSales = [];
//   Map<String, List<Sale>> _groupedSales = {};
//   List<String> _customers = [];
//
//   String? _selectedCustomer;
//   DateTime? _selectedDate;
//   int _paymentFilter = 0; // 0 = Unpaid, 1 = Paid, 2 = All
//
//   @override
//   void initState() {
//     super.initState();
//     _loadInitialData();
//   }
//
//   Future<void> _loadInitialData() async {
//     final sales = await DatabaseHelper.instance.getRecentSales();
//     final customers = await DatabaseHelper.instance.getCustomers();
//     setState(() {
//       _allSales = sales;
//       _customers = customers;
//       _applyFilters();
//     });
//   }
//
//   void _applyFilters() {
//     setState(() {
//       final filteredList = _allSales.where((sale) {
//         bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
//         bool matchDate = _selectedDate == null || sale.date == DateFormat('yyyy-MM-dd').format(_selectedDate!);
//         bool matchPayment = (_paymentFilter == 0) ? !sale.isPaid : (_paymentFilter == 1) ? sale.isPaid : true;
//         return matchCustomer && matchDate && matchPayment;
//       }).toList();
//
//       _groupedSales = {};
//       for (var sale in filteredList) {
//         _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
//       }
//     });
//   }
//
//   // --- ክፍያን ወደ Paid መቀየር (ስህተቱን ለማስተካከል updatePaymentStatus ተጠቅሟል) ---
//   Future<void> _markAsPaid(Sale sale) async {
//     if (sale.id == null) return;
//     try {
//       // የስህተት ምንጭ የነበረውን 'product_name' ላለመንካት ይህንን ሜተድ እንጠቀማለን
//       int result = await DatabaseHelper.instance.updatePaymentStatus(sale.id!, true);
//       if (result > 0) {
//         await _loadInitialData();
//       }
//     } catch (e) {
//       debugPrint("Update Error: $e");
//     }
//   }
//
//   // --- መሰረዝ ---
//   Future<void> _deleteRecord(int id) async {
//     await DatabaseHelper.instance.deleteSale(id);
//     await _loadInitialData();
//   }
//
//   void _shareReport() {
//     if (_groupedSales.isEmpty) return;
//     String message = "የሂሳብ መግለጫ\n--------------------\n";
//     _groupedSales.forEach((name, sales) {
//       message += "ደንበኛ: $name\n";
//       for (var s in sales) {
//         message += "${s.date}: ${s.productName} - ${s.totalPrice} ብር\n";
//       }
//     });
//     Share.share(message);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF4F7F6),
//       appBar: AppBar(
//         title: const Text("ጠቅላላ መዝገብ", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
//         backgroundColor: const Color(0xFF5CB85C),
//         actions: [
//           IconButton(icon: const Icon(Icons.share, color: Colors.white), onPressed: _shareReport),
//           IconButton(
//             icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
//             onPressed: () {
//               List<Sale> allFiltered = _groupedSales.values.expand((x) => x).toList();
//               DatabaseHelper.instance.exportSalesToPDF(allFiltered, "ሪፖርት");
//             },
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           _buildFilterBar(),
//           _buildPaymentToggle(),
//           Expanded(
//             child: ListView.builder(
//               itemCount: _groupedSales.length,
//               itemBuilder: (context, index) {
//                 String customer = _groupedSales.keys.elementAt(index);
//                 List<Sale> sales = _groupedSales[customer]!;
//                 double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
//                 return _buildCustomerCard(customer, total, sales);
//               },
//             ),
//           ),
//           _buildBottomSummary(),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildCustomerCard(String name, double total, List<Sale> sales) {
//     return Card(
//       margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
//       child: Column(
//         children: [
//           ListTile(
//             title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
//             trailing: Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
//           ),
//           SingleChildScrollView(
//             scrollDirection: Axis.horizontal,
//             child: DataTable(
//               columns: const [
//                 DataColumn(label: Text('ቀን')),
//                 DataColumn(label: Text('ምርት')),
//                 DataColumn(label: Text('ዋጋ')),
//                 DataColumn(label: Text('Pay')),
//                 DataColumn(label: Text('Del')), // መሰረዣ ኮለምን
//               ],
//               rows: sales.map((sale) => DataRow(cells: [
//                 DataCell(Text(DateFormat('MM/dd').format(DateTime.parse(sale.date)))),
//                 DataCell(Text(sale.productName)),
//                 DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
//                 DataCell(
//                   sale.isPaid
//                       ? const Icon(Icons.check_circle, color: Colors.green)
//                       : IconButton(
//                     icon: const Icon(Icons.payment, color: Colors.blue),
//                     onPressed: () => _markAsPaid(sale),
//                   ),
//                 ),
//                 DataCell(
//                   IconButton(
//                     icon: const Icon(Icons.delete_outline, color: Colors.red),
//                     onPressed: () => _deleteRecord(sale.id!),
//                   ),
//                 ),
//               ])).toList(),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // UI Widgets (ተመሳሳይ ናቸው)
//   Widget _buildFilterBar() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       color: const Color(0xFF5CB85C),
//       child: Row(
//         children: [
//           Expanded(
//             child: Container(
//               padding: const EdgeInsets.symmetric(horizontal: 12),
//               decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
//               child: DropdownButtonHideUnderline(
//                 child: DropdownButton<String>(
//                   value: _selectedCustomer,
//                   hint: const Text("ደንበኛ ምረጥ"),
//                   isExpanded: true,
//                   items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
//                   onChanged: (val) { setState(() { _selectedCustomer = val; _applyFilters(); }); },
//                 ),
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.calendar_month, color: Colors.white),
//             onPressed: () async {
//               DateTime? picked = await showDatePicker(context: context, initialDate: DateTime.now(), firstDate: DateTime(2024), lastDate: DateTime.now());
//               if (picked != null) { setState(() { _selectedDate = picked; _applyFilters(); }); }
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPaymentToggle() {
//     return Row(
//       children: [
//         _toggleBtn("ያልከፈሉ", 0),
//         _toggleBtn("የከፈሉ", 1),
//         _toggleBtn("ሁሉንም", 2),
//       ],
//     );
//   }
//
//   Widget _toggleBtn(String label, int val) {
//     bool active = _paymentFilter == val;
//     return Expanded(
//       child: InkWell(
//         onTap: () { setState(() { _paymentFilter = val; _applyFilters(); }); },
//         child: Container(
//           padding: const EdgeInsets.symmetric(vertical: 12),
//           decoration: BoxDecoration(color: active ? Colors.white : Colors.grey[200], border: Border(bottom: BorderSide(color: active ? Colors.green : Colors.transparent, width: 3))),
//           child: Text(label, textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.green : Colors.grey)),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildBottomSummary() {
//     double total = _groupedSales.values.expand((x) => x).fold(0, (sum, item) => sum + item.totalPrice);
//     return Container(
//       height: 70,
//       color: Colors.white,
//       padding: const EdgeInsets.symmetric(horizontal: 20),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Text("ድምር", style: TextStyle(fontWeight: FontWeight.bold)),
//           Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Color(0xFF5CB85C))),
//         ],
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/database_helper.dart';
import '../models/sale_model.dart';

class AllSalesLedgerScreen extends StatefulWidget {
  @override
  _AllSalesLedgerScreenState createState() => _AllSalesLedgerScreenState();
}

class _AllSalesLedgerScreenState extends State<AllSalesLedgerScreen> {
  List<Sale> _allSales = [];
  Map<String, List<Sale>> _groupedSales = {};
  List<String> _customers = [];

  String? _selectedCustomer;
  // 0 = Unpaid (Default), 1 = Paid, 2 = All
  int _paymentFilter = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    final sales = await DatabaseHelper.instance.getRecentSales();
    final customers = await DatabaseHelper.instance.getCustomers();
    setState(() {
      _allSales = sales;
      _customers = customers;
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      final filteredList = _allSales.where((sale) {
        bool matchCustomer = _selectedCustomer == null || sale.customerName == _selectedCustomer;
        // መጀመሪያ ያልከፈሉትን (Unpaid) እንዲያሳይ ተደርጓል
        bool matchPayment = (_paymentFilter == 0) ? !sale.isPaid : (_paymentFilter == 1) ? sale.isPaid : true;
        return matchCustomer && matchPayment;
      }).toList();

      _groupedSales = {};
      for (var sale in filteredList) {
        _groupedSales.putIfAbsent(sale.customerName, () => []).add(sale);
      }
    });
  }

  void _showActionMenu(BuildContext context, Sale sale) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(15))),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text("${sale.productName} - ${sale.totalPrice} ብር",
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              const Divider(height: 1),
              if (!sale.isPaid)
                ListTile(
                  leading: const Icon(Icons.check_circle, color: Colors.green),
                  title: const Text("እንደተከፈለ መዝግብ"),
                  onTap: () async {
                    Navigator.pop(context);
                    await DatabaseHelper.instance.updatePaymentStatus(sale.id!, true);
                    _loadInitialData();
                  },
                ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text("መዝገቡን ሰርዝ"),
                onTap: () async {
                  Navigator.pop(context);
                  await DatabaseHelper.instance.deleteSale(sale.id!);
                  _loadInitialData();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text("የሽያጭ መዝገብ", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF5CB85C),
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          _buildPaymentToggle(),
          Expanded(
            child: _groupedSales.isEmpty
                ? Center(child: Text(_paymentFilter == 0 ? "ያልከፈሉ ደንበኞች የሉም" : "መረጃ የለም"))
                : ListView.builder(
              itemCount: _groupedSales.length,
              itemBuilder: (context, index) {
                String customer = _groupedSales.keys.elementAt(index);
                List<Sale> sales = _groupedSales[customer]!;
                double total = sales.fold(0, (sum, item) => sum + item.totalPrice);
                return _buildCustomerCard(customer, total, sales);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerCard(String name, double total, List<Sale> sales) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Column(
        children: [
          ListTile(
            dense: true,
            title: Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
            trailing: Text("${total.toStringAsFixed(2)} ብር", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columnSpacing: 18,
              headingRowHeight: 35,
              dataRowHeight: 45,
              columns: const [
                DataColumn(label: Text('ቀን')),
                DataColumn(label: Text('ምርት (መጠን)')), // የተዋሃደ ኮለምን
                DataColumn(label: Text('ድምር')),
                DataColumn(label: Text('ሁኔታ')), // Status Column
                DataColumn(label: Text('Action')),
              ],
              rows: sales.map((sale) => DataRow(cells: [
                DataCell(Text(DateFormat('MM/dd').format(DateTime.parse(sale.date)))),
                // ምርትና መጠን እዚህ ተዋህደዋል
                DataCell(Text("${sale.productName}\n(${sale.quantity}${sale.unit})", style: const TextStyle(fontSize: 12))),
                DataCell(Text(sale.totalPrice.toStringAsFixed(1))),
                // Status icon
                DataCell(Icon(
                  sale.isPaid ? Icons.check_circle : Icons.pending_actions,
                  color: sale.isPaid ? Colors.green : Colors.orange,
                  size: 20,
                )),
                DataCell(
                  IconButton(
                    icon: const Icon(Icons.login, size: 30,color: Colors.red,),
                    onPressed: () => _showActionMenu(context, sale),
                  ),
                ),
              ])).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.all(10),
      color: const Color(0xFF5CB85C),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(5)),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<String>(
            value: _selectedCustomer,
            hint: const Text("ደንበኛ ይምረጡ"),
            isExpanded: true,
            items: _customers.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
            onChanged: (val) { setState(() { _selectedCustomer = val; _applyFilters(); }); },
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentToggle() {
    return Row(
      children: [
        _toggleBtn("ያልከፈሉ", 0),
        _toggleBtn("የከፈሉ", 1),
        _toggleBtn("ሁሉንም", 2),
      ],
    );
  }

  Widget _toggleBtn(String label, int val) {
    bool active = _paymentFilter == val;
    return Expanded(
      child: InkWell(
        onTap: () { setState(() { _paymentFilter = val; _applyFilters(); }); },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
              color: active ? Colors.white : Colors.grey[200],
              border: Border(bottom: BorderSide(color: active ? Colors.green : Colors.transparent, width: 3))
          ),
          child: Text(label, textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.bold, color: active ? Colors.green : Colors.grey)),
        ),
      ),
    );
  }
}